import { ConflictException, ForbiddenException, Inject, Injectable, NotFoundException } from "@nestjs/common";
import type { Pool } from "pg";
import { DB_POOL, type DatabaseTransaction } from "../db/database.ts";

export type CreatorIncomeOperation = "battle_cachet" | "season_prize";
export type WithdrawalStatus = "requested" | "validated" | "paid" | "rejected";

export interface CreatorLedgerEntry {
  id: string;
  operation: string;
  amountFcfa: number;
  balanceDeltaFcfa: number;
  description: string;
  createdAt: Date;
}

export interface CreatorWithdrawal {
  id: string;
  creatorId: string;
  creatorName: string;
  amountFcfa: number;
  mobileNumber: string;
  status: WithdrawalStatus;
  createdAt: Date;
}

@Injectable()
export class WalletFinanceRepository {
  private readonly pool: Pool;

  constructor(@Inject(DB_POOL) pool: Pool) {
    this.pool = pool;
  }

  async recordIncome(input: {
    creatorId: string;
    operation: CreatorIncomeOperation;
    amountFcfa: number;
    referenceId: string;
  }): Promise<CreatorLedgerEntry> {
    return this.transaction(async (tx) => {
      await this.requireVerifiedCreator(tx, input.creatorId);
      const key = `regie:${input.operation}:${input.referenceId}`;
      const existing = await tx.query<CreatorLedgerRow>(
        `select id, operation, amount_fcfa, balance_delta_fcfa, description, created_at
         from creator_income_ledger where creator_id = $1 and idempotency_key = $2`,
        [input.creatorId, key],
      );
      if (existing.rows[0]) {
        const row = existing.rows[0];
        if (row.operation !== input.operation || row.amount_fcfa !== input.amountFcfa) {
          throw new ConflictException("Cette référence de revenu existe déjà avec un autre montant.");
        }
        return mapLedgerEntry(row);
      }
      const label = input.operation === "battle_cachet" ? "Cachet de bataille" : "Prix de saison";
      const result = await tx.query<CreatorLedgerRow>(
        `insert into creator_income_ledger
           (creator_id, operation, amount_fcfa, balance_delta_fcfa, reference_id, idempotency_key, description)
         values ($1, $2, $3, $3, $4, $5, $6)
         returning id, operation, amount_fcfa, balance_delta_fcfa, description, created_at`,
        [input.creatorId, input.operation, input.amountFcfa, input.referenceId, key, label],
      );
      const row = result.rows[0];
      if (!row) throw new ConflictException("Le revenu du créateur n’a pas été conservé.");
      return mapLedgerEntry(row);
    });
  }

  async creatorEarnings(creatorId: string): Promise<{
    balanceFcfa: number;
    entries: CreatorLedgerEntry[];
    withdrawals: CreatorWithdrawal[];
  }> {
    return this.transaction(async (tx) => {
      await this.requireVerifiedCreator(tx, creatorId);
      const [balance, entries, withdrawals] = await Promise.all([
        tx.query<{ balance: number }>(
          `select coalesce(sum(balance_delta_fcfa), 0)::integer as balance
           from creator_income_ledger where creator_id = $1`,
          [creatorId],
        ),
        tx.query<CreatorLedgerRow>(
          `select id, operation, amount_fcfa, balance_delta_fcfa, description, created_at
           from creator_income_ledger where creator_id = $1
           order by created_at desc, id desc limit 50`,
          [creatorId],
        ),
        tx.query<WithdrawalRow>(
          `select id, creator_id, amount_fcfa, mobile_number, status, created_at,
                  ''::text as creator_name
           from creator_withdrawals where creator_id = $1
           order by created_at desc limit 20`,
          [creatorId],
        ),
      ]);
      return {
        balanceFcfa: balance.rows[0]?.balance ?? 0,
        entries: entries.rows.map(mapLedgerEntry),
        withdrawals: withdrawals.rows.map(mapWithdrawal),
      };
    });
  }

  async requestWithdrawal(input: {
    creatorId: string;
    amountFcfa: number;
    mobileNumber: string;
    idempotencyKey: string;
  }): Promise<{ withdrawal: CreatorWithdrawal; balanceFcfa: number; replay: boolean }> {
    return this.transaction(async (tx) => {
      await tx.query("select id from users where id = $1 for update", [input.creatorId]);
      await this.requireVerifiedCreator(tx, input.creatorId);
      const previous = await tx.query<WithdrawalRow>(
        `select id, creator_id, amount_fcfa, mobile_number, status, created_at,
                ''::text as creator_name
         from creator_withdrawals where creator_id = $1 and idempotency_key = $2`,
        [input.creatorId, input.idempotencyKey],
      );
      if (previous.rows[0]) {
        const withdrawal = previous.rows[0];
        if (withdrawal.amount_fcfa !== input.amountFcfa || withdrawal.mobile_number !== input.mobileNumber) {
          throw new ConflictException("Cette clé d’idempotence est déjà utilisée pour un autre retrait.");
        }
        return {
          withdrawal: mapWithdrawal(withdrawal),
          balanceFcfa: await this.creatorBalance(tx, input.creatorId),
          replay: true,
        };
      }

      const openWithdrawal = await tx.query<{ id: string }>(
        `select id from creator_withdrawals
         where creator_id = $1 and status in ('requested', 'validated')`,
        [input.creatorId],
      );
      if (openWithdrawal.rows[0]) throw new ConflictException("Un retrait est déjà en cours.");
      const balanceFcfa = await this.creatorBalance(tx, input.creatorId);
      if (input.amountFcfa > balanceFcfa) {
        throw new ConflictException("Le solde retirable est insuffisant.");
      }

      const inserted = await tx.query<WithdrawalRow>(
        `insert into creator_withdrawals
           (creator_id, amount_fcfa, mobile_number, status, idempotency_key)
         values ($1, $2, $3, 'requested', $4)
         returning id, creator_id, amount_fcfa, mobile_number, status, created_at,
                   ''::text as creator_name`,
        [input.creatorId, input.amountFcfa, input.mobileNumber, input.idempotencyKey],
      );
      const row = inserted.rows[0];
      if (!row) throw new ConflictException("La demande de retrait n’a pas été conservée.");
      await this.insertLedger(tx, {
        creatorId: input.creatorId,
        operation: "withdrawal_requested",
        amountFcfa: input.amountFcfa,
        balanceDeltaFcfa: -input.amountFcfa,
        referenceId: row.id,
        idempotencyKey: `withdrawal:${row.id}:requested`,
        description: "Demande de retrait Mobile Money",
      });
      return {
        withdrawal: mapWithdrawal(row),
        balanceFcfa: balanceFcfa - input.amountFcfa,
        replay: false,
      };
    });
  }

  async withdrawalQueue(): Promise<CreatorWithdrawal[]> {
    const result = await this.pool.query<WithdrawalRow>(
      `select w.id, w.creator_id, w.amount_fcfa, w.mobile_number, w.status, w.created_at,
              u.pseudo as creator_name
       from creator_withdrawals w join users u on u.id = w.creator_id
       where w.status in ('requested', 'validated')
       order by w.created_at asc limit 200`,
    );
    return result.rows.map(mapWithdrawal);
  }

  async transitionWithdrawal(
    withdrawalId: string,
    status: "validated" | "paid" | "rejected",
  ): Promise<{ withdrawal: CreatorWithdrawal; replay: boolean }> {
    return this.transaction(async (tx) => {
      const selected = await tx.query<WithdrawalRow>(
        `select id, creator_id, amount_fcfa, mobile_number, status, created_at,
                ''::text as creator_name
         from creator_withdrawals where id = $1 for update`,
        [withdrawalId],
      );
      const row = selected.rows[0];
      if (!row) throw new NotFoundException("Ce retrait n’existe pas.");
      if (row.status === status) return { withdrawal: mapWithdrawal(row), replay: true };
      const allowed =
        (status === "validated" && row.status === "requested") ||
        (status === "rejected" && ["requested", "validated"].includes(row.status)) ||
        (status === "paid" && row.status === "validated");
      if (!allowed) throw new ConflictException("Cette étape ne correspond pas à l’état actuel du retrait.");
      await tx.query(
        `update creator_withdrawals set status = $2, updated_at = now() where id = $1`,
        [withdrawalId, status],
      );
      if (status === "rejected" || status === "paid") {
        await this.insertLedger(tx, {
          creatorId: row.creator_id,
          operation: status === "rejected" ? "withdrawal_rejected" : "withdrawal_paid",
          amountFcfa: row.amount_fcfa,
          balanceDeltaFcfa: status === "rejected" ? row.amount_fcfa : 0,
          referenceId: row.id,
          idempotencyKey: `withdrawal:${row.id}:${status}`,
          description: status === "rejected" ? "Retrait refusé · solde rétabli" : "Retrait payé par Mobile Money",
        });
      }
      return {
        withdrawal: { ...mapWithdrawal(row), status },
        replay: false,
      };
    });
  }

  private async requireVerifiedCreator(tx: DatabaseTransaction, creatorId: string): Promise<void> {
    const result = await tx.query<{ verified: boolean }>(
      `select exists (
         select 1 from user_roles where user_id = $1 and role = 'createur_verifie'
       ) as verified`,
      [creatorId],
    );
    if (!result.rows[0]?.verified) throw new ForbiddenException("Un créateur vérifié est nécessaire.");
  }

  private async creatorBalance(tx: DatabaseTransaction, creatorId: string): Promise<number> {
    const result = await tx.query<{ balance: number }>(
      `select coalesce(sum(balance_delta_fcfa), 0)::integer as balance
       from creator_income_ledger where creator_id = $1`,
      [creatorId],
    );
    return result.rows[0]?.balance ?? 0;
  }

  private async insertLedger(
    tx: DatabaseTransaction,
    input: {
      creatorId: string;
      operation: string;
      amountFcfa: number;
      balanceDeltaFcfa: number;
      referenceId: string;
      idempotencyKey: string;
      description: string;
    },
  ): Promise<void> {
    await tx.query(
      `insert into creator_income_ledger
         (creator_id, operation, amount_fcfa, balance_delta_fcfa, reference_id, idempotency_key, description)
       values ($1, $2, $3, $4, $5, $6, $7)`,
      [
        input.creatorId,
        input.operation,
        input.amountFcfa,
        input.balanceDeltaFcfa,
        input.referenceId,
        input.idempotencyKey,
        input.description,
      ],
    );
  }

  private async transaction<T>(work: (tx: DatabaseTransaction) => Promise<T>): Promise<T> {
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
}

interface CreatorLedgerRow {
  id: string;
  operation: string;
  amount_fcfa: number;
  balance_delta_fcfa: number;
  description: string;
  created_at: Date;
}

interface WithdrawalRow {
  id: string;
  creator_id: string;
  creator_name: string;
  amount_fcfa: number;
  mobile_number: string;
  status: WithdrawalStatus;
  created_at: Date;
}

function mapLedgerEntry(row: CreatorLedgerRow): CreatorLedgerEntry {
  return {
    id: row.id,
    operation: row.operation,
    amountFcfa: row.amount_fcfa,
    balanceDeltaFcfa: row.balance_delta_fcfa,
    description: row.description,
    createdAt: row.created_at,
  };
}

function mapWithdrawal(row: WithdrawalRow): CreatorWithdrawal {
  return {
    id: row.id,
    creatorId: row.creator_id,
    creatorName: row.creator_name,
    amountFcfa: row.amount_fcfa,
    mobileNumber: row.mobile_number,
    status: row.status,
    createdAt: row.created_at,
  };
}
