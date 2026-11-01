import { ConflictException, Inject, Injectable } from "@nestjs/common";
import type { Pool, PoolClient } from "pg";
import { randomUUID } from "node:crypto";
import { DB_POOL, type DatabaseTransaction } from "../db/database.ts";

export type WalletOperation = "recharge" | "gift_purchase" | "gift_send" | "refund";

export interface WalletLedgerEntry {
  id: string;
  receiptNumber: string;
  operation: WalletOperation;
  creditDelta: number;
  amountFcfa: number;
  description: string;
  giftId: string | null;
  createdAt: Date;
}

export interface WalletGiftSend {
  entry: WalletLedgerEntry;
  replay: boolean;
  energyGain: number;
  eventSeq: number;
}

export interface WalletSnapshot {
  credits: number;
  dailyRechargedFcfa: number;
  inventory: Array<{ giftId: string; quantity: number }>;
  transactions: WalletLedgerEntry[];
  nextCursor: WalletHistoryCursor | null;
}

export interface WalletHistoryCursor {
  createdAt: Date;
  id: string;
}

interface WalletAccount {
  balance: number;
  daily_recharged_fcfa: number;
  activity_day: string;
}

@Injectable()
export class WalletRepository {
  private readonly pool: Pool;

  constructor(@Inject(DB_POOL) pool: Pool) {
    this.pool = pool;
  }

  async transaction<T>(work: (tx: DatabaseTransaction) => Promise<T>): Promise<T> {
    const client = await this.pool.connect();
    try {
      await client.query("begin");
      const result = await work(client);
      await client.query("commit");
      return result;
    } catch (error) {
      await client.query("rollback");
      throw error;
    } finally {
      client.release();
    }
  }

  async snapshot(userId: string, activityDay: string): Promise<WalletSnapshot> {
    return this.transaction(async (tx) => {
      const account = await this.accountForUpdate(tx, userId, activityDay);
      const [inventory, page] = await Promise.all([
        tx.query<{ gift_id: string; quantity: number }>(
          `select gift_id, quantity from wallet_gift_inventory
           where user_id = $1 and quantity > 0 order by gift_id`,
          [userId],
        ),
        this.historyInTransaction(tx, userId, null, 50),
      ]);
      return {
        credits: account.balance,
        dailyRechargedFcfa: account.daily_recharged_fcfa,
        inventory: inventory.rows.map((row) => ({ giftId: row.gift_id, quantity: row.quantity })),
        transactions: page.items,
        nextCursor: page.nextCursor,
      };
    });
  }

  async history(
    userId: string,
    cursor: WalletHistoryCursor | null,
    limit: number,
  ): Promise<{ items: WalletLedgerEntry[]; nextCursor: WalletHistoryCursor | null }> {
    return this.transaction((tx) => this.historyInTransaction(tx, userId, cursor, limit));
  }

  async purchaseGift(input: {
    userId: string;
    activityDay: string;
    idempotencyKey: string;
    giftId: string;
    giftName: string;
    priceFcfa: number;
  }): Promise<WalletLedgerEntry> {
    return this.transaction(async (tx) => {
      const account = await this.accountForUpdate(tx, input.userId, input.activityDay);
      const existing = await this.ledgerByIdempotencyKey(tx, input.userId, input.idempotencyKey);
      if (existing) {
        if (existing.operation !== "gift_purchase" || existing.gift_id !== input.giftId) {
          throw new ConflictException("Cette clé d’idempotence est déjà utilisée pour une autre opération.");
        }
        return mapLedgerEntry(existing);
      }
      if (account.balance < input.priceFcfa) {
        throw new ConflictException("Le solde de crédits est insuffisant pour ce cadeau.");
      }

      const entry = await this.insertLedger(tx, {
        userId: input.userId,
        operation: "gift_purchase",
        creditDelta: -input.priceFcfa,
        amountFcfa: input.priceFcfa,
        description: input.giftName,
        giftId: input.giftId,
        idempotencyKey: input.idempotencyKey,
      });
      await tx.query(
        `update wallet_accounts set balance = balance - $2, updated_at = now()
         where user_id = $1`,
        [input.userId, input.priceFcfa],
      );
      await tx.query(
        `insert into wallet_gift_inventory (user_id, gift_id, quantity)
         values ($1, $2, 1)
         on conflict (user_id, gift_id) do update
         set quantity = wallet_gift_inventory.quantity + 1, updated_at = now()`,
        [input.userId, input.giftId],
      );
      return entry;
    });
  }

  async sendGiftFromInventory(
    input: {
      userId: string;
      activityDay: string;
      idempotencyKey: string;
      giftId: string;
      giftName: string;
      energyGain: number;
      battleId: string;
      side: "A" | "B";
      eventSeq: number;
    },
    applyBattleEffect: (tx: DatabaseTransaction, send: WalletGiftSend) => Promise<void>,
  ): Promise<WalletGiftSend> {
    return this.transaction(async (tx) => {
      await this.accountForUpdate(tx, input.userId, input.activityDay);
      const existing = await this.ledgerByIdempotencyKey(tx, input.userId, input.idempotencyKey);
      if (existing) {
        if (existing.operation !== "gift_send" || existing.gift_id !== input.giftId) {
          throw new ConflictException("Cette clé d’idempotence est déjà utilisée pour une autre opération.");
        }
        const previousSend = await tx.query<{
          battle_id: string;
          side: "A" | "B";
          gift_id: string;
          energy_gain: number;
          event_seq: number;
        }>(
          `select battle_id, side, gift_id, energy_gain, event_seq
           from battle_gift_sends where ledger_id = $1`,
          [existing.id],
        );
        const previous = previousSend.rows[0];
        if (!previous) throw new ConflictException("L’envoi associé à cette écriture est introuvable.");
        if (
          previous.battle_id !== input.battleId ||
          previous.side !== input.side ||
          previous.gift_id !== input.giftId
        ) {
          throw new ConflictException("Cette clé d’idempotence est déjà utilisée pour un autre envoi.");
        }
        return {
          entry: mapLedgerEntry(existing),
          replay: true,
          energyGain: previous.energy_gain,
          eventSeq: previous.event_seq,
        };
      }

      const inventory = await tx.query<{ quantity: number }>(
        `update wallet_gift_inventory
         set quantity = quantity - 1, updated_at = now()
         where user_id = $1 and gift_id = $2 and quantity > 0
         returning quantity`,
        [input.userId, input.giftId],
      );
      if (!inventory.rows[0]) throw new ConflictException("Ce cadeau n’est plus disponible dans l’inventaire.");

      const entry = await this.insertLedger(tx, {
        userId: input.userId,
        operation: "gift_send",
        creditDelta: 0,
        amountFcfa: 0,
        description: `Cadeau envoyé depuis l’inventaire : ${input.giftName}`,
        giftId: input.giftId,
        idempotencyKey: input.idempotencyKey,
      });
      const send: WalletGiftSend = {
        entry,
        replay: false,
        energyGain: input.energyGain,
        eventSeq: input.eventSeq,
      };
      await tx.query(
        `insert into battle_gift_sends
           (battle_id, user_id, idempotency_key, side, gift_id, energy_gain, event_seq, ledger_id)
         values ($1, $2, $3, $4, $5, $6, $7, $8)`,
        [
          input.battleId,
          input.userId,
          input.idempotencyKey,
          input.side,
          input.giftId,
          input.energyGain,
          input.eventSeq,
          entry.id,
        ],
      );
      await applyBattleEffect(tx, send);
      return send;
    });
  }

  async creditVerifiedGooglePlayPurchase(input: {
    userId: string;
    activityDay: string;
    idempotencyKey: string;
    productId: string;
    purchaseToken: string;
    orderId: string;
    purchasedAt: Date;
    consumptionState: number;
    priceFcfa: number;
    credits: number;
    dailyLimitFcfa: number;
  }): Promise<{ entry: WalletLedgerEntry; replay: boolean }> {
    return this.transaction(async (tx) => {
      const account = await this.accountForUpdate(tx, input.userId, input.activityDay);
      const existing = await this.ledgerByIdempotencyKey(tx, input.userId, input.idempotencyKey);
      if (existing) {
        if (
          existing.operation !== "recharge" ||
          existing.provider_reference !== input.purchaseToken ||
          existing.credit_delta !== input.credits
        ) {
          throw new ConflictException("Cette clé d’idempotence est déjà utilisée pour une autre opération.");
        }
        return { entry: mapLedgerEntry(existing), replay: true };
      }
      const existingPurchase = await tx.query<{ user_id: string }>(
        `select user_id from wallet_payments
         where provider = 'google_play' and provider_reference = $1`,
        [input.purchaseToken],
      );
      if (existingPurchase.rows[0]) {
        throw new ConflictException("Cet achat Google Play a déjà été utilisé.");
      }
      if (input.consumptionState !== 0) {
        throw new ConflictException("Cet achat Google Play a déjà été consommé.");
      }
      if (account.daily_recharged_fcfa + input.priceFcfa > input.dailyLimitFcfa) {
        throw new ConflictException(
          `Cette recharge dépasserait le plafond du jour de ${input.dailyLimitFcfa} FCFA.`,
        );
      }

      const ledgerId = randomUUID();
      const entry = await this.insertLedger(tx, {
        id: ledgerId,
        userId: input.userId,
        operation: "recharge",
        creditDelta: input.credits,
        amountFcfa: input.priceFcfa,
        description: `Recharge de ${input.credits} crédits · Google Play`,
        giftId: null,
        idempotencyKey: input.idempotencyKey,
        provider: "google_play",
        providerReference: input.purchaseToken,
      });
      await tx.query(
        `insert into wallet_payments
           (user_id, provider, product_id, order_id, provider_reference, ledger_id, amount_fcfa, credits, purchased_at)
         values ($1, 'google_play', $2, $3, $4, $5, $6, $7, $8)`,
        [
          input.userId,
          input.productId,
          input.orderId || null,
          input.purchaseToken,
          ledgerId,
          input.priceFcfa,
          input.credits,
          input.purchasedAt,
        ],
      );
      await tx.query(
        `update wallet_accounts
         set balance = balance + $2, daily_recharged_fcfa = daily_recharged_fcfa + $3, updated_at = now()
         where user_id = $1`,
        [input.userId, input.credits, input.priceFcfa],
      );
      return { entry, replay: false };
    });
  }

  private async accountForUpdate(
    tx: DatabaseTransaction,
    userId: string,
    activityDay: string,
  ): Promise<WalletAccount> {
    await tx.query(
      `insert into wallet_accounts (user_id, activity_day)
       values ($1, $2::date) on conflict (user_id) do nothing`,
      [userId, activityDay],
    );
    const result = await tx.query<WalletAccount>(
      `select balance, daily_recharged_fcfa, activity_day::text as activity_day
       from wallet_accounts where user_id = $1 for update`,
      [userId],
    );
    const account = result.rows[0];
    if (!account) throw new ConflictException("Le portefeuille n’a pas pu être initialisé.");
    if (account.activity_day !== activityDay) {
      await tx.query(
        `update wallet_accounts set activity_day = $2::date, daily_recharged_fcfa = 0, updated_at = now()
         where user_id = $1`,
        [userId, activityDay],
      );
      return { ...account, activity_day: activityDay, daily_recharged_fcfa: 0 };
    }
    return account;
  }

  private async ledgerByIdempotencyKey(
    tx: DatabaseTransaction,
    userId: string,
    idempotencyKey: string,
  ): Promise<WalletLedgerEntryRow | null> {
    const result = await tx.query<WalletLedgerEntryRow>(
      `select id, operation, credit_delta, amount_fcfa, description, gift_id, created_at,
              provider_reference
       from wallet_ledger where user_id = $1 and idempotency_key = $2`,
      [userId, idempotencyKey],
    );
    return result.rows[0] ?? null;
  }

  private async historyInTransaction(
    tx: DatabaseTransaction,
    userId: string,
    cursor: WalletHistoryCursor | null,
    limit: number,
  ): Promise<{ items: WalletLedgerEntry[]; nextCursor: WalletHistoryCursor | null }> {
    const result = await tx.query<WalletLedgerEntryRow>(
      `select id, operation, credit_delta, amount_fcfa, description, gift_id, created_at
       from wallet_ledger where user_id = $1
         and ($2::timestamptz is null or (created_at, id) < ($2::timestamptz, $3::uuid))
       order by created_at desc, id desc limit $4`,
      [userId, cursor?.createdAt ?? null, cursor?.id ?? null, limit + 1],
    );
    const hasMore = result.rows.length > limit;
    const rows = hasMore ? result.rows.slice(0, limit) : result.rows;
    const items = rows.map(mapLedgerEntry);
    const last = rows.at(-1);
    return {
      items,
      nextCursor: hasMore && last ? { createdAt: last.created_at, id: last.id } : null,
    };
  }

  private async insertLedger(
    tx: DatabaseTransaction,
    input: {
      id?: string;
      userId: string;
      operation: WalletOperation;
      creditDelta: number;
      amountFcfa: number;
      description: string;
      giftId: string | null;
      idempotencyKey: string;
      provider?: string;
      providerReference?: string;
    },
  ): Promise<WalletLedgerEntry> {
    const result = await tx.query<WalletLedgerEntryRow>(
      `insert into wallet_ledger
         (id, user_id, operation, credit_delta, amount_fcfa, description, gift_id,
          idempotency_key, provider, provider_reference)
       values ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10)
       returning id, operation, credit_delta, amount_fcfa, description, gift_id, created_at`,
      [
        input.id ?? randomUUID(),
        input.userId,
        input.operation,
        input.creditDelta,
        input.amountFcfa,
        input.description,
        input.giftId,
        input.idempotencyKey,
        input.provider ?? null,
        input.providerReference ?? null,
      ],
    );
    const row = result.rows[0];
    if (!row) throw new ConflictException("L’écriture du portefeuille n’a pas été conservée.");
    return mapLedgerEntry(row);
  }
}

interface WalletLedgerEntryRow {
  id: string;
  operation: WalletOperation;
  credit_delta: number;
  amount_fcfa: number;
  description: string;
  gift_id: string | null;
  created_at: Date;
  provider_reference?: string | null;
}

function mapLedgerEntry(row: WalletLedgerEntryRow): WalletLedgerEntry {
  return {
    id: row.id,
    receiptNumber: `AR-${row.id.replaceAll("-", "").slice(0, 12).toUpperCase()}`,
    operation: row.operation,
    creditDelta: row.credit_delta,
    amountFcfa: row.amount_fcfa,
    description: row.description,
    giftId: row.gift_id,
    createdAt: row.created_at,
  };
}
