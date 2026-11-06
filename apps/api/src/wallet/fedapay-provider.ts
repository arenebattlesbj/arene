import { ServiceUnavailableException } from "@nestjs/common";
import type { AppConfig } from "../config.ts";

export const FEDAPAY_PROVIDER = Symbol("FEDAPAY_PROVIDER");

export interface FedapayCustomer {
  email: string;
  firstName: string;
  lastName: string;
}

export interface FedapayTransaction {
  id: string;
  amountFcfa: number;
  status: string;
  customMetadata: Record<string, unknown>;
}

export interface FedapayProvider {
  createTransaction(input: {
    intentId: string;
    amountFcfa: number;
    description: string;
    callbackUrl: string;
    customer?: FedapayCustomer;
  }): Promise<{ transactionId: string; paymentUrl: string }>;
  getTransaction(transactionId: string): Promise<FedapayTransaction>;
}

export class FedapayApi implements FedapayProvider {
  private readonly config: AppConfig;
  private readonly fetcher: typeof fetch;

  constructor(config: AppConfig, fetcher: typeof fetch = fetch) {
    this.config = config;
    this.fetcher = fetcher;
  }

  async createTransaction(input: {
    intentId: string;
    amountFcfa: number;
    description: string;
    callbackUrl: string;
    customer?: FedapayCustomer;
  }): Promise<{ transactionId: string; paymentUrl: string }> {
    const config = this.requiredConfig();
    const created = await this.request("/transactions", {
      method: "POST",
      body: JSON.stringify({
        description: input.description,
        amount: input.amountFcfa,
        currency: { iso: "XOF" },
        callback_url: input.callbackUrl,
        mode: config.environment === "sandbox" ? "momo_test" : undefined,
        custom_metadata: { arene_intent_id: input.intentId },
        ...(input.customer
          ? {
              customer: {
                email: input.customer.email,
                firstname: input.customer.firstName,
                lastname: input.customer.lastName,
              },
            }
          : {}),
      }),
    });
    const transaction = unwrapRecord(created, ["transaction", "v1/transaction"]);
    const transactionId = primitiveId(transaction.id);
    if (!transactionId) throw new ServiceUnavailableException("FedaPay a renvoyé une transaction invalide.");

    const tokenBody = await this.request(`/transactions/${encodeURIComponent(transactionId)}/token`, {
      method: "POST",
      body: "{}",
    });
    const token = unwrapRecord(tokenBody, ["token", "v1/token"]);
    const paymentUrl = typeof token.url === "string" ? token.url : "";
    if (!isSafeHttpsUrl(paymentUrl)) {
      throw new ServiceUnavailableException("FedaPay n’a pas renvoyé de lien de paiement valide.");
    }
    return { transactionId, paymentUrl };
  }

  async getTransaction(transactionId: string): Promise<FedapayTransaction> {
    const body = await this.request(`/transactions/${encodeURIComponent(transactionId)}`, {
      method: "GET",
    });
    const transaction = unwrapRecord(body, ["transaction", "v1/transaction", "data"]);
    const id = primitiveId(transaction.id);
    const amountFcfa = transaction.amount;
    const status = transaction.status;
    const metadata = transaction.custom_metadata ?? transaction.metadata;
    if (
      !id ||
      !Number.isSafeInteger(amountFcfa) ||
      typeof status !== "string" ||
      typeof metadata !== "object" ||
      metadata === null ||
      Array.isArray(metadata)
    ) {
      throw new ServiceUnavailableException("FedaPay a renvoyé un état de transaction invalide.");
    }
    return {
      id,
      amountFcfa: amountFcfa as number,
      status,
      customMetadata: metadata as Record<string, unknown>,
    };
  }

  private requiredConfig(): { secretKey: string; environment: "sandbox" | "live" } {
    const secretKey = this.config.fedapaySecretKey?.trim();
    const environment = this.config.fedapayEnvironment;
    if (!secretKey || !environment) {
      throw new ServiceUnavailableException("La recharge Mobile Money n’est pas configurée.");
    }
    return { secretKey, environment };
  }

  private async request(path: string, init: RequestInit): Promise<Record<string, unknown>> {
    const { secretKey, environment } = this.requiredConfig();
    const origin = environment === "live" ? "https://api.fedapay.com" : "https://sandbox-api.fedapay.com";
    let response: Response;
    try {
      response = await this.fetcher(`${origin}/v1${path}`, {
        ...init,
        headers: {
          authorization: `Bearer ${secretKey}`,
          "content-type": "application/json",
          accept: "application/json",
        },
      });
    } catch (error) {
      throw new ServiceUnavailableException("FedaPay est momentanément indisponible.", { cause: error });
    }
    if (!response.ok) {
      throw new ServiceUnavailableException(`FedaPay a refusé la requête (${response.status}).`);
    }
    const body: unknown = await response.json();
    if (typeof body !== "object" || body === null || Array.isArray(body)) {
      throw new ServiceUnavailableException("FedaPay a renvoyé une réponse invalide.");
    }
    return body as Record<string, unknown>;
  }
}

function unwrapRecord(
  body: Record<string, unknown>,
  keys: readonly string[],
): Record<string, unknown> {
  for (const key of keys) {
    const value = body[key];
    if (typeof value === "object" && value !== null && !Array.isArray(value)) {
      return value as Record<string, unknown>;
    }
  }
  return body;
}

function primitiveId(value: unknown): string | null {
  if (typeof value === "string" && /^\d+$/u.test(value)) return value;
  if (typeof value === "number" && Number.isSafeInteger(value) && value > 0) return String(value);
  return null;
}

function isSafeHttpsUrl(value: string): boolean {
  try {
    const url = new URL(value);
    return url.protocol === "https:" && !url.username && !url.password;
  } catch {
    return false;
  }
}
