import { ServiceUnavailableException } from "@nestjs/common";
import { SignJWT, importPKCS8 } from "jose";
import type { AppConfig } from "../config.ts";

const TOKEN_URL = "https://oauth2.googleapis.com/token";
const PUBLISHER_URL = "https://androidpublisher.googleapis.com/androidpublisher/v3";
const PUBLISHER_SCOPE = "https://www.googleapis.com/auth/androidpublisher";

export interface GooglePlayPurchase {
  productId: string;
  purchaseState: number;
  consumptionState: number;
  purchaseTimeMillis: string;
  orderId?: string;
}

export interface GooglePlayPublisher {
  getPurchase(productId: string, purchaseToken: string): Promise<GooglePlayPurchase>;
  consumePurchase(productId: string, purchaseToken: string): Promise<void>;
}

export const GOOGLE_PLAY_PUBLISHER = Symbol("GOOGLE_PLAY_PUBLISHER");

export class GooglePlayPublisherApi implements GooglePlayPublisher {
  private readonly config: AppConfig;
  private cachedToken: { value: string; expiresAt: number } | null = null;

  constructor(config: AppConfig) {
    this.config = config;
  }

  async getPurchase(productId: string, purchaseToken: string): Promise<GooglePlayPurchase> {
    const url = `${PUBLISHER_URL}/applications/${encodeURIComponent(this.packageName())}` +
      `/purchases/products/${encodeURIComponent(productId)}/tokens/${encodeURIComponent(purchaseToken)}`;
    const response = await fetch(url, { headers: { authorization: `Bearer ${await this.accessToken()}` } });
    if (!response.ok) throw new ServiceUnavailableException("Google Play n’a pas pu vérifier cet achat.");
    const purchase: unknown = await response.json();
    if (
      typeof purchase !== "object" ||
      purchase === null ||
      !("productId" in purchase) ||
      purchase.productId !== productId ||
      !("purchaseState" in purchase) ||
      typeof purchase.purchaseState !== "number" ||
      !("consumptionState" in purchase) ||
      typeof purchase.consumptionState !== "number" ||
      !("purchaseTimeMillis" in purchase) ||
      typeof purchase.purchaseTimeMillis !== "string"
    ) {
      throw new ServiceUnavailableException("La réponse de vérification Google Play est invalide.");
    }
    return {
      productId,
      purchaseState: purchase.purchaseState,
      consumptionState: purchase.consumptionState,
      purchaseTimeMillis: purchase.purchaseTimeMillis,
      orderId: "orderId" in purchase && typeof purchase.orderId === "string" ? purchase.orderId : undefined,
    };
  }

  async consumePurchase(productId: string, purchaseToken: string): Promise<void> {
    const url = `${PUBLISHER_URL}/applications/${encodeURIComponent(this.packageName())}` +
      `/purchases/products/${encodeURIComponent(productId)}/tokens/${encodeURIComponent(purchaseToken)}:consume`;
    const response = await fetch(url, {
      method: "POST",
      headers: { authorization: `Bearer ${await this.accessToken()}` },
    });
    if (response.ok) return;
    if (response.status === 404) {
      const current = await this.getPurchase(productId, purchaseToken);
      if (current.consumptionState === 1) return;
    }
    throw new ServiceUnavailableException("Google Play n’a pas pu finaliser l’achat.");
  }

  private packageName(): string {
    const packageName = this.config.googlePlayPackageName?.trim();
    if (!packageName) throw new ServiceUnavailableException("Le nom du package Google Play n’est pas configuré.");
    return packageName;
  }

  private async accessToken(): Promise<string> {
    if (this.cachedToken && this.cachedToken.expiresAt > Date.now() + 60_000) {
      return this.cachedToken.value;
    }
    const email = this.config.googlePlayServiceAccountEmail?.trim();
    const privateKey = this.config.googlePlayServiceAccountPrivateKey?.replaceAll("\\n", "\n");
    if (!email || !privateKey) {
      throw new ServiceUnavailableException("La vérification Google Play n’est pas configurée.");
    }
    const signingKey = await importPKCS8(privateKey, "RS256");
    const assertion = await new SignJWT({ scope: PUBLISHER_SCOPE })
      .setProtectedHeader({ alg: "RS256" })
      .setIssuer(email)
      .setAudience(TOKEN_URL)
      .setIssuedAt()
      .setExpirationTime("1h")
      .sign(signingKey);
    const response = await fetch(TOKEN_URL, {
      method: "POST",
      headers: { "content-type": "application/x-www-form-urlencoded" },
      body: new URLSearchParams({
        grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer",
        assertion,
      }),
    });
    if (!response.ok) throw new ServiceUnavailableException("L’authentification Google Play est indisponible.");
    const token = await response.json() as { access_token?: unknown; expires_in?: unknown };
    if (typeof token.access_token !== "string" || typeof token.expires_in !== "number") {
      throw new ServiceUnavailableException("Google Play a renvoyé un jeton de service invalide.");
    }
    this.cachedToken = {
      value: token.access_token,
      expiresAt: Date.now() + token.expires_in * 1000,
    };
    return token.access_token;
  }
}
