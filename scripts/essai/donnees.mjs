// Données d'essai du jour, créées par l'API comme le ferait l'application :
// un duel photo et un duel vidéo (Orion contre Nova, vote jusqu'à 20 h 55),
// et des publications approuvées pour éprouver le fil sans fin.
// Prérequis : serveur lancé (scripts/arene-pc.sh demarrer), worker vidéo lancé,
// node scripts/essai/comptes.mjs puis scripts/essai/medias.sh.
// Usage : node scripts/essai/donnees.mjs [--publications 25] [--sans-duels]
import { readFileSync, statSync } from "node:fs";
import { randomUUID } from "node:crypto";

const racine = new URL("../../", import.meta.url).pathname;
const api = process.env.ARENE_API ?? "http://127.0.0.1:3000";
const medias = `${racine}.local/medias-essai`;
const args = process.argv.slice(2);
const nombrePublications = Number(args[args.indexOf("--publications") + 1] ?? 25) || 25;
const avecDuels = !args.includes("--sans-duels");

// pseudo → { email, motDePasse }, lu dans la fiche écrite par comptes.mjs.
const comptes = Object.fromEntries(
  [...readFileSync(`${racine}.local/comptes-essai.txt`, "utf8").matchAll(/pseudo\s+: (\S+)\n\s+e-mail\s+: (\S+)\n\s+mot de passe : (\S+)/g)].map(
    (m) => [m[1], { email: m[2], motDePasse: m[3] }],
  ),
);

async function appel(chemin, { jeton, methode = "GET", corps } = {}) {
  const r = await fetch(`${api}${chemin}`, {
    method: methode,
    headers: {
      ...(jeton ? { authorization: `Bearer ${jeton}` } : {}),
      ...(corps ? { "content-type": "application/json" } : {}),
      ...(methode === "POST" ? { "idempotency-key": randomUUID() } : {}),
    },
    body: corps ? JSON.stringify(corps) : undefined,
  });
  const texte = await r.text();
  const donnees = texte ? JSON.parse(texte) : null;
  if (!r.ok) throw new Error(`${methode} ${chemin} → ${r.status} ${JSON.stringify(donnees?.message ?? donnees)}`);
  return donnees;
}

async function connexion(pseudo) {
  const compte = comptes[pseudo];
  if (!compte) throw new Error(`Compte ${pseudo} absent de .local/comptes-essai.txt : lance scripts/essai/comptes.mjs`);
  const r = await appel("/auth/connexion", {
    methode: "POST",
    corps: { identifier: compte.email, password: compte.motDePasse, deviceKey: `essai-script-${pseudo.toLowerCase()}`, platform: "web", deviceName: "Script d'essai" },
  });
  if (!r.accessToken) throw new Error(`Connexion de ${pseudo} : défi de connexion inattendu (relance scripts/essai/comptes.mjs)`);
  return r.accessToken;
}

const attendre = (ms) => new Promise((ok) => setTimeout(ok, ms));

async function envoyerMedia(jeton, regie, fichier) {
  const chemin = `${medias}/${fichier}`;
  const video = fichier.endsWith(".mp4");
  const taille = statSync(chemin).size;
  const envoi = await appel("/media/uploads", {
    jeton, methode: "POST",
    corps: { mediaType: video ? "video" : "image", contentType: video ? "video/mp4" : "image/jpeg", sizeBytes: taille },
  });
  const put = await fetch(envoi.uploadUrl, { method: "PUT", headers: envoi.headers, body: readFileSync(chemin) });
  if (!put.ok) throw new Error(`Téléversement de ${fichier} → ${put.status}`);
  await appel(`/media/${envoi.mediaId}/complete`, { jeton, methode: "POST" });
  for (let essai = 0; essai < 120; essai++) {
    const etat = await appel(`/media/${envoi.mediaId}`, { jeton });
    if (etat.status === "pending_moderation") break;
    if (["rejected", "failed", "expired"].includes(etat.status)) throw new Error(`${fichier} : ${etat.status}`);
    if (essai === 119) throw new Error(`${fichier} : traitement trop long (le worker vidéo tourne-t-il ?)`);
    await attendre(1000);
  }
  await appel(`/media/${envoi.mediaId}/moderation`, { jeton: regie, methode: "POST", corps: { approved: true } });
  return envoi.mediaId;
}

const benin = (ms) => new Date(ms + 3600_000).toISOString().slice(0, 19) + "+01:00";

const regie = await connexion("Essai_Claude");
const orion = await connexion("Orion");
const nova = await connexion("Nova");
const votant = await connexion("Votant_Essai");
const moi = async (jeton) => (await appel("/moi", { jeton })).id;
const idOrion = await moi(orion);
const idNova = await moi(nova);

if (avecDuels) {
  const maintenant = Date.now();
  const jour = benin(maintenant).slice(0, 10);
  const fermeture = `${jour}T20:55:00+01:00`;
  if (new Date(fermeture).getTime() - maintenant < 30 * 60_000) {
    console.log("Il est trop tard pour ouvrir un duel aujourd'hui (fermeture à 20 h 55) : duels ignorés.");
  } else {
    const ouverture = benin(Math.ceil((maintenant + 2 * 60_000) / 60_000) * 60_000);
    console.log("Envoi des photos et vidéos des duels…");
    const photoOrion = await envoyerMedia(orion, regie, "orion-portrait.jpg");
    const photoNova = await envoyerMedia(nova, regie, "nova-portrait.jpg");
    const videoOrion = await envoyerMedia(orion, regie, "orion-danse.mp4");
    const videoNova = await envoyerMedia(nova, regie, "nova-danse.mp4");
    for (const [question, categorie, a, b] of [
      ["Quelle affiche donne le plus envie de venir ?", "Affiche (essai)", photoOrion, photoNova],
      ["Qui a le meilleur pas de danse ?", "Danse (essai)", videoOrion, videoNova],
    ]) {
      await appel("/duels", {
        jeton: regie, methode: "POST",
        corps: { question, category: categorie, creatorAId: idOrion, mediaAId: a, creatorBId: idNova, mediaBId: b, opensAt: ouverture, votingClosesAt: fermeture },
      });
      console.log(`Duel « ${question} » : ouverture ${ouverture.slice(11, 16)}, vote jusqu'à 20 h 55.`);
    }
  }
}

console.log(`Création de ${nombrePublications} publications…`);
const auteurs = [["Orion", orion], ["Nova", nova], ["Votant_Essai", votant]];
const textes = [
  "Répétition ce soir, qui vient voir ?",
  "Nouveau pas de danse, dites-moi ce que vous en pensez.",
  "Le défi du dimanche approche, préparez vos photos !",
  "Merci pour vos votes d'hier soir.",
  "Qui sera en finale cette saison ?",
];
for (let i = 1; i <= nombrePublications; i++) {
  const [nom, jeton] = auteurs[i % auteurs.length];
  const photo = i % 2 === 0 ? `fil-${String(((i / 2 - 1) % 12) + 1).padStart(2, "0")}.jpg` : null;
  const mediaIds = photo ? [await envoyerMedia(jeton, regie, photo)] : [];
  const post = await appel("/posts", {
    jeton, methode: "POST",
    corps: { body: `${textes[i % textes.length]} (essai ${i}/${nombrePublications})`, mediaIds, visibility: "public" },
  });
  await appel(`/posts/moderation/posts/${post.id}`, { jeton: regie, methode: "POST", corps: { approved: true } });
  process.stdout.write(`  ${i} (${nom}${photo ? ", photo" : ""})\n`);
}
console.log("Données d'essai prêtes.");
