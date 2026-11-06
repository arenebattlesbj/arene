import {
  BadRequestException,
  ConflictException,
  Inject,
  Injectable,
  ServiceUnavailableException,
  UnauthorizedException,
  type OnModuleDestroy,
  type OnModuleInit,
} from "@nestjs/common";
import { createHmac, timingSafeEqual } from "node:crypto";
import { CLOCK, type Clock } from "../clock.ts";
import { CONFIG, type AppConfig } from "../config.ts";
import { beninActivityDay, rechargePack } from "./wallet.ts";
import { FEDAPAY_PROVIDER, type FedapayProvider } from "./fedapay-provider.ts";
import { WalletRepository } from "./wallet.repository.ts";
import {
  WalletFinanceRepository,
  type CreatorIncomeOperation,
  type WithdrawalStatus,
} from "./wallet-finance.repository.ts";

/** FedaPay's own libraries reject notifications older than 5 minutes. */
const FEDAPAY_SIGNATURE_TOLERANCE_SECONDS = 300;

@Injectable()
export class WalletFinanceService implements OnModuleInit, OnModuleDestroy {
  private readonly walletRepository: WalletRepository;
  private readonly financeRepository: WalletFinanceRepository;
  private readonly provider: FedapayProvider;
  private readonly config: AppConfig;
  private readonly clock: Clock;
  private pollingTimer: NodeJS.Timeout | undefined;
  private polling = false;

  constructor(
    walletRepository: WalletRepository,
    financeRepository: WalletFinanceRepository,
    @Inject(FEDAPAY_PROVIDER) provider: FedapayProvider,
    @Inject(CONFIG) config: AppConfig,
    @Inject(CLOCK) clock: Clock,
  ) {
    this.walletRepository = walletRepository;
    this.financeRepository = financeRepository;
    this.provider = provider;
    this.config = config;
    this.clock = clock;
  }

  onModuleInit(): void {
    if (!this.config.fedapaySecretKey?.trim()) return;
    this.pollingTimer = setInterval(() => {
      void this.verifyPendingFedapayTransactions().catch((error: unknown) => {
        console.error("La vérification de secours FedaPay a échoué.", error);
      });
    }, 60_000);
    this.pollingTimer.unref();
  }

  onModuleDestroy(): void {
    clearInterval(this.pollingTimer);
  }

  async verifyPendingFedapayTransactions(): Promise<void> {
    if (this.polling) return;
    this.polling = true;
    try {
      const intents = await this.walletRepository.pendingFedapayIntents();
      for (const intent of intents) {
        if (!intent.providerTransactionId) continue;
        try {
          const transaction = await this.provider.getTransaction(intent.providerTransactionId);
          if (
            transaction.id !== intent.providerTransactionId ||
            transaction.amountFcfa !== intent.amountFcfa ||
            transaction.customMetadata.arene_intent_id !== intent.id
          ) {
            throw new ConflictException("La transaction FedaPay ne correspond pas à la recharge attendue.");
          }
          if (transaction.status === "approved") {
            await this.walletRepository.creditFedapayIntent({
              transactionId: intent.providerTransactionId,
              verifiedAmountFcfa: transaction.amountFcfa,
              activityDay: beninActivityDay(this.clock.now()),
            });
          } else if (transaction.status === "declined" || transaction.status === "canceled") {
            await this.walletRepository.failFedapayTransaction(intent.providerTransactionId);
          }
        } catch (error) {
          console.error(`La recharge FedaPay ${intent.id} n’a pas pu être vérifiée.`, error);
        }
      }
    } finally {
      this.polling = false;
    }
  }

  async createFedapayRecharge(input: {
    target: string;
    packId: string;
    idempotencyKey: string;
  }) {
    this.validateIdempotencyKey(input.idempotencyKey);
    if (!this.config.fedapaySecretKey?.trim() || !this.config.fedapayWebhookSecret?.trim()) {
      throw new ServiceUnavailableException("La recharge Mobile Money n’est pas configurée.");
    }
    const callbackUrl = this.config.fedapayReturnUrl;
    if (!callbackUrl) {
      throw new ServiceUnavailableException("L’adresse de retour FedaPay n’est pas configurée.");
    }
    const target = input.target.trim();
    if (target.length < 3 || target.length > 128) {
      throw new BadRequestException("Saisis un pseudo ou un numéro de compte Arène valide.");
    }
    const account = await this.walletRepository.findRechargeTarget(target);
    if (!account) throw new BadRequestException("Ce pseudo ou numéro de compte Arène est introuvable.");
    const pack = rechargePack(input.packId);
    if (!pack) throw new BadRequestException("Ce pack de crédits n’existe pas.");
    const result = await this.walletRepository.createFedapayIntent({
      userId: account.userId,
      activityDay: beninActivityDay(this.clock.now()),
      idempotencyKey: input.idempotencyKey,
      packId: pack.id,
      amountFcfa: pack.priceFcfa,
      credits: pack.credits,
    });
    if (result.replay) {
      if (!result.intent.paymentUrl || !result.intent.providerTransactionId) {
        throw new ConflictException("Cette recharge est déjà en cours de traitement.");
      }
      return {
        transactionId: result.intent.providerTransactionId,
        paymentUrl: result.intent.paymentUrl,
        replay: true,
      };
    }

    try {
      const created = await this.provider.createTransaction({
        intentId: result.intent.id,
        amountFcfa: pack.priceFcfa,
        description: `Recharge Arène · ${pack.credits} crédits`,
        callbackUrl,
        customer: { email: account.email, firstName: account.pseudo, lastName: account.pseudo },
      });
      await this.walletRepository.attachFedapayTransaction(
        result.intent.id,
        created.transactionId,
        created.paymentUrl,
      );
      return { ...created, replay: false };
    } catch (error) {
      await this.walletRepository.failFedapayIntent(result.intent.id);
      throw error;
    }
  }

  /**
   * FedaPay signs each notification in the X-FEDAPAY-SIGNATURE header:
   * "t=<unix seconds>,s=<hex HMAC-SHA256 of "<t>.<raw body>" keyed with the endpoint secret>".
   * The raw body must be used as received, before any JSON parsing.
   */
  async handleFedapayWebhook(input: {
    signature: string | undefined;
    rawBody: string | Buffer | undefined;
  }): Promise<{ accepted: true; replay: boolean }> {
    const rawBody = this.requireValidFedapaySignature(input.signature, input.rawBody);
    let parsed: unknown;
    try {
      parsed = JSON.parse(rawBody);
    } catch {
      throw new BadRequestException("L’événement FedaPay est invalide.");
    }
    const event = asRecord(parsed);
    const eventName = stringValue(event?.name) ?? stringValue(event?.type);
    const transactionId = eventTransactionId(event);
    if (!eventName || !transactionId || !eventName.startsWith("transaction.")) {
      throw new BadRequestException("L’événement FedaPay est invalide.");
    }
    if (["transaction.declined", "transaction.canceled"].includes(eventName)) {
      await this.walletRepository.failFedapayTransaction(transactionId);
      return { accepted: true, replay: false };
    }
    if (eventName !== "transaction.approved") {
      return { accepted: true, replay: false };
    }
    const intent = await this.walletRepository.fedapayIntentByTransactionId(transactionId);
    if (!intent) throw new ConflictException("La recharge associée à cet événement est introuvable.");
    const verified = await this.provider.getTransaction(transactionId);
    if (
      verified.id !== transactionId ||
      verified.status !== "approved" ||
      verified.amountFcfa !== intent.amountFcfa ||
      verified.customMetadata.arene_intent_id !== intent.id
    ) {
      throw new ConflictException("La transaction FedaPay ne correspond pas à la recharge attendue.");
    }
    const credited = await this.walletRepository.creditFedapayIntent({
      transactionId,
      verifiedAmountFcfa: verified.amountFcfa,
      activityDay: beninActivityDay(this.clock.now()),
    });
    return { accepted: true, replay: credited.replay };
  }

  async creatorEarnings(creatorId: string) {
    return this.financeRepository.creatorEarnings(creatorId);
  }

  async requestWithdrawal(input: {
    creatorId: string;
    amountFcfa: number;
    mobileNumber: string;
    idempotencyKey: string;
  }) {
    this.validateIdempotencyKey(input.idempotencyKey);
    if (!Number.isSafeInteger(input.amountFcfa) || input.amountFcfa < 1000) {
      throw new BadRequestException("Le retrait minimum est de 1 000 FCFA.");
    }
    const mobileNumber = input.mobileNumber.replace(/\s+/gu, "");
    if (!/^(?:\+229)?\d{8,10}$/u.test(mobileNumber)) {
      throw new BadRequestException("Le numéro Mobile Money est invalide.");
    }
    return this.financeRepository.requestWithdrawal({
      ...input,
      mobileNumber,
    });
  }

  recordCreatorIncome(input: {
    creatorId: string;
    operation: CreatorIncomeOperation;
    amountFcfa: number;
    referenceId: string;
  }) {
    if (!Number.isSafeInteger(input.amountFcfa) || input.amountFcfa < 1) {
      throw new BadRequestException("Le montant doit être un nombre entier positif en FCFA.");
    }
    return this.financeRepository.recordIncome(input);
  }

  withdrawalQueue() {
    return this.financeRepository.withdrawalQueue();
  }

  transitionWithdrawal(withdrawalId: string, status: Extract<WithdrawalStatus, "validated" | "paid" | "rejected">) {
    return this.financeRepository.transitionWithdrawal(withdrawalId, status);
  }

  private requireValidFedapaySignature(
    header: string | undefined,
    rawBody: string | Buffer | undefined,
  ): string {
    const secret = this.config.fedapayWebhookSecret?.trim();
    if (!secret) throw new ServiceUnavailableException("La vérification FedaPay n’est pas configurée.");
    if (rawBody === undefined || header === undefined) {
      throw new UnauthorizedException("Signature FedaPay invalide.");
    }
    const body = typeof rawBody === "string" ? rawBody : rawBody.toString("utf8");
    let timestamp = -1;
    const signatures: string[] = [];
    for (const item of header.split(",")) {
      const [key, value] = item.split("=", 2).map((part) => part.trim());
      if (key === "t" && value && /^\d+$/u.test(value)) timestamp = Number(value);
      if (key === "s" && value) signatures.push(value);
    }
    if (timestamp < 0 || signatures.length === 0) {
      throw new UnauthorizedException("Signature FedaPay invalide.");
    }
    const ageSeconds = Math.floor(this.clock.now().getTime() / 1000) - timestamp;
    if (Math.abs(ageSeconds) > FEDAPAY_SIGNATURE_TOLERANCE_SECONDS) {
      throw new UnauthorizedException("Signature FedaPay expirée.");
    }
    const expected = Buffer.from(
      createHmac("sha256", secret).update(`${timestamp}.${body}`, "utf8").digest("hex"),
    );
    const valid = signatures.some((signature) => {
      const received = Buffer.from(signature);
      return received.length === expected.length && timingSafeEqual(received, expected);
    });
    if (!valid) throw new UnauthorizedException("Signature FedaPay invalide.");
    return body;
  }

  private validateIdempotencyKey(key: string): void {
    if (key.trim().length < 8 || key.length > 128) {
      throw new BadRequestException("La clé d’idempotence doit contenir de 8 à 128 caractères.");
    }
  }
}

function eventTransactionId(event: Record<string, unknown> | null): string | null {
  if (!event) return null;
  const entity = asRecord(event.entity);
  const data = asRecord(event.data);
  return (
    stringOrNumberId(entity?.id) ??
    stringOrNumberId(data?.id) ??
    stringOrNumberId(event.transaction_id)
  );
}

function stringOrNumberId(value: unknown): string | null {
  if (typeof value === "string" && /^\d+$/u.test(value)) return value;
  if (typeof value === "number" && Number.isSafeInteger(value) && value > 0) return String(value);
  return null;
}

function stringValue(value: unknown): string | null {
  return typeof value === "string" ? value : null;
}

function asRecord(value: unknown): Record<string, unknown> | null {
  return typeof value === "object" && value !== null && !Array.isArray(value)
    ? value as Record<string, unknown>
    : null;
}
