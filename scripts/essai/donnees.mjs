// Données d'essai du jour, créées par l'API comme le ferait l'application :
// un duel photo et un duel vidéo (Orion contre Nova, vote jusqu'à 20 h 55),
// et des publications approuvées pour éprouver le fil sans fin.
// Prérequis : serveur lancé (scripts/arene-pc.sh demarrer), worker vidéo lancé,
// node scripts/essai/comptes.mjs puis scripts/essai/medias.sh.
// Usage : node scripts/essai/donnees.mjs [--publications 25] [--sans-duels] [--sans-publications] [--videos]
//   --videos : trois publications vidéo (vidéos modernes de scripts/essai/medias.sh).
//   --stories : trois stories validées (deux d'Orion, dont une vidéo, et une de Nova).
//   --photos-profil : photos de profil et de couverture d'Orion, Nova et Votant_Essai (validées par la régie).
//   --demain : les duels ouvrent demain à 7 h et ferment à 20 h 55 (utile le soir).
//   --photos-reelles : six publications avec les photos réalistes de .local/medias-essai/ (orion-*, nova-*, votant-*).
import { existsSync, readFileSync, statSync } from "node:fs";
import { randomUUID } from "node:crypto";

const racine = new URL("../../", import.meta.url).pathname;
const api = process.env.ARENE_API ?? "http://127.0.0.1:3000";
const medias = `${racine}.local/medias-essai`;
const args = process.argv.slice(2);
const nombrePublications = Number(args[args.indexOf("--publications") + 1] ?? 25) || 25;
const avecDuels = !args.includes("--sans-duels");
const avecPublications = !args.includes("--sans-publications");
const avecVideos = args.includes("--videos");
const avecPhotosReelles = args.includes("--photos-reelles");
const pourDemain = args.includes("--demain");
const avecPhotosProfil = args.includes("--photos-profil");
const avecStories = args.includes("--stories");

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
  const jour = benin(pourDemain ? maintenant + 86_400_000 : maintenant).slice(0, 10);
  const fermeture = `${jour}T20:55:00+01:00`;
  if (!pourDemain && new Date(fermeture).getTime() - maintenant < 30 * 60_000) {
    console.log("Il est trop tard pour ouvrir un duel aujourd'hui (fermeture à 20 h 55) : duels ignorés.");
  } else {
    const ouverture = pourDemain
      ? `${jour}T07:00:00+01:00`
      : benin(Math.ceil((maintenant + 2 * 60_000) / 60_000) * 60_000);
    console.log("Envoi des photos et vidéos des duels…");
    // Photos réalistes (générées par le fondateur) si elles existent, sinon les dégradés.
    const photoDuel = (nom) => existsSync(`${medias}/${nom}-duel.jpg`) ? `${nom}-duel.jpg` : `${nom}-portrait.jpg`;
    const photoOrion = await envoyerMedia(orion, regie, photoDuel("orion"));
    const photoNova = await envoyerMedia(nova, regie, photoDuel("nova"));
    const videoDuel = (nom) => existsSync(`${medias}/${nom}-clip.mp4`) ? `${nom}-clip.mp4` : `${nom}-danse.mp4`;
    const videoOrion = await envoyerMedia(orion, regie, videoDuel("orion"));
    const videoNova = await envoyerMedia(nova, regie, videoDuel("nova"));
    for (const [question, categorie, a, b] of [
      ["Qui a livré la meilleure danse ?", "Danse", photoOrion, photoNova],
      ["Qui a le meilleur freestyle ?", "Vidéo", videoOrion, videoNova],
    ]) {
      await appel("/duels", {
        jeton: regie, methode: "POST",
        corps: { question, category: categorie, creatorAId: idOrion, mediaAId: a, creatorBId: idNova, mediaBId: b, opensAt: ouverture, votingClosesAt: fermeture },
      });
      console.log(`Duel « ${question} » : ouverture ${ouverture.slice(11, 16)}, vote jusqu'à 20 h 55.`);
    }
  }
}

if (avecPublications) {
console.log(`Création de ${nombrePublications} publications…`);
const auteurs = [["Orion", orion], ["Nova", nova], ["Votant_Essai", votant]];
const textes = [
  "Répétition ce soir, qui vient voir ? #musique #cotonou",
  "Nouveau pas de danse, dites-moi ce que vous en pensez. #danse",
  "Le défi du dimanche approche, préparez vos photos ! #defi #photo",
  "Merci pour vos votes d'hier soir.",
  "Qui sera en finale cette saison ? #arene",
];
const photoDuFil = (n) => `fil-${String(((n - 1) % 12) + 1).padStart(2, "0")}.jpg`;
for (let i = 1; i <= nombrePublications; i++) {
  const [nom, jeton] = auteurs[i % auteurs.length];
  // Une publication sur cinq porte 3 photos (pour le « 1/3 »), une sur deux une seule photo.
  const photos = i % 5 === 0 ? [photoDuFil(i), photoDuFil(i + 1), photoDuFil(i + 2)]
    : i % 2 === 0 ? [photoDuFil(i / 2)] : [];
  const photo = photos.length > 0;
  const mediaIds = [];
  for (const fichier of photos) mediaIds.push(await envoyerMedia(jeton, regie, fichier));
  const post = await appel("/posts", {
    jeton, methode: "POST",
    corps: { body: `${textes[i % textes.length]} (essai ${i}/${nombrePublications})`, mediaIds, visibility: "public" },
  });
  await appel(`/posts/moderation/posts/${post.id}`, { jeton: regie, methode: "POST", corps: { approved: true } });
  process.stdout.write(`  ${i} (${nom}${photo ? `, ${photos.length} photo${photos.length > 1 ? "s" : ""}` : ""})\n`);
}
}

if (avecVideos) {
  console.log("Création de 3 publications vidéo…");
  const clips = [
    ["Orion", orion, "orion-clip.mp4", "Nouveau pas de danse, dites-moi tout ! #danse #cotonou"],
    ["Nova", nova, "nova-clip.mp4", "Freestyle du soir, on monte le son. #chant #arene"],
    ["Votant_Essai", votant, "afro-clip.mp4", "Le défi du dimanche est lancé. #defi #afrobeat"],
  ];
  for (const [nom, jeton, fichier, texte] of clips) {
    const mediaIds = [await envoyerMedia(jeton, regie, fichier)];
    const post = await appel("/posts", { jeton, methode: "POST", corps: { body: texte, mediaIds, visibility: "public" } });
    await appel(`/posts/moderation/posts/${post.id}`, { jeton: regie, methode: "POST", corps: { approved: true } });
    console.log(`  vidéo de ${nom} publiée`);
  }
}
if (avecPhotosReelles) {
  console.log("Création de 6 publications avec de vraies photos…");
  const reelles = [
    ["Orion", orion, ["orion-couverture.jpg"], "Ce soir on a enflammé la place ! Merci Cotonou 🔥 #danse #cotonou"],
    ["Nova", nova, ["nova-couverture.jpg"], "Merci pour l'énergie d'hier soir, vous êtes incroyables 💙 #chant #live"],
    ["Votant_Essai", votant, ["votant-couverture.jpg"], "Soirée au maquis avec la team, on attend le verdict de 21 h ! #arene"],
    ["Votant_Essai", votant, ["chanteur-neon.jpg"], "Le concert d'hier, quelle ambiance ! #musique"],
    ["Nova", nova, ["nova-profil.jpg", "nova-couverture.jpg", "nova-duel.jpg"], "Mes trois looks de la semaine, votre préféré ? #style"],
    ["Orion", orion, ["orion-duel.jpg", "orion-couverture.jpg", "orion-profil.jpg"], "Coulisses de la répétition 💜 #danse"],
  ];
  for (const [nom, jeton, fichiers, texte] of reelles) {
    if (!fichiers.every((f) => existsSync(`${medias}/${f}`))) { console.log(`  ${nom} : photo absente, publication ignorée`); continue; }
    const mediaIds = [];
    for (const f of fichiers) mediaIds.push(await envoyerMedia(jeton, regie, f));
    const post = await appel("/posts", { jeton, methode: "POST", corps: { body: texte, mediaIds, visibility: "public" } });
    await appel(`/posts/moderation/posts/${post.id}`, { jeton: regie, methode: "POST", corps: { approved: true } });
    console.log(`  ${nom} : ${fichiers.length} photo${fichiers.length > 1 ? "s" : ""}`);
  }
}
if (avecPhotosProfil) {
  console.log("Photos de profil et de couverture…");
  for (const [nom, jeton, prefixe] of [["Orion", orion, "orion"], ["Nova", nova, "nova"], ["Votant_Essai", votant, "votant"]]) {
    const avatar = `${prefixe}-profil.jpg`;
    const couverture = `${prefixe}-couverture.jpg`;
    if (!existsSync(`${medias}/${avatar}`) || !existsSync(`${medias}/${couverture}`)) { console.log(`  ${nom} : photos absentes`); continue; }
    const avatarMediaId = await envoyerMedia(jeton, regie, avatar);
    const coverMediaId = await envoyerMedia(jeton, regie, couverture);
    await appel("/profiles/me", { jeton, methode: "PATCH", corps: { avatarMediaId, coverMediaId } });
    console.log(`  ${nom} : photo de profil et couverture posées`);
  }
}
if (avecStories) {
  console.log("Stories…");
  for (const [nom, jeton, fichier] of [["Orion", orion, "orion-duel.jpg"], ["Orion", orion, "orion-clip.mp4"], ["Nova", nova, "nova-couverture.jpg"]]) {
    if (!existsSync(`${medias}/${fichier}`)) { console.log(`  ${nom} : ${fichier} absent`); continue; }
    const mediaIds = [await envoyerMedia(jeton, regie, fichier)];
    const story = await appel("/stories", { jeton, methode: "POST", corps: { mediaIds, visibility: "public" } });
    await appel(`/posts/moderation/stories/${story.id}`, { jeton: regie, methode: "POST", corps: { approved: true } });
    console.log(`  story de ${nom} (${fichier}) publiée`);
  }
}
console.log("Données d'essai prêtes.");
