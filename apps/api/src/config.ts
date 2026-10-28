/** Réglages du serveur, lus dans l'environnement (fichier .env à la racine, jamais commité). */
export interface AppConfig {
  port: number;
  databaseUrl: string;
  /** Schéma PostgreSQL à utiliser (les tests en créent un par passage). */
  databaseSchema: string;
  /** Jeton partagé de la régie. Vide : toutes les commandes de régie sont refusées. */
  regieToken: string;
  /**
   * TEMPORAIRE, développement seulement : accepte l'identité envoyée par le téléphone à la connexion.
   * À remplacer par la connexion par code SMS (sprint 2) ; désactivé par défaut.
   */
  devIdentity: boolean;
  /** Intervalle du minuteur (fermeture des votes, ticks d'énergie), en ms. 0 : désactivé (tests). */
  tickMs: number;
}

export const CONFIG = Symbol("CONFIG");

export function loadConfig(env: NodeJS.ProcessEnv = process.env): AppConfig {
  return {
    port: Number(env.API_PORT ?? 3000),
    databaseUrl: env.DATABASE_URL ?? "postgres://arene:arene@localhost:5435/arene",
    databaseSchema: env.DATABASE_SCHEMA ?? "public",
    regieToken: env.REGIE_TOKEN ?? "",
    devIdentity: env.ARENE_DEV_IDENTITY === "1",
    tickMs: Number(env.TICK_MS ?? 250),
  };
}
