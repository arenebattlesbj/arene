import { normalizeEmail, normalizePhone } from "../auth/auth.ts";
import { ConflictException, Inject, Injectable } from "@nestjs/common";
import type { Pool, PoolClient } from "pg";
import { randomUUID } from "node:crypto";
import { DB_POOL, type DatabaseTransaction } from "../db/database.ts";
import { walletGift } from "./wallet.ts";

export type WalletOperation = "recharge" | "gift_purchase" | "gift_send" | "refund";

export interface WalletLedgerEntry {
  id: string;
  receiptNumber: string;
  operation: WalletOperation;
  creditDelta: number;
  amountFcfa: number;
  description: string;
  giftId: string | null;
  paymentMethod: string | null;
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
  dailyRechargeLimitFcfa: number;
  inventory: Array<{ giftId: string; quantity: number }>;
  transactions: WalletLedgerEntry[];
  receivedGifts: Array<{
    receiptNumber: string;
    giftId: string;
    description: string;
    amountFcfa: number;
    energyGain: number;
    createdAt: Date;
  }>;
  nextCursor: WalletHistoryCursor | null;
}

export interface WalletHistoryCursor {
  createdAt: Date;
  id: string;
}

interface WalletAccount {
  balance: number;
  daily_recharged_fcfa: number;
  daily_recharge_limit_fcfa: number;
  activity_day: string;
}

export interface FedapayIntent {
  id: string;
  userId: string;
  packId: string;
  amountFcfa: number;
  credits: number;
  providerTransactionId: string | null;
  paymentUrl: string | null;
  status: "creating" | "pending" | "credited" | "failed";
}

export interface RechargeTarget {
  userId: string;
  pseudo: string;
  email: string;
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
      const inventory = await tx.query<{ gift_id: string; quantity: number }>(
        `select gift_id, quantity from wallet_gift_inventory
         where user_id = $1 and quantity > 0 order by gift_id`,
        [userId],
      );
      const page = await this.historyInTransaction(tx, userId, null, 50);
      const receivedGifts = await tx.query<WalletReceivedGiftRow>(
        `select ledger.id, ledger.description, sends.gift_id, sends.energy_gain,
                sends.created_at
         from battle_gift_sends sends
         join battles battle on battle.id = sends.battle_id
         join wallet_ledger ledger on ledger.id = sends.ledger_id
         where (sends.side = 'A' and battle.creator_a = $1::text)
            or (sends.side = 'B' and battle.creator_b = $1::text)
         order by sends.created_at desc, sends.id desc
         limit 50`,
        [userId],
      );
      return {
        credits: account.balance,
        dailyRechargedFcfa: account.daily_recharged_fcfa,
        dailyRechargeLimitFcfa: account.daily_recharge_limit_fcfa,
        inventory: inventory.rows.map((row) => ({ giftId: row.gift_id, quantity: row.quantity })),
        transactions: page.items,
        receivedGifts: receivedGifts.rows.map((row) => {
          const gift = walletGift(row.gift_id);
          return {
            receiptNumber: `AR-${row.id.replaceAll("-", "").slice(0, 12).toUpperCase()}`,
            giftId: row.gift_id,
            description: gift?.name ?? row.description,
            amountFcfa: gift?.priceFcfa ?? 0,
            energyGain: row.energy_gain,
            createdAt: row.created_at,
          };
        }),
        nextCursor: page.nextCursor,
      };
    });
  }

  async setDailyRechargeLimit(userId: string, activityDay: string, limitFcfa: number): Promise<number> {
    return this.transaction(async (tx) => {
      await this.accountForUpdate(tx, userId, activityDay);
      const result = await tx.query<{ daily_recharge_limit_fcfa: number }>(
        `update wallet_accounts set daily_recharge_limit_fcfa = $2, updated_at = now()
           where user_id = $1 and daily_recharge_limit_fcfa >= $2
           returning daily_recharge_limit_fcfa`,
          [userId, limitFcfa],
        );
        const row = result.rows[0];
        if (!row) throw new ConflictException("Le plafond ne peut qu’être abaissé, jamais augmenté.");
      return row.daily_recharge_limit_fcfa;
    });
  }

  async history(
    userId: string,
    cursor: WalletHistoryCursor | null,
    limit: number,
  ): Promise<{ items: WalletLedgerEntry[]; nextCursor: WalletHistoryCursor | null }> {
    return this.transaction((tx) => this.historyInTransaction(tx, userId, cursor, limit));
  }

  async findRechargeTarget(identifier: string): Promise<RechargeTarget | null> {
    const result = await this.pool.query<{
      id: string;
      pseudo: string;
      email: string;
    }>(
      `select id, pseudo, email from users
       where status = 'active' and email_verified_at is not null
         and (lower(pseudo) = lower($1) or lower(email) = $2 or phone = $3)
       order by id limit 2`,
      [identifier, normalizeEmail(identifier), normalizePhone(identifier)],
    );
    if (result.rows.length !== 1) return null;
    const row = result.rows[0];
    if (!row) return null;
    return { userId: row.id, pseudo: row.pseudo, email: row.email };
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
      const existingPurchase = await tx.query<
        WalletLedgerEntryRow & {
          user_id: string;
          credits: number;
          payment_amount_fcfa: number;
        }
      >(
        `select payment.user_id, payment.credits,
                payment.amount_fcfa as payment_amount_fcfa,
                ledger.id, ledger.operation, ledger.credit_delta, ledger.amount_fcfa,
                ledger.description, ledger.gift_id, ledger.provider,
                ledger.provider_reference, ledger.created_at
         from wallet_payments payment
         join wallet_ledger ledger on ledger.id = payment.ledger_id
         where payment.provider = 'google_play' and payment.provider_reference = $1
         for update of payment`,
        [input.purchaseToken],
      );
      const previousPurchase = existingPurchase.rows[0];
      if (previousPurchase) {
        if (
          previousPurchase.user_id !== input.userId ||
          previousPurchase.credits !== input.credits ||
          previousPurchase.payment_amount_fcfa !== input.priceFcfa
        ) {
          throw new ConflictException("Cet achat Google Play a déjà été utilisé.");
        }
        return { entry: mapLedgerEntry(previousPurchase), replay: true };
      }
      if (input.consumptionState !== 0) {
        throw new ConflictException("Cet achat Google Play a déjà été consommé.");
      }
      const pending = await this.pendingFedapayAmount(tx, input.userId, input.activityDay);
      if (account.daily_recharged_fcfa + pending + input.priceFcfa > account.daily_recharge_limit_fcfa) {
        throw new ConflictException(
          `Tu as atteint ta limite du jour de ${account.daily_recharge_limit_fcfa} FCFA. Elle se remet à zéro à minuit.`,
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

  async createFedapayIntent(input: {
    userId: string;
    activityDay: string;
    idempotencyKey: string;
    packId: string;
    amountFcfa: number;
    credits: number;
  }): Promise<{ intent: FedapayIntent; replay: boolean }> {
    return this.transaction(async (tx) => {
      const account = await this.accountForUpdate(tx, input.userId, input.activityDay);
      const existing = await tx.query<FedapayIntentRow>(
        `select id, user_id, pack_id, amount_fcfa, credits, provider_transaction_id,
                payment_url, status
         from wallet_fedapay_intents where user_id = $1 and idempotency_key = $2
         for update`,
        [input.userId, input.idempotencyKey],
      );
      const row = existing.rows[0];
      if (row) {
        if (row.pack_id !== input.packId || row.amount_fcfa !== input.amountFcfa || row.credits !== input.credits) {
          throw new ConflictException("Cette clé d’idempotence est déjà utilisée pour une autre opération.");
        }
        if (row.status === "creating") {
          throw new ConflictException("Cette recharge est déjà en cours de création.");
        }
        if (row.status === "failed") {
          throw new ConflictException("Cette recharge a échoué. Utilise une nouvelle demande.");
        }
        return { intent: mapFedapayIntent(row), replay: true };
      }

      const pending = await this.pendingFedapayAmount(tx, input.userId, input.activityDay);
      if (account.daily_recharged_fcfa + pending + input.amountFcfa > account.daily_recharge_limit_fcfa) {
        throw new ConflictException(
          `Tu as atteint ta limite du jour de ${account.daily_recharge_limit_fcfa} FCFA. Elle se remet à zéro à minuit.`,
        );
      }
      const created = await tx.query<FedapayIntentRow>(
        `insert into wallet_fedapay_intents
           (user_id, pack_id, amount_fcfa, credits, activity_day, idempotency_key, status)
         values ($1, $2, $3, $4, $5::date, $6, 'creating')
         returning id, user_id, pack_id, amount_fcfa, credits, provider_transaction_id,
                   payment_url, status`,
        [input.userId, input.packId, input.amountFcfa, input.credits, input.activityDay, input.idempotencyKey],
      );
      const intent = created.rows[0];
      if (!intent) throw new ConflictException("La demande de recharge n’a pas été conservée.");
      return { intent: mapFedapayIntent(intent), replay: false };
    });
  }

  async attachFedapayTransaction(intentId: string, transactionId: string, paymentUrl: string): Promise<void> {
    const result = await this.pool.query(
      `update wallet_fedapay_intents
       set provider_transaction_id = $2, payment_url = $3, status = 'pending', updated_at = now()
       where id = $1 and status = 'creating'`,
      [intentId, transactionId, paymentUrl],
    );
    if (result.rowCount !== 1) throw new ConflictException("La transaction FedaPay n’a pas été associée.");
  }

  async failFedapayIntent(intentId: string): Promise<void> {
    await this.pool.query(
      `update wallet_fedapay_intents set status = 'failed', updated_at = now()
       where id = $1 and status = 'creating'`,
      [intentId],
    );
  }

  async failFedapayTransaction(transactionId: string): Promise<void> {
    await this.pool.query(
      `update wallet_fedapay_intents set status = 'failed', updated_at = now()
       where provider_transaction_id = $1 and status = 'pending'`,
      [transactionId],
    );
  }

  async fedapayIntentByTransactionId(transactionId: string): Promise<FedapayIntent | null> {
    const result = await this.pool.query<FedapayIntentRow>(
      `select id, user_id, pack_id, amount_fcfa, credits, provider_transaction_id,
              payment_url, status
       from wallet_fedapay_intents where provider_transaction_id = $1`,
      [transactionId],
    );
    const row = result.rows[0];
    return row ? mapFedapayIntent(row) : null;
  }

  async pendingFedapayIntents(): Promise<FedapayIntent[]> {
    const result = await this.pool.query<FedapayIntentRow>(
      `select id, user_id, pack_id, amount_fcfa, credits, provider_transaction_id,
              payment_url, status
       from wallet_fedapay_intents
       where status = 'pending'
         and provider_transaction_id is not null
         and updated_at >= now() - interval '24 hours'
       order by updated_at asc
       limit 500`,
    );
    return result.rows.map(mapFedapayIntent);
  }

  async creditFedapayIntent(input: {
    transactionId: string;
    verifiedAmountFcfa: number;
    activityDay: string;
  }): Promise<{ entry: WalletLedgerEntry; replay: boolean }> {
    return this.transaction(async (tx) => {
      const intentResult = await tx.query<FedapayIntentRow & { activity_day: string }>(
        `select id, user_id, pack_id, amount_fcfa, credits, provider_transaction_id,
                payment_url, status, activity_day::text as activity_day
         from wallet_fedapay_intents where provider_transaction_id = $1 for update`,
        [input.transactionId],
      );
      const intent = intentResult.rows[0];
      if (!intent) throw new ConflictException("La recharge FedaPay est introuvable.");
      if (intent.status === "credited") {
        const existing = await this.ledgerByIdempotencyKey(tx, intent.user_id, `fedapay:${intent.id}`);
        if (!existing) throw new ConflictException("Le reçu de recharge FedaPay est introuvable.");
        return { entry: mapLedgerEntry(existing), replay: true };
      }
      if (intent.status !== "pending" || intent.amount_fcfa !== input.verifiedAmountFcfa) {
        throw new ConflictException("La transaction FedaPay ne correspond pas à la recharge attendue.");
      }
      const account = await this.accountForUpdate(tx, intent.user_id, input.activityDay);
      const pending = await this.pendingFedapayAmount(tx, intent.user_id, input.activityDay, intent.id);
      if (account.daily_recharged_fcfa + pending + intent.amount_fcfa > account.daily_recharge_limit_fcfa) {
        throw new ConflictException("Cette transaction dépasse la limite de recharge du jour.");
      }
      const entry = await this.insertLedger(tx, {
        userId: intent.user_id,
        operation: "recharge",
        creditDelta: intent.credits,
        amountFcfa: intent.amount_fcfa,
        description: `Recharge de ${intent.credits} crédits · Mobile Money`,
        giftId: null,
        idempotencyKey: `fedapay:${intent.id}`,
        provider: "fedapay",
        providerReference: input.transactionId,
      });
      await tx.query(
        `update wallet_accounts
         set balance = balance + $2, daily_recharged_fcfa = daily_recharged_fcfa + $3, updated_at = now()
         where user_id = $1`,
        [intent.user_id, intent.credits, intent.amount_fcfa],
      );
      await tx.query(
        `update wallet_fedapay_intents set status = 'credited', updated_at = now() where id = $1`,
        [intent.id],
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
      `select balance, daily_recharged_fcfa, daily_recharge_limit_fcfa,
              activity_day::text as activity_day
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

  private async pendingFedapayAmount(
    tx: DatabaseTransaction,
    userId: string,
    activityDay: string,
    exceptIntentId?: string,
  ): Promise<number> {
    const result = await tx.query<{ amount: number }>(
      `select coalesce(sum(amount_fcfa), 0)::integer as amount
       from wallet_fedapay_intents
       where user_id = $1 and activity_day = $2::date and status in ('creating', 'pending')
         and ($3::uuid is null or id <> $3::uuid)`,
      [userId, activityDay, exceptIntentId ?? null],
    );
    return result.rows[0]?.amount ?? 0;
  }

  private async ledgerByIdempotencyKey(
    tx: DatabaseTransaction,
    userId: string,
    idempotencyKey: string,
  ): Promise<WalletLedgerEntryRow | null> {
    const result = await tx.query<WalletLedgerEntryRow>(
      `select id, operation, credit_delta, amount_fcfa, description, gift_id, created_at,
              provider_reference, provider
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
      `select id, operation, credit_delta, amount_fcfa, description, gift_id, provider, created_at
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
       returning id, operation, credit_delta, amount_fcfa, description, gift_id, provider, created_at`,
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
  provider?: string | null;
  created_at: Date;
  provider_reference?: string | null;
}

interface WalletReceivedGiftRow {
  id: string;
  description: string;
  gift_id: string;
  energy_gain: number;
  created_at: Date;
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
    paymentMethod: row.provider ?? null,
    createdAt: row.created_at,
  };
}

interface FedapayIntentRow {
  id: string;
  user_id: string;
  pack_id: string;
  amount_fcfa: number;
  credits: number;
  provider_transaction_id: string | null;
  payment_url: string | null;
  status: FedapayIntent["status"];
}

function mapFedapayIntent(row: FedapayIntentRow): FedapayIntent {
  return {
    id: row.id,
    userId: row.user_id,
    packId: row.pack_id,
    amountFcfa: row.amount_fcfa,
    credits: row.credits,
    providerTransactionId: row.provider_transaction_id,
    paymentUrl: row.payment_url,
    status: row.status,
  };
}
