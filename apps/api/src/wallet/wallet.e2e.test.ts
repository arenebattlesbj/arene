import assert from "node:assert/strict";
import { randomBytes, randomUUID } from "node:crypto";
import { after, before, describe, it } from "node:test";
import pg from "pg";
import type { AppConfig } from "../config.ts";
import { createPool, migrate } from "../db/database.ts";
import type { GooglePlayPurchase, GooglePlayPublisher } from "./google-play-publisher.ts";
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
  let publisher: FakeGooglePlayPublisher;

  before(async () => {
    await admin.query(`create schema ${schema}`);
    await migrate(db);
    firstUser = (await db.query<{ id: string }>(
      "insert into users (email, email_verified_at, pseudo) values ('wallet-one@example.test', now(), 'WalletOne') returning id",
    )).rows[0]!.id;
    secondUser = (await db.query<{ id: string }>(
      "insert into users (email, email_verified_at, pseudo) values ('wallet-two@example.test', now(), 'WalletTwo') returning id",
    )).rows[0]!.id;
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
    };
    service = new WalletService(
      new WalletRepository(db),
      publisher,
      { now: () => new Date(now) },
      config,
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

  it("refuse les achats non confirmés et les comptes non vérifiés sans crédit", async () => {
    publisher.add("pending", { purchaseState: 2 });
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
    assert.equal((await service.snapshot(secondUser)).credits, 0);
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
