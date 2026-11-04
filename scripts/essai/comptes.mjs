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

const comptes = [
  ["orion.essai@arene.test", "Créateur vérifié Orion (camp violet)"],
  ["nova.essai@arene.test", "Créateur vérifiée Nova (camp lagon)"],
  ["votant.essai@arene.test", "Spectateur Votant_Essai"],
  ["claude.regie@arene.test", "Régie d'essai Essai_Claude (utilisée par les scripts)"],
];
const lignes = ["Comptes d'essai Arène — serveur du PC (ne pas diffuser)", ""];
for (const [email, role] of comptes) {
  const motDePasse = "Arene-" + randomBytes(4).toString("hex");
  const r = await pool.query("update users set password_hash = $1 where email = $2", [
    await argon2.hash(motDePasse, { type: argon2.argon2id }),
    email,
  ]);
  if (r.rowCount !== 1) throw new Error(`Compte introuvable : ${email}`);
  // L'appareil des scripts d'essai est déjà connu : pas de code e-mail pour eux.
  await pool.query(
    `insert into devices (user_id, device_key, platform, device_name)
     select id, $2, 'web', 'Script d''essai' from users where email = $1
     on conflict (user_id, device_key) do update set revoked_at = null`,
    [email, `essai-script-${email.split("@")[0]}`],
  );
  lignes.push(role, `  e-mail       : ${email}`, `  mot de passe : ${motDePasse}`);
  if (email.startsWith("votant")) {
    await pool.query("update users set phone = '+2290190000001' where email = $1", [email]);
    lignes.push("  téléphone    : +2290190000001 (pour se connecter par numéro)");
  }
  lignes.push("");
}
lignes.push("Régie : http://localhost:3001 sur le PC, avec ton compte Carrache_Regie.");
mkdirSync(`${racine}.local`, { recursive: true });
writeFileSync(`${racine}.local/comptes-essai.txt`, lignes.join("\n") + "\n", { mode: 0o600 });
console.log("Comptes d'essai prêts : .local/comptes-essai.txt");
await pool.end();
