/** Réglages du serveur, lus dans l'environnement (fichier .env à la racine, jamais commité). */
export interface AppConfig {
  port: number;
  databaseUrl: string;
  publicBaseUrl?: string;
  /** Schéma PostgreSQL à utiliser (les tests en créent un par passage). */
  databaseSchema: string;
  redisUrl: string;
  /** Jeton partagé de secours, autorisé uniquement en développement. */
  regieToken: string;
  /**
   * Identité déclarée autorisée uniquement dans les tests, jamais en production.
   */
  devIdentity: boolean;
  /** Intervalle du minuteur (fermeture des votes, ticks d'énergie), en ms. 0 : désactivé (tests). */
  tickMs: number;
  nodeEnv: string;
  jwtSecret: string;
  googleClientIds: string[];
  facebookAppId: string;
  facebookAppSecret: string;
  agoraAppId?: string;
  agoraAppCertificate?: string;
  agoraAudienceAuthEnabled?: boolean;
  mediaStorageEndpoint?: string;
  mediaStorageRegion?: string;
  mediaStorageBucket?: string;
  mediaStorageAccessKeyId?: string;
  mediaStorageSecretAccessKey?: string;
  mediaUploadUrlTtlSeconds?: number;
  googlePlayPackageName?: string;
  googlePlayServiceAccountEmail?: string;
  googlePlayServiceAccountPrivateKey?: string;
  googlePlayCreditsProductId?: string;
  fedapaySecretKey?: string;
  fedapayWebhookSecret?: string;
  fedapayEnvironment?: "sandbox" | "live";
  fedapayReturnUrl?: string;
  firebaseProjectId?: string;
  notificationTokenEncryptionKey?: string;
  firebasePushEnabled?: boolean;
  brevoApiKey?: string;
  brevoSenderEmail?: string;
  brevoSenderName?: string;
}

export const CONFIG = Symbol("CONFIG");

export function loadConfig(env: NodeJS.ProcessEnv = process.env): AppConfig {
  const nodeEnv = env.NODE_ENV ?? "";
  return {
    port: Number(env.API_PORT ?? 3000),
    databaseUrl: env.DATABASE_URL ?? "postgres://arene:arene@localhost:5435/arene",
    publicBaseUrl: parsePublicBaseUrl(env.PUBLIC_BASE_URL),
    databaseSchema: env.DATABASE_SCHEMA ?? "public",
    redisUrl: env.REDIS_URL ?? "redis://localhost:6379",
    regieToken: env.REGIE_TOKEN ?? "",
    devIdentity: nodeEnv === "test" && env.ARENE_DEV_IDENTITY === "1",
    tickMs: Number(env.TICK_MS ?? 250),
    nodeEnv,
    jwtSecret: env.JWT_SECRET ?? "",
    googleClientIds: (env.GOOGLE_CLIENT_IDS ?? "").split(",").map((id) => id.trim()).filter(Boolean),
    facebookAppId: env.FACEBOOK_APP_ID ?? "",
    facebookAppSecret: env.FACEBOOK_APP_SECRET ?? "",
    agoraAppId: env.AGORA_APP_ID,
    agoraAppCertificate: env.AGORA_APP_CERTIFICATE,
    agoraAudienceAuthEnabled: env.AGORA_AUDIENCE_AUTH_ENABLED === "1",
    mediaStorageEndpoint: env.MEDIA_STORAGE_ENDPOINT,
    mediaStorageRegion: env.MEDIA_STORAGE_REGION ?? "auto",
    mediaStorageBucket: env.MEDIA_STORAGE_BUCKET,
    mediaStorageAccessKeyId: env.MEDIA_STORAGE_ACCESS_KEY_ID,
    mediaStorageSecretAccessKey: env.MEDIA_STORAGE_SECRET_ACCESS_KEY,
    mediaUploadUrlTtlSeconds: Number(env.MEDIA_UPLOAD_URL_TTL_SECONDS ?? 900),
    googlePlayPackageName: env.GOOGLE_PLAY_PACKAGE_NAME ?? "com.arene.arene_mobile",
    googlePlayServiceAccountEmail: env.GOOGLE_PLAY_SERVICE_ACCOUNT_EMAIL,
    googlePlayServiceAccountPrivateKey: env.GOOGLE_PLAY_SERVICE_ACCOUNT_PRIVATE_KEY,
    googlePlayCreditsProductId: env.GOOGLE_PLAY_CREDITS_PRODUCT_ID,
    fedapaySecretKey: env.FEDAPAY_SECRET_KEY,
    fedapayWebhookSecret: env.FEDAPAY_WEBHOOK_SECRET,
    fedapayEnvironment: parseFedaPayEnvironment(env.FEDAPAY_ENV),
    fedapayReturnUrl: parseReturnUrl(env.FEDAPAY_RETURN_URL),
    firebaseProjectId: env.FIREBASE_PROJECT_ID,
    notificationTokenEncryptionKey: env.PUSH_TOKEN_ENCRYPTION_KEY,
    firebasePushEnabled: env.FIREBASE_PUSH_ENABLED === "1",
    brevoApiKey: env.BREVO_API_KEY,
    brevoSenderEmail: env.BREVO_SENDER_EMAIL,
    brevoSenderName: env.BREVO_SENDER_NAME,
  };
}

function parsePublicBaseUrl(value: string | undefined): string | undefined {
  if (!value) return undefined;
  const url = new URL(value);
  if (!["http:", "https:"].includes(url.protocol) || url.username || url.password) {
    throw new Error("PUBLIC_BASE_URL doit être une URL HTTP(S) publique valide.");
  }
  return url.origin;
}

function parseFedaPayEnvironment(value: string | undefined): "sandbox" | "live" {
  if (!value || value === "sandbox") return "sandbox";
  if (value === "live") return "live";
  throw new Error("FEDAPAY_ENV doit valoir sandbox ou live.");
}

function parseReturnUrl(value: string | undefined): string | undefined {
  if (!value) return undefined;
  const url = new URL(value);
  if (!["http:", "https:"].includes(url.protocol) || url.username || url.password) {
    throw new Error("FEDAPAY_RETURN_URL doit être une URL HTTP(S) valide.");
  }
  return url.toString();
}
