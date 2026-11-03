"use client";

import { useEffect, useState, type FormEvent } from "react";
import { beninDateIso, validateDifferentCreators, validateVotingClose } from "../../lib/duel-schedule";

interface Creator { id: string; name: string; campName: string | null; campColorId: string | null; }
interface Media { id: string; mediaType: "image" | "video"; previewUrl: string; durationSeconds: number | null; }
interface RegieDuel { id: string; question: string; category: string; opensAt: string; votingClosesAt: string; verdictAt: string; state: string; voterCount: number; creatorA: Creator; creatorB: Creator; }
const today = () => new Date().toISOString().slice(0, 10);

export default function DuelsPage() {
  const [duels, setDuels] = useState<RegieDuel[]>([]);
  const [creators, setCreators] = useState<Creator[]>([]);
  const [mediaA, setMediaA] = useState<Media[]>([]);
  const [mediaB, setMediaB] = useState<Media[]>([]);
  const [creatorAId, setCreatorAId] = useState(""); const [creatorBId, setCreatorBId] = useState("");
  const [mediaAId, setMediaAId] = useState(""); const [mediaBId, setMediaBId] = useState("");
  const [question, setQuestion] = useState(""); const [category, setCategory] = useState(""); const [day, setDay] = useState(today()); const [openTime, setOpenTime] = useState("18:00"); const [closeTime, setCloseTime] = useState("20:55");
  const [message, setMessage] = useState(""); const [error, setError] = useState(""); const [busy, setBusy] = useState(true); const [loaded, setLoaded] = useState(false);

  async function load() {
    setBusy(true); setError("");
    try {
      const [duelPage, creatorPage] = await Promise.all([
        request<{ items: RegieDuel[] }>("/api/duels", "GET"),
        request<{ items: Creator[] }>("/api/createurs", "GET"),
      ]);
      setDuels(duelPage.items); setCreators(creatorPage.items); setLoaded(true);
    } catch (reason) { setLoaded(false); setError(errorMessage(reason)); }
    finally { setBusy(false); }
  }
  useEffect(() => { void load(); }, []);
  async function loadMedia(creatorId: string, side: "A" | "B") {
    if (!creatorId) { side === "A" ? setMediaA([]) : setMediaB([]); return; }
    try {
      const page = await request<{ items: Media[] }>(`/api/createurs/${creatorId}/medias`, "GET");
      side === "A" ? setMediaA(page.items) : setMediaB(page.items);
    } catch (reason) { setError(errorMessage(reason)); }
  }
  async function publish(event: FormEvent) {
    event.preventDefault(); setMessage(""); setError("");
    if (!validateDifferentCreators(creatorAId, creatorBId)) { setError("Choisis deux créateurs différents."); return; }
    if (!validateVotingClose(closeTime)) { setError("La fermeture ne peut pas dépasser 20 h 55."); return; }
    try {
      setBusy(true);
      let opensAt: string; let votingClosesAt: string;
      try { opensAt = beninDateIso(day, openTime); votingClosesAt = beninDateIso(day, closeTime); }
      catch (reason) { setError(errorMessage(reason)); return; }
      // La réponse de création n'a pas la forme d'une ligne de liste : on relit la liste de la régie.
      await request<unknown>("/api/duels", "POST", { question, category, creatorAId, mediaAId, creatorBId, mediaBId, opensAt, votingClosesAt });
      await load();
      setMessage("Duel publié.");
    } catch (reason) { setError(errorMessage(reason)); }
    finally { setBusy(false); }
  }
  const creatorA = creators.find((creator) => creator.id === creatorAId); const creatorB = creators.find((creator) => creator.id === creatorBId);

  return <main>
    <h1 className="page-title">Duels programmés</h1>{message && <p role="status">{message}</p>}
    {busy && <p role="status">Chargement des duels…</p>}
    {error && <><p role="alert">{error}</p><button type="button" onClick={() => void load()}>Réessayer</button></>}
    {loaded && !busy && !error && duels.length === 0 && <p className="empty-state">Aucun duel chargé.</p>}
    <ul className="duel-list">
      {duels.map((duel) => <li key={duel.id} className="card">
        <strong>{duel.question}</strong><p>{duel.category} · {duel.state} · {duel.voterCount} votant(s)</p>
        <div className="camp-list"><CampBadge campName={duel.creatorA.campName} campColorId={duel.creatorA.campColorId} /> <span>contre</span> <CampBadge campName={duel.creatorB.campName} campColorId={duel.creatorB.campColorId} /></div>
        <p>{new Date(duel.opensAt).toLocaleString("fr-FR")} — fermeture {new Date(duel.votingClosesAt).toLocaleString("fr-FR")}</p>
      </li>)}
    </ul>
    <section className="card"><h2>Nouveau duel</h2><p>Toutes les heures sont celles du Bénin (UTC+01:00). Le verdict est fixé à 21 h.</p>
    <form onSubmit={publish} className="duel-form">
      <label>Question<input required maxLength={200} value={question} onChange={(event) => setQuestion(event.target.value)} /></label>
      <label>Catégorie<input required maxLength={80} value={category} onChange={(event) => setCategory(event.target.value)} /></label>
      <div className="camp-grid">
        <fieldset><legend>Camp A{creatorA && ` — ${creatorA.name}`}</legend>
          {creatorA && <CampBadge campName={creatorA.campName} campColorId={creatorA.campColorId} />}
          <select required value={creatorAId} onChange={(event) => { setCreatorAId(event.target.value); setMediaAId(""); void loadMedia(event.target.value, "A"); }}><option value="">Choisir un créateur</option>{creators.map((creator) => <option key={creator.id} value={creator.id}>{creator.name}</option>)}</select>
          <select required value={mediaAId} onChange={(event) => setMediaAId(event.target.value)}><option value="">Choisir un média approuvé</option>{mediaA.map((media) => <option key={media.id} value={media.id}>{media.mediaType} {media.durationSeconds ? `${media.durationSeconds} s` : ""}</option>)}</select>
          {mediaAId && <MediaPreview media={mediaA.find((media) => media.id === mediaAId)} alt="Aperçu du camp A" />}
        </fieldset>
        <fieldset><legend>Camp B{creatorB && ` — ${creatorB.name}`}</legend>
          {creatorB && <CampBadge campName={creatorB.campName} campColorId={creatorB.campColorId} />}
          <select required value={creatorBId} onChange={(event) => { setCreatorBId(event.target.value); setMediaBId(""); void loadMedia(event.target.value, "B"); }}><option value="">Choisir un créateur</option>{creators.map((creator) => <option key={creator.id} value={creator.id}>{creator.name}</option>)}</select>
          <select required value={mediaBId} onChange={(event) => setMediaBId(event.target.value)}><option value="">Choisir un média approuvé</option>{mediaB.map((media) => <option key={media.id} value={media.id}>{media.mediaType} {media.durationSeconds ? `${media.durationSeconds} s` : ""}</option>)}</select>
          {mediaBId && <MediaPreview media={mediaB.find((media) => media.id === mediaBId)} alt="Aperçu du camp B" />}
        </fieldset>
      </div>
      <label>Jour<input required type="date" value={day} onChange={(event) => setDay(event.target.value)} /></label>
      <label>Ouverture<input required type="time" value={openTime} onChange={(event) => setOpenTime(event.target.value)} /></label>
      <label>Fermeture, au plus tard à 20 h 55<input required type="time" max="20:55" value={closeTime} onChange={(event) => setCloseTime(event.target.value)} /></label>
      <strong>Verdict : 21 h (heure du Bénin)</strong>
      <button className="btn-primary" type="submit" disabled={busy}>Publier le duel</button>
    </form></section>
  </main>;
}

async function request<T>(path: string, method: "GET" | "POST", body?: object): Promise<T> {
  const response = await fetch(path, { method, headers: body ? { "content-type": "application/json" } : undefined, body: body ? JSON.stringify(body) : undefined, cache: "no-store" });
  const payload = await response.json().catch(() => null);
  if (!response.ok) throw new Error(typeof payload?.message === "string" ? payload.message : "Opération impossible.");
  return payload as T;
}
function errorMessage(reason: unknown): string { return reason instanceof Error ? reason.message : "Une erreur inattendue est survenue."; }

const CAMP_COLORS: Record<string, string> = {
  // Identifiants envoyés par le serveur (migration 017), en anglais.
  lagoon: "#35C8FF", electric_blue: "#4D8DFF", violet: "#C084FC", rose: "#FF74B8",
  turquoise: "#35D6C1", citron: "#C3E86D", jade: "#54D6A4", coral: "#FF7474",
};

function CampBadge({ campName, campColorId }: { campName: string | null; campColorId: string | null }) {
  const name = campName ?? "Camp sans nom";
  const color = (campColorId && CAMP_COLORS[campColorId]) || "transparent";
  return <span className="camp-badge"><span className="camp-dot" style={{ backgroundColor: color }} />{name}</span>;
}

function MediaPreview({ media, alt }: { media: Media | undefined; alt: string }) {
  if (!media) return null;
  return media.mediaType === "video"
    ? <video controls src={media.previewUrl} className="media-preview" />
    : <img src={media.previewUrl} alt={alt} className="media-preview" />;
}
