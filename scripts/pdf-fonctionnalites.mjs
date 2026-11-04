// PDF « Arène — ce qui fonctionne » : lu dans docs/fonctionnalites/validees.json,
// écrit dans docs/fonctionnalites/Arene-fonctionnalites.pdf (Chrome sans fenêtre).
// Usage : node scripts/pdf-fonctionnalites.mjs
//         node scripts/pdf-fonctionnalites.mjs --capture 1-2   (capture l'écran de l'émulateur
//         dans docs/fonctionnalites/captures/1-2.jpg, réduite à 540 px de large)
//
// Format d'un lot dans validees.json (ajouté quand le fondateur valide le lot) :
// { "numero": 1, "titre": "Entrer dans Arène", "valideLe": "2026-11-06",
//   "fonctionnalites": [ { "numero": "1.1", "titre": "…", "description": "…",
//                         "capture": "captures/1-1.png" } ] }
import { readFileSync, writeFileSync, existsSync, mkdtempSync, rmSync } from "node:fs";
import { execFileSync } from "node:child_process";
import { tmpdir } from "node:os";
import { join } from "node:path";

const racine = new URL("../", import.meta.url).pathname;
const dossier = `${racine}docs/fonctionnalites`;

const indexCapture = process.argv.indexOf("--capture");
if (indexCapture !== -1) {
  const nom = process.argv[indexCapture + 1];
  if (!/^[0-9]+-[0-9]+[a-z]?$/.test(nom ?? "")) throw new Error("Nom de capture attendu, par exemple 1-2");
  const png = execFileSync("adb", ["-e", "exec-out", "screencap", "-p"], { maxBuffer: 64 * 1024 * 1024 });
  const sortie = `${dossier}/captures/${nom}.jpg`;
  execFileSync("python3", ["-c",
    "import sys,io;from PIL import Image;i=Image.open(io.BytesIO(sys.stdin.buffer.read())).convert('RGB');"
    + "i=i.resize((540,int(i.height*540/i.width)));i.save(sys.argv[1],quality=82)", sortie], { input: png });
  console.log(`Capture enregistrée : docs/fonctionnalites/captures/${nom}.jpg`);
  process.exit(0);
}
const donnees = JSON.parse(readFileSync(`${dossier}/validees.json`, "utf8"));
const polices = `${racine}apps/mobile/assets/fonts`;
const logo = `${racine}apps/regie/public/images/arene-logo.webp`;

const echapper = (texte = "") =>
  String(texte).replace(/[&<>"]/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" })[c]);
const date = (iso) =>
  new Date(`${iso}T12:00:00`).toLocaleDateString("fr-FR", { day: "numeric", month: "long", year: "numeric" });

const lots = [...donnees.lots].sort((a, b) => a.numero - b.numero);
const valides = new Set(lots.map((lot) => `Lot ${lot.numero} `));
const prochains = (donnees.prochains ?? []).filter((titre) => ![...valides].some((v) => titre.startsWith(v)));
const total = lots.length + prochains.length;
const nbFonctions = lots.reduce((n, lot) => n + lot.fonctionnalites.length, 0);
const aujourdhui = new Date().toISOString().slice(0, 10);

// Une capture, ou deux côte à côte (« capture » en sombre, « captureClair » en clair).
const image = (chemin, legende) => {
  const img = chemin && existsSync(`${dossier}/${chemin}`)
    ? `<img class="capture" src="file://${dossier}/${chemin}" alt="">`
    : `<div class="capture vide">Capture à venir</div>`;
  return legende ? `<figure>${img}<figcaption>${legende}</figcaption></figure>` : img;
};

const carte = (f) => {
  const double = Boolean(f.captureClair);
  const captures = double ? image(f.capture, "Sombre") + image(f.captureClair, "Clair") : image(f.capture);
  return `<article class="fonction${double ? " double" : ""}">
    <div class="captures">${captures}</div>
    <div class="texte">
      <div class="numero">${echapper(f.numero)}</div>
      <h3>${echapper(f.titre)}</h3>
      <p>${echapper(f.description)}</p>
      <div class="ok">✓ Vérifié sur l'émulateur, avec le vrai serveur</div>
    </div>
  </article>`;
};

const pagesLots = lots.map((lot) => `<section class="lot">
  <header class="bandeau">
    <div class="lot-numero">Lot ${lot.numero}</div>
    <h2>${echapper(lot.titre)}</h2>
    <div class="valide">Validé le ${date(lot.valideLe)}</div>
  </header>
  <div class="grille">${lot.fonctionnalites.map(carte).join("")}</div>
</section>`).join("");

const html = `<!doctype html><html lang="fr"><head><meta charset="utf-8">
<title>Arène — ce qui fonctionne</title>
<style>
  @font-face { font-family: Poppins; font-weight: 400; src: url(file://${polices}/Poppins-Regular.ttf); }
  @font-face { font-family: Poppins; font-weight: 500; src: url(file://${polices}/Poppins-Medium.ttf); }
  @font-face { font-family: Poppins; font-weight: 600; src: url(file://${polices}/Poppins-SemiBold.ttf); }
  @font-face { font-family: Poppins; font-weight: 800; src: url(file://${polices}/Poppins-ExtraBold.ttf); }
  @page { size: A4; margin: 0; }
  :root { --nuit: #020C18; --surface: #071A2C; --ligne: #173352; --ivoire: #F5F7FA; --gris: #93A4B8;
          --orange: #F25F14; --or: #FFC23D; --succes: #3FBF8F; --encre: #0D2540; --doux: #5B6B7F; }
  * { box-sizing: border-box; }
  body { margin: 0; font-family: Poppins, sans-serif; color: var(--encre); -webkit-print-color-adjust: exact; print-color-adjust: exact; }
  .couverture { height: 297mm; padding: 28mm 22mm; background: radial-gradient(120% 70% at 50% 0%, #0D2540 0%, var(--nuit) 70%);
                color: var(--ivoire); display: flex; flex-direction: column; page-break-after: always; }
  .couverture img { width: 68mm; }
  .couverture h1 { font-size: 34pt; font-weight: 800; line-height: 1.1; margin: 22mm 0 6mm; }
  .couverture .sous { color: var(--gris); font-size: 13pt; max-width: 140mm; }
  .chiffres { display: flex; gap: 8mm; margin-top: 16mm; }
  .chiffre { background: var(--surface); border: 1px solid var(--ligne); border-radius: 6mm; padding: 6mm 8mm; min-width: 48mm; }
  .chiffre b { display: block; font-size: 28pt; font-weight: 800; color: var(--ivoire); }
  .chiffre span { color: var(--gris); font-size: 10pt; }
  .progression { margin-top: 14mm; height: 4mm; background: var(--surface); border-radius: 2mm; overflow: hidden; }
  .progression div { height: 100%; background: linear-gradient(90deg, var(--orange), var(--or)); }
  .couverture .bas { margin-top: auto; color: var(--gris); font-size: 10pt; }
  .lot { padding: 16mm 16mm 10mm; page-break-before: always; }
  .bandeau { border-left: 2mm solid var(--orange); padding: 2mm 0 2mm 6mm; margin-bottom: 6mm; }
  .lot-numero { color: var(--orange); font-weight: 600; font-size: 10pt; text-transform: uppercase; letter-spacing: .08em; }
  .bandeau h2 { margin: 1mm 0; font-size: 22pt; font-weight: 800; color: var(--nuit); }
  .valide { color: var(--succes); font-weight: 600; font-size: 10pt; }
  .grille { display: grid; grid-template-columns: 1fr 1fr; gap: 5mm; }
  .fonction.double { grid-column: 1 / -1; }
  .captures { display: flex; gap: 3mm; flex: none; }
  figure { margin: 0; text-align: center; }
  figcaption { font-size: 7.5pt; color: var(--gris); margin-top: 1mm; }
  .fonction { display: flex; gap: 5mm; padding: 4mm; border: 1px solid #DCE3EC; border-radius: 5mm; background: #F7F9FC; break-inside: avoid; }
  .capture { width: 28mm; height: 60mm; object-fit: cover; border-radius: 3mm; border: 1px solid var(--ligne); background: var(--nuit); flex: none; }
  .double .capture { width: 27mm; height: 58mm; }
  .capture.vide { display: flex; align-items: center; justify-content: center; text-align: center; color: var(--gris); font-size: 8pt; padding: 2mm; }
  .texte { display: flex; flex-direction: column; }
  .numero { color: var(--orange); font-weight: 600; font-size: 9pt; }
  .fonction h3 { margin: 1mm 0 2mm; font-size: 12pt; font-weight: 600; color: var(--nuit); }
  .fonction p { margin: 0; font-size: 9pt; line-height: 1.42; color: var(--doux); }
  .ok { margin-top: auto; padding-top: 3mm; font-size: 8pt; color: var(--succes); font-weight: 500; }
  .suite { padding: 16mm; page-break-before: always; }
  .suite h2 { font-size: 20pt; font-weight: 800; color: var(--nuit); margin: 0 0 6mm; }
  .suite li { list-style: none; padding: 3mm 0; border-bottom: 1px solid #E6EBF1; color: var(--doux); font-size: 11pt; }
  .suite li::before { content: "○"; color: var(--orange); margin-right: 4mm; }
</style></head><body>
<section class="couverture">
  <img src="file://${logo}" alt="Arène">
  <h1>Ce qui fonctionne<br>dans Arène</h1>
  <div class="sous">Chaque fonctionnalité de ce document a été testée par le fondateur sur l'application, avec le vrai serveur, puis validée lot par lot.</div>
  <div class="chiffres">
    <div class="chiffre"><b>${lots.length} / ${total}</b><span>lots validés</span></div>
    <div class="chiffre"><b>${nbFonctions}</b><span>fonctionnalités qui marchent</span></div>
  </div>
  <div class="progression"><div style="width:${total ? Math.round((lots.length / total) * 100) : 0}%"></div></div>
  <div class="bas">Mis à jour le ${date(aujourdhui)} · Le réseau social où le public décide</div>
</section>
${pagesLots}
${prochains.length ? `<section class="suite"><h2>Les prochains lots</h2><ul>${prochains.map((t) => `<li>${echapper(t)}</li>`).join("")}</ul></section>` : ""}
</body></html>`;

const fichierHtml = `${dossier}/fonctionnalites.html`;
writeFileSync(fichierHtml, html);
const profil = mkdtempSync(join(tmpdir(), "arene-pdf-"));
try {
  execFileSync("google-chrome", [
    "--headless=new", "--disable-gpu", "--no-first-run", `--user-data-dir=${profil}`,
    "--allow-file-access-from-files", "--no-pdf-header-footer",
    `--print-to-pdf=${dossier}/Arene-fonctionnalites.pdf`, `file://${fichierHtml}`,
  ], { stdio: "ignore", timeout: 60_000 });
} finally {
  rmSync(profil, { recursive: true, force: true });
}
console.log(`PDF prêt : docs/fonctionnalites/Arene-fonctionnalites.pdf (${lots.length} lot(s) validé(s), ${nbFonctions} fonctionnalité(s))`);
