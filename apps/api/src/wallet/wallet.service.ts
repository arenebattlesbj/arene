import {
  BadRequestException,
  ConflictException,
  ForbiddenException,
  Inject,
  Injectable,
  ServiceUnavailableException,
} from "@nestjs/common";
import { CLOCK, type Clock } from "../clock.ts";
import { CONFIG, type AppConfig } from "../config.ts";
import type { DatabaseTransaction } from "../db/database.ts";
import {
  beninActivityDay,
  DAILY_RECHARGE_LIMIT_FCFA,
  rechargePack,
  walletGift,
  type WalletGift,
} from "./wallet.ts";
import {
  GOOGLE_PLAY_PUBLISHER,
  type GooglePlayPublisher,
} from "./google-play-publisher.ts";
import {
  WalletRepository,
  type WalletGiftSend,
  type WalletHistoryCursor,
} from "./wallet.repository.ts";

@Injectable()
export class WalletService {
  private readonly repository: WalletRepository;
  private readonly publisher: GooglePlayPublisher;
  private readonly clock: Clock;
  private readonly config: AppConfig;

  constructor(
    repository: WalletRepository,
    @Inject(GOOGLE_PLAY_PUBLISHER) publisher: GooglePlayPublisher,
    @Inject(CLOCK) clock: Clock,
    @Inject(CONFIG) config: AppConfig,
  ) {
    this.repository = repository;
    this.publisher = publisher;
    this.clock = clock;
    this.config = config;
  }

  async snapshot(userId: string) {
    const snapshot = await this.repository.snapshot(userId, beninActivityDay(this.clock.now()));
    return {
      ...snapshot,
      nextCursor: snapshot.nextCursor ? encodeCursor(snapshot.nextCursor) : null,
    };
  }

  async setDailyRechargeLimit(userId: string, limitFcfa: number) {
    if (!Number.isSafeInteger(limitFcfa) || limitFcfa < 0 || limitFcfa > DAILY_RECHARGE_LIMIT_FCFA) {
      throw new BadRequestException(`La limite doit être comprise entre 0 et ${DAILY_RECHARGE_LIMIT_FCFA} FCFA.`);
    }
    return {
      dailyRechargeLimitFcfa: await this.repository.setDailyRechargeLimit(
        userId,
        beninActivityDay(this.clock.now()),
        limitFcfa,
      ),
    };
  }

  async history(userId: string, cursorInput: string | undefined, limit: number) {
    if (!Number.isSafeInteger(limit) || limit < 1 || limit > 50) {
      throw new BadRequestException("La taille de page doit être comprise entre 1 et 50.");
    }
    const cursor = decodeCursor(cursorInput);
    if (cursorInput && !cursor) throw new BadRequestException("Le curseur du portefeuille est invalide.");
    const page = await this.repository.history(userId, cursor, limit);
    return {
      items: page.items,
      nextCursor: page.nextCursor ? encodeCursor(page.nextCursor) : null,
    };
  }

  async purchaseGift(input: {
    userId: string;
    accountVerified: boolean;
    idempotencyKey: string;
    giftId: string;
  }) {
    this.requireVerified(input.accountVerified);
    this.validateIdempotencyKey(input.idempotencyKey);
    const gift = walletGift(input.giftId);
    if (!gift) throw new BadRequestException("Ce cadeau n’existe pas dans le catalogue.");
    const transaction = await this.repository.purchaseGift({
      ...input,
      activityDay: beninActivityDay(this.clock.now()),
      giftName: gift.name,
      priceFcfa: gift.priceFcfa,
    });
    const snapshot = await this.repository.snapshot(input.userId, beninActivityDay(this.clock.now()));
    return { transaction, credits: snapshot.credits, inventory: snapshot.inventory };
  }

  async sendGiftFromInventory(
    input: {
      userId: string;
      accountVerified: boolean;
      idempotencyKey: string;
      giftId: string;
      battleId: string;
      side: "A" | "B";
      eventSeq: number;
    },
    applyBattleEffect: (
      tx: DatabaseTransaction,
      gift: WalletGift,
      send: WalletGiftSend,
    ) => Promise<void>,
  ): Promise<WalletGiftSend> {
    this.requireVerified(input.accountVerified);
    this.validateIdempotencyKey(input.idempotencyKey);
    const gift = walletGift(input.giftId);
    if (!gift) throw new BadRequestException("Ce cadeau n’existe pas dans le catalogue.");
    if (!Number.isSafeInteger(input.eventSeq) || input.eventSeq < 1) {
      throw new BadRequestException("La séquence du cadeau est invalide.");
    }

    return this.repository.sendGiftFromInventory(
      {
        ...input,
        activityDay: beninActivityDay(this.clock.now()),
        giftName: gift.name,
        energyGain: gift.energyGain,
      },
      (tx, send) => applyBattleEffect(tx, gift, send),
    );
  }

  async rechargeWithGooglePlay(input: {
    userId: string;
    accountVerified: boolean;
    idempotencyKey: string;
    packId: string;
    purchaseToken: string;
  }) {
    this.requireVerified(input.accountVerified);
    this.validateIdempotencyKey(input.idempotencyKey);
    if (!input.purchaseToken.trim() || input.purchaseToken.length > 4096) {
      throw new BadRequestException("Le jeton d’achat Google Play est invalide.");
    }
    const pack = rechargePack(input.packId);
    if (!pack) throw new BadRequestException("Ce pack de crédits n’existe pas.");
    const productId = this.config.googlePlayCreditsProductId?.trim();
    if (!productId) {
      throw new ServiceUnavailableException("Le produit de recharge Google Play n’est pas configuré.");
    }

    const purchase = await this.publisher.getPurchase(productId, input.purchaseToken);
    if (purchase.purchaseState !== 0) {
      throw new ConflictException("Cet achat Google Play n’est pas confirmé.");
    }
    const purchasedAtMillis = Number(purchase.purchaseTimeMillis);
    if (!Number.isSafeInteger(purchasedAtMillis) || purchasedAtMillis <= 0) {
      throw new ServiceUnavailableException("La date de l’achat Google Play est invalide.");
    }
    const purchasedAt = new Date(purchasedAtMillis);
    if (Number.isNaN(purchasedAt.getTime())) {
      throw new ServiceUnavailableException("La date de l’achat Google Play est invalide.");
    }
    const credited = await this.repository.creditVerifiedGooglePlayPurchase({
      userId: input.userId,
      activityDay: beninActivityDay(this.clock.now()),
      idempotencyKey: input.idempotencyKey,
      productId,
      purchaseToken: input.purchaseToken,
      orderId: purchase.orderId ?? "",
      purchasedAt,
      consumptionState: purchase.consumptionState,
      priceFcfa: pack.priceFcfa,
      credits: pack.credits,
    });
    if (purchase.consumptionState === 0) {
      await this.publisher.consumePurchase(productId, input.purchaseToken);
    }
    return { transaction: credited.entry, replay: credited.replay };
  }

  private requireVerified(accountVerified: boolean): void {
    if (!accountVerified) throw new ForbiddenException("Un compte vérifié est nécessaire.");
  }

  private validateIdempotencyKey(key: string): void {
    if (key.trim().length < 8 || key.length > 128) {
      throw new BadRequestException("La clé d’idempotence doit contenir de 8 à 128 caractères.");
    }
  }
}

function encodeCursor(cursor: WalletHistoryCursor): string {
  return Buffer.from(JSON.stringify({ at: cursor.createdAt.toISOString(), id: cursor.id })).toString("base64url");
}

function decodeCursor(value: string | undefined): WalletHistoryCursor | null {
  if (!value) return null;
  try {
    const parsed: unknown = JSON.parse(Buffer.from(value, "base64url").toString("utf8"));
    if (
      typeof parsed !== "object" ||
      parsed === null ||
      !("at" in parsed) ||
      typeof parsed.at !== "string" ||
      !("id" in parsed) ||
      typeof parsed.id !== "string" ||
      !/^[\da-f-]{36}$/iu.test(parsed.id)
    ) {
      return null;
    }
    const createdAt = new Date(parsed.at);
    return Number.isNaN(createdAt.getTime()) ? null : { createdAt, id: parsed.id };
  } catch {
    return null;
  }
}
