// Comptes d'essai : donne un mot de passe connu aux comptes *@arene.test et écrit
// .local/comptes-essai.txt (ignoré par Git). Base locale uniquement.
// Usage : node scripts/essai/comptes.mjs
import { createRequire } from "node:module";
import { randomBytes } from "node:crypto";
import { writeFileSync, mkdirSync } from "node:fs";

const racine = new URL("../../", import.meta.url).pathname;
const require = createRequire(`${racine}apps/api/package.json`);
const argon2 = require("argon2");
const pg = require("pg");
const url = process.env.DATABASE_URL ?? "postgres://arene:arene@localhost:5435/arene";
if (!/@(localhost|127\.0\.0\.1):5435\//.test(url)) throw new Error("Réservé à la base locale de développement.");
const pool = new pg.Pool({ connectionString: url });

// Les comptes sont retrouvés par leur pseudo : on peut changer leur e-mail
// (par exemple pour recevoir le code de connexion des créateurs).
const comptes = [
  ["Orion", "Créateur vérifié Orion (camp violet)"],
  ["Nova", "Créatrice vérifiée Nova (camp lagon)"],
  ["Votant_Essai", "Spectateur Votant_Essai"],
  ["Essai_Claude", "Régie d'essai Essai_Claude (utilisée par les scripts)"],
];
const lignes = ["Comptes d'essai Arène — serveur du PC (ne pas diffuser)", ""];
for (const [pseudo, role] of comptes) {
  const compte = (await pool.query("select id, email from users where pseudo = $1", [pseudo])).rows[0];
  if (!compte) throw new Error(`Compte introuvable : ${pseudo}`);
  const motDePasse = "Arene-" + randomBytes(4).toString("hex");
  await pool.query("update users set password_hash = $1 where id = $2", [
    await argon2.hash(motDePasse, { type: argon2.argon2id }),
    compte.id,
  ]);
  // L'appareil des scripts d'essai est déjà connu : pas de code e-mail pour eux.
  await pool.query(
    `insert into devices (user_id, device_key, platform, device_name)
     values ($1, $2, 'web', 'Script d''essai')
     on conflict (user_id, device_key) do update set revoked_at = null`,
    [compte.id, `essai-script-${pseudo.toLowerCase()}`],
  );
  lignes.push(role, `  pseudo       : ${pseudo}`, `  e-mail       : ${compte.email}`, `  mot de passe : ${motDePasse}`);
  if (pseudo === "Votant_Essai") {
    await pool.query("update users set phone = '+2290190000001' where id = $1", [compte.id]);
    lignes.push("  téléphone    : +2290190000001 (pour se connecter par numéro)");
  }
  lignes.push("");
}
lignes.push("Régie : http://localhost:3001 sur le PC, avec ton compte Carrache_Regie.");
mkdirSync(`${racine}.local`, { recursive: true });
writeFileSync(`${racine}.local/comptes-essai.txt`, lignes.join("\n") + "\n", { mode: 0o600 });
console.log("Comptes d'essai prêts : .local/comptes-essai.txt");
await pool.end();
