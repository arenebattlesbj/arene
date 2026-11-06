import assert from "node:assert/strict";
import { randomBytes, randomUUID, createHmac } from "node:crypto";
import { after, before, describe, it } from "node:test";
import pg from "pg";
import type { AppConfig } from "../config.ts";
import { createPool, migrate } from "../db/database.ts";
import {
  type FedapayProvider,
  type FedapayTransaction,
} from "./fedapay-provider.ts";
import type { GooglePlayPurchase, GooglePlayPublisher } from "./google-play-publisher.ts";
import { WalletFinanceRepository } from "./wallet-finance.repository.ts";
import { WalletFinanceService } from "./wallet-finance.service.ts";
import { WalletRepository } from "./wallet.repository.ts";
import { WalletService } from "./wallet.service.ts";

const databaseUrl = process.env.DATABASE_URL_TEST;
const DAY = 24 * 60 * 60 * 1000;

describe("portefeuille PostgreSQL", { skip: databaseUrl ? false : "DATABASE_URL_TEST absent" }, () => {
  const schema = `test_wallet_${randomBytes(4).toString("hex")}`;
  const admin = new pg.Pool({ connectionString: databaseUrl });
  const db = createPool({ databaseUrl: databaseUrl ?? "", databaseSchema: schema });
  let now = new Date("2026-11-01T18:00:00Z");
  let firstUser = "";
  let secondUser = "";
  let service: WalletService;
  let finance: WalletFinanceService;
  let publisher: FakeGooglePlayPublisher;
  let fedapay: FakeFedapayProvider;

  before(async () => {
    await admin.query(`create schema ${schema}`);
    await migrate(db);
    firstUser = (await db.query<{ id: string }>(
      "insert into users (email, email_verified_at, pseudo) values ('wallet-one@example.test', now(), 'WalletOne') returning id",
    )).rows[0]!.id;
    secondUser = (await db.query<{ id: string }>(
      "insert into users (email, email_verified_at, pseudo) values ('wallet-two@example.test', now(), 'WalletTwo') returning id",
    )).rows[0]!.id;
    await db.query("insert into user_roles (user_id, role) values ($1, 'createur_verifie')", [firstUser]);
    publisher = new FakeGooglePlayPublisher();
    const config: AppConfig = {
      port: 0,
      databaseUrl: databaseUrl ?? "",
      databaseSchema: schema,
      redisUrl: "redis://localhost:6379",
      regieToken: "",
      devIdentity: false,
      tickMs: 0,
      nodeEnv: "test",
      jwtSecret: "wallet-test-secret-0123456789abcdef",
      googleClientIds: [],
      facebookAppId: "",
      facebookAppSecret: "",
      googlePlayCreditsProductId: "arene_credits_1000",
      fedapaySecretKey: "test-fedapay-key",
      fedapayWebhookSecret: "test-fedapay-webhook-secret",
      fedapayEnvironment: "sandbox",
      fedapayReturnUrl: "https://recharge.example.test/retour",
    };
    const walletRepository = new WalletRepository(db);
    service = new WalletService(
      walletRepository,
      publisher,
      { now: () => new Date(now) },
      config,
    );
    fedapay = new FakeFedapayProvider();
    finance = new WalletFinanceService(
      walletRepository,
      new WalletFinanceRepository(db),
      fedapay,
      config,
      { now: () => new Date(now) },
    );
  });

  after(async () => {
    await db.end();
    await admin.query(`drop schema ${schema} cascade`);
    await admin.end();
  });

  it("crédite seulement les achats confirmés, sous le plafond, une seule fois", async () => {
    for (let index = 0; index < 6; index += 1) {
      publisher.add(`purchase-${index}`);
    }
    const results = await Promise.allSettled(
      Array.from({ length: 6 }, (_, index) =>
        service.rechargeWithGooglePlay({
          userId: firstUser,
          accountVerified: true,
          idempotencyKey: `recharge-key-${index}`,
          packId: "credits-1000",
          purchaseToken: `purchase-${index}`,
        }),
      ),
    );
    assert.equal(results.filter((result) => result.status === "fulfilled").length, 5);
    assert.equal(results.filter((result) => result.status === "rejected").length, 1);
    const snapshot = await service.snapshot(firstUser);
    assert.equal(snapshot.credits, 5000);
    assert.equal(snapshot.dailyRechargedFcfa, 5000);
    assert.equal(publisher.consumed.length, 5);

    const replay = await service.rechargeWithGooglePlay({
      userId: firstUser,
      accountVerified: true,
      idempotencyKey: "recharge-key-0",
      packId: "credits-1000",
      purchaseToken: "purchase-0",
    });
    assert.equal(replay.replay, true);
    assert.equal((await service.snapshot(firstUser)).credits, 5000);
    const restored = await service.rechargeWithGooglePlay({
      userId: firstUser,
      accountVerified: true,
      idempotencyKey: "restored-purchase-new-key",
      packId: "credits-1000",
      purchaseToken: "purchase-0",
    });
    assert.equal(restored.replay, true);
    assert.equal((await service.snapshot(firstUser)).credits, 5000);

    await assert.rejects(
      service.rechargeWithGooglePlay({
        userId: secondUser,
        accountVerified: true,
        idempotencyKey: "recharge-second-user",
        packId: "credits-1000",
        purchaseToken: "purchase-0",
      }),
    );
    assert.equal((await service.snapshot(secondUser)).credits, 0);
  });

  it("ajoute le cadeau acheté à l’inventaire et ne compte pas l’achat comme recharge", async () => {
    const first = await service.purchaseGift({
      userId: firstUser,
      accountVerified: true,
      idempotencyKey: "buy-tambour-1",
      giftId: "tambour",
    });
    const replay = await service.purchaseGift({
      userId: firstUser,
      accountVerified: true,
      idempotencyKey: "buy-tambour-1",
      giftId: "tambour",
    });
    assert.equal(first.transaction.receiptNumber, replay.transaction.receiptNumber);
    assert.equal(first.credits, 4950);
    assert.equal(first.inventory.find((item) => item.giftId === "tambour")?.quantity, 1);
    assert.equal((await service.snapshot(firstUser)).dailyRechargedFcfa, 5000);
    assert.equal(
      (await db.query("select count(*)::integer as count from wallet_ledger where user_id = $1", [firstUser])).rows[0]?.count,
      6,
    );

    await assert.rejects(
      db.query("update wallet_ledger set description = 'modifié' where user_id = $1", [firstUser]),
      { message: /en ajout seul/u },
    );
    await assert.rejects(
      service.purchaseGift({
        userId: firstUser,
        accountVerified: true,
        idempotencyKey: "buy-tambour-1",
        giftId: "flamme",
      }),
    );
  });

  it("affiche au créateur les cadeaux reçus sans les transformer en revenus", async () => {
    const balanceBefore = (await service.snapshot(firstUser)).credits;
    publisher.add("gift-history-funding");
    await service.rechargeWithGooglePlay({
      userId: secondUser,
      accountVerified: true,
      idempotencyKey: "gift-history-recharge",
      packId: "credits-1000",
      purchaseToken: "gift-history-funding",
    });
    await service.purchaseGift({
      userId: secondUser,
      accountVerified: true,
      idempotencyKey: "gift-history-buy",
      giftId: "tambour",
    });
    await db.query(
      `insert into battles
         (id, creator_a, creator_b, jurors, final_tier_min_supporters, status, special_event)
       values ('wallet-gift-history', $1, $2, '{}', 1, 'LIVE', false)`,
      [firstUser, secondUser],
    );
    await service.sendGiftFromInventory(
      {
        userId: secondUser,
        accountVerified: true,
        idempotencyKey: "gift-history-send",
        giftId: "tambour",
        battleId: "wallet-gift-history",
        side: "A",
        eventSeq: 1,
      },
      async () => {},
    );

    const snapshot = await service.snapshot(firstUser);
    assert.equal(snapshot.receivedGifts.length, 1);
    assert.equal(snapshot.receivedGifts[0]?.giftId, "tambour");
    assert.equal(snapshot.receivedGifts[0]?.amountFcfa, 50);
    assert.equal(snapshot.receivedGifts[0]?.energyGain, 5);
    assert.equal(snapshot.credits, balanceBefore);
  });

  it("refuse les achats non confirmés et les comptes non vérifiés sans crédit", async () => {
    publisher.add("pending", { purchaseState: 2 });
    const balanceBefore = (await service.snapshot(secondUser)).credits;
    const verificationCount = publisher.verified.length;
    await assert.rejects(
      service.rechargeWithGooglePlay({
        userId: secondUser,
        accountVerified: true,
        idempotencyKey: "pending-buy",
        packId: "credits-1000",
        purchaseToken: "pending",
      }),
    );
    await assert.rejects(
      service.purchaseGift({
        userId: secondUser,
        accountVerified: false,
        idempotencyKey: "unverified-gift",
        giftId: "tambour",
      }),
    );
    assert.equal((await service.snapshot(secondUser)).credits, balanceBefore);
    assert.equal(publisher.verified.includes("pending"), true);
    assert.equal(publisher.verified.length, verificationCount + 1);
  });

  it("réinitialise le plafond au nouveau jour béninois sans perdre le solde", async () => {
    now = new Date(now.getTime() + DAY);
    publisher.add("next-day");
    const result = await service.rechargeWithGooglePlay({
      userId: firstUser,
      accountVerified: true,
      idempotencyKey: "next-day-recharge",
      packId: "credits-1000",
      purchaseToken: "next-day",
    });
    assert.equal(result.replay, false);
    const snapshot = await service.snapshot(firstUser);
    assert.equal(snapshot.credits, 5950);
    assert.equal(snapshot.dailyRechargedFcfa, 1000);
  });

  it("réserve la recharge FedaPay, refuse une fausse signature et crédite une transaction vérifiée une fois", async () => {
    const balanceBefore = (await service.snapshot(secondUser)).credits;
    const created = await finance.createFedapayRecharge({
      target: "WalletTwo",
      packId: "credits-1000",
      idempotencyKey: "fedapay-idem-1",
    });
    const replay = await finance.createFedapayRecharge({
      target: "WalletTwo",
      packId: "credits-1000",
      idempotencyKey: "fedapay-idem-1",
    });
    assert.equal(created.replay, false);
    assert.equal(replay.replay, true);
    assert.equal(replay.transactionId, created.transactionId);
    assert.equal(fedapay.created.length, 1);
    await assert.rejects(
      finance.handleFedapayWebhook(
        signedFedapayEvent(
          { name: "transaction.approved", entity: { id: created.transactionId } },
          "mauvaise-signature",
          Math.floor(new Date(now).getTime() / 1000),
        ),
      ),
      { message: "Signature FedaPay invalide." },
    );
    await assert.rejects(
      finance.handleFedapayWebhook(
        signedFedapayEvent(
          { name: "transaction.approved", entity: { id: created.transactionId } },
          "test-fedapay-webhook-secret",
          Math.floor(new Date(now).getTime() / 1000) - 3600,
        ),
      ),
      { message: "Signature FedaPay expirée." },
    );
    await assert.rejects(
      finance.handleFedapayWebhook({
        signature: signedFedapayEvent({ name: "transaction.approved" }, "test-fedapay-webhook-secret", Math.floor(new Date(now).getTime() / 1000)).signature,
        rawBody: JSON.stringify({ name: "transaction.approved", entity: { id: created.transactionId } }),
      }),
      { message: "Signature FedaPay invalide." },
    );
    fedapay.setTransaction(created.transactionId, {
      id: created.transactionId,
      amountFcfa: 1000,
      status: "approved",
      customMetadata: { arene_intent_id: fedapay.created[0]!.intentId },
    });
    const event = { name: "transaction.approved", entity: { id: created.transactionId } };
    const first = await finance.handleFedapayWebhook(
      signedFedapayEvent(event, "test-fedapay-webhook-secret", Math.floor(new Date(now).getTime() / 1000)),
    );
    const second = await finance.handleFedapayWebhook(
      signedFedapayEvent(event, "test-fedapay-webhook-secret", Math.floor(new Date(now).getTime() / 1000)),
    );
    assert.equal(first.replay, false);
    assert.equal(second.replay, true);
    const snapshot = await service.snapshot(secondUser);
    assert.equal(snapshot.credits, balanceBefore + 1000);
    assert.equal(snapshot.dailyRechargedFcfa, 1000);
    assert.equal(snapshot.transactions[0]?.paymentMethod, "fedapay");
  });

  it("crédite une recharge approuvée même si la notification FedaPay a été perdue", async () => {
    const balanceBefore = (await service.snapshot(secondUser)).credits;
    const created = await finance.createFedapayRecharge({
      target: "WalletTwo",
      packId: "credits-500",
      idempotencyKey: "fedapay-poll-recovery-1",
    });
    const intent = fedapay.created.find((item) => item.transactionId === created.transactionId);
    assert.ok(intent);
    fedapay.setTransaction(created.transactionId, {
      id: created.transactionId,
      amountFcfa: 500,
      status: "approved",
      customMetadata: { arene_intent_id: intent.intentId },
    });

    await finance.verifyPendingFedapayTransactions();
    await finance.verifyPendingFedapayTransactions();

    const snapshot = await service.snapshot(secondUser);
    assert.equal(snapshot.credits, balanceBefore + 500);
    assert.equal(snapshot.dailyRechargedFcfa, 1500);
  });

  it("trouve le compte à recharger par son e-mail, son pseudo ou son numéro", async () => {
    const repository = new WalletRepository(db);
    const created = await db.query<{ id: string }>(
      "insert into users (email, email_verified_at, pseudo, phone) values ('recharge-cible@example.test', now(), 'RechargeCible', '+2290197000001') returning id",
    );
    const id = created.rows[0]!.id;
    for (const identifier of ["Recharge-Cible@Example.test", "rechargecible", "01 97 00 00 01", "+2290197000001"]) {
      assert.equal((await repository.findRechargeTarget(identifier))?.userId, id, identifier);
    }
    assert.equal(await repository.findRechargeTarget("inconnu@example.test"), null);
  });

  it("baisse le plafond sans permettre de le relever", async () => {
    assert.equal((await service.snapshot(secondUser)).dailyRechargeLimitFcfa, 5000);
    await service.setDailyRechargeLimit(secondUser, 1000);
    assert.equal((await service.snapshot(secondUser)).dailyRechargeLimitFcfa, 1000);
    await assert.rejects(service.setDailyRechargeLimit(secondUser, 1001), {
      message: "Le plafond ne peut qu’être abaissé, jamais augmenté.",
    });
    publisher.add("limit-recharge");
    await assert.rejects(
      service.rechargeWithGooglePlay({
        userId: secondUser,
        accountVerified: true,
        idempotencyKey: "limit-after-fedapay",
        packId: "credits-1000",
        purchaseToken: "limit-recharge",
      }),
      { message: /limite du jour/u },
    );
  });

  it("journalise les revenus et chaque étape d’un retrait sans double versement", async () => {
    const referenceId = randomUUID();
    const income = await finance.recordCreatorIncome({
      creatorId: firstUser,
      operation: "battle_cachet",
      amountFcfa: 6000,
      referenceId,
    });
    const replayedIncome = await finance.recordCreatorIncome({
      creatorId: firstUser,
      operation: "battle_cachet",
      amountFcfa: 6000,
      referenceId,
    });
    assert.equal(replayedIncome.id, income.id);

    const requested = await finance.requestWithdrawal({
      creatorId: firstUser,
      amountFcfa: 2000,
      mobileNumber: "+229 90 12 34 56",
      idempotencyKey: "withdrawal-request-1",
    });
    const replayedRequest = await finance.requestWithdrawal({
      creatorId: firstUser,
      amountFcfa: 2000,
      mobileNumber: "+229 90 12 34 56",
      idempotencyKey: "withdrawal-request-1",
    });
    assert.equal(requested.balanceFcfa, 4000);
    assert.equal(replayedRequest.replay, true);
    await assert.rejects(
      finance.requestWithdrawal({
        creatorId: firstUser,
        amountFcfa: 1000,
        mobileNumber: "+22990123456",
        idempotencyKey: "withdrawal-request-2",
      }),
      { message: "Un retrait est déjà en cours." },
    );
    await finance.transitionWithdrawal(requested.withdrawal.id, "validated");
    const paid = await finance.transitionWithdrawal(requested.withdrawal.id, "paid");
    const paidReplay = await finance.transitionWithdrawal(requested.withdrawal.id, "paid");
    assert.equal(paid.withdrawal.status, "paid");
    assert.equal(paidReplay.replay, true);
    const earnings = await finance.creatorEarnings(firstUser);
    assert.equal(earnings.balanceFcfa, 4000);
    assert.deepEqual(
      earnings.entries.map((entry) => entry.operation).sort(),
      ["battle_cachet", "withdrawal_paid", "withdrawal_requested"],
    );
    await assert.rejects(
      db.query("delete from creator_income_ledger where creator_id = $1", [firstUser]),
      { message: /en ajout seul/u },
    );
  });
});

class FakeGooglePlayPublisher implements GooglePlayPublisher {
  readonly consumed: string[] = [];
  readonly verified: string[] = [];
  private readonly purchases = new Map<string, GooglePlayPurchase>();

  add(purchaseToken: string, override: Partial<GooglePlayPurchase> = {}): void {
    this.purchases.set(purchaseToken, {
      productId: "arene_credits_1000",
      purchaseState: 0,
      consumptionState: 0,
      purchaseTimeMillis: String(Date.now()),
      orderId: randomUUID(),
      ...override,
    });
  }

  async getPurchase(productId: string, purchaseToken: string): Promise<GooglePlayPurchase> {
    this.verified.push(purchaseToken);
    const purchase = this.purchases.get(purchaseToken);
    if (!purchase || purchase.productId !== productId) throw new Error("Achat absent.");
    return purchase;
  }

  async consumePurchase(_productId: string, purchaseToken: string): Promise<void> {
    this.consumed.push(purchaseToken);
    const purchase = this.purchases.get(purchaseToken);
    if (purchase) purchase.consumptionState = 1;
  }
}

class FakeFedapayProvider implements FedapayProvider {
  readonly created: Array<{ intentId: string; transactionId: string }> = [];
  private readonly transactions = new Map<string, FedapayTransaction>();
  private nextId = 100;

  async createTransaction(input: {
    intentId: string;
    amountFcfa: number;
  }): Promise<{ transactionId: string; paymentUrl: string }> {
    const transactionId = String(this.nextId++);
    this.created.push({ intentId: input.intentId, transactionId });
    return { transactionId, paymentUrl: `https://checkout.fedapay.com/${transactionId}` };
  }

  setTransaction(transactionId: string, transaction: FedapayTransaction): void {
    this.transactions.set(transactionId, transaction);
  }

  async getTransaction(transactionId: string): Promise<FedapayTransaction> {
    const transaction = this.transactions.get(transactionId);
    if (!transaction) throw new Error("Transaction FedaPay absente.");
    return transaction;
  }
}

/** Signs an event exactly like FedaPay (X-FEDAPAY-SIGNATURE: t=…,s=HMAC-SHA256 of "t.body"). */
function signedFedapayEvent(
  event: unknown,
  secret: string,
  timestamp = Math.floor(Date.now() / 1000),
): { signature: string; rawBody: string } {
  const rawBody = JSON.stringify(event);
  const digest = createHmac("sha256", secret).update(`${timestamp}.${rawBody}`, "utf8").digest("hex");
  return { signature: `t=${timestamp},s=${digest}`, rawBody };
}
