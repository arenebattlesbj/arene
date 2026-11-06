import { createCipheriv, createDecipheriv, createHash, randomBytes } from "node:crypto";
import { ServiceUnavailableException } from "@nestjs/common";

export const NOTIFICATION_CATEGORIES = [
  "duel_verdict",
  "decisive_vote",
  "badge",
  "challenge",
  "follow",
  "comment",
  "live",
  "moderation",
] as const;

export type NotificationCategory = (typeof NOTIFICATION_CATEGORIES)[number];
export const NOTIFICATION_FILTERS = ["all", "duels", "communities", "system"] as const;
export type NotificationFilter = (typeof NOTIFICATION_FILTERS)[number];
export type NotificationRouteType =
  | "duel"
  | "profile"
  | "post"
  | "challenge"
  | "creator_challenge"
  | "challenge_results"
  | "battle"
  | "moderation"
  | "story"
  | "ceremony"
  | "verdict_today";

export interface NotificationInput {
  recipientId: string;
  sourceUserId?: string;
  eventKey: string;
  category: NotificationCategory;
  title: string;
  body: string;
  routeType: NotificationRouteType;
  routeId: string;
}

export interface NotificationCursor {
  createdAt: Date;
  id: string;
}

export function isNotificationCategory(value: string): value is NotificationCategory {
  return NOTIFICATION_CATEGORIES.includes(value as NotificationCategory);
}

export function isNotificationRouteType(value: string): value is NotificationRouteType {
  return [
    "duel",
    "profile",
    "post",
    "challenge",
    "creator_challenge",
    "challenge_results",
    "battle",
    "moderation",
    "story",
    "ceremony",
    "verdict_today",
  ].includes(value);
}

export function categoriesForFilter(filter: NotificationFilter): NotificationCategory[] | null {
  switch (filter) {
    case "all":
      return null;
    case "duels":
      return ["duel_verdict", "decisive_vote"];
    case "communities":
      return ["challenge", "follow", "comment"];
    case "system":
      return ["badge", "live", "moderation"];
  }
}

export function hashPushToken(token: string): string {
  return createHash("sha256").update(token).digest("hex");
}

export function encryptPushToken(token: string, encodedKey: string): string {
  const key = decodeEncryptionKey(encodedKey);
  const nonce = randomBytes(12);
  const cipher = createCipheriv("aes-256-gcm", key, nonce);
  const encrypted = Buffer.concat([cipher.update(token, "utf8"), cipher.final()]);
  return [nonce, cipher.getAuthTag(), encrypted].map((part) => part.toString("base64url")).join(".");
}

export function decryptPushToken(ciphertext: string, encodedKey: string): string {
  const key = decodeEncryptionKey(encodedKey);
  const [nonceEncoded, tagEncoded, encryptedEncoded, extra] = ciphertext.split(".");
  if (!nonceEncoded || !tagEncoded || !encryptedEncoded || extra !== undefined) {
    throw new ServiceUnavailableException("Un jeton push chiffré est invalide.");
  }
  try {
    const decipher = createDecipheriv("aes-256-gcm", key, Buffer.from(nonceEncoded, "base64url"));
    decipher.setAuthTag(Buffer.from(tagEncoded, "base64url"));
    return Buffer.concat([
      decipher.update(Buffer.from(encryptedEncoded, "base64url")),
      decipher.final(),
    ]).toString("utf8");
  } catch {
    throw new ServiceUnavailableException("Le jeton push ne peut pas être déchiffré.");
  }
}

function decodeEncryptionKey(encodedKey: string): Buffer {
  const key = Buffer.from(encodedKey, "base64");
  if (key.length !== 32 || key.toString("base64").replace(/=+$/u, "") !== encodedKey.replace(/=+$/u, "")) {
    throw new ServiceUnavailableException("La clé de chiffrement des jetons push doit contenir 32 octets en Base64.");
  }
  return key;
}
