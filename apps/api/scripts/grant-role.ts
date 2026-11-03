import { Pool } from "pg";
import { loadConfig } from "../src/config.ts";

const args = process.argv.slice(2).filter((arg, index) => arg !== "--" || index !== 0);
const [emailInput, role] = args;
if (!emailInput || !role) {
  console.error("Usage : pnpm --filter @arene/api role:grant -- <email> <regie|admin>");
  process.exit(1);
}
if (role !== "regie" && role !== "admin") {
  console.error("Rôle refusé. Seuls regie et admin sont autorisés.");
  process.exit(1);
}
const databaseUrl = loadConfig().databaseUrl;
const email = emailInput.trim().toLowerCase();
const pool = new Pool({ connectionString: databaseUrl });
try {
  const user = await pool.query<{ id: string }>(
    "select id from users where lower(email) = $1 and email_verified_at is not null",
    [email],
  );
  if (!user.rows[0]) {
    console.error("Compte vérifié introuvable. Le compte doit être créé avant l’attribution du rôle.");
    process.exitCode = 1;
  } else {
    const inserted = await pool.query("insert into user_roles (user_id, role) values ($1, $2) on conflict do nothing returning role", [user.rows[0].id, role]);
    console.log(inserted.rowCount ? `Rôle ${role} attribué.` : `Le rôle ${role} est déjà attribué.`);
  }
} finally {
  await pool.end();
}
