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
  const [message, setMessage] = useState(""); const [error, setError] = useState(""); const [busy, setBusy] = useState(false);

  async function load() {
    setBusy(true); setError("");
    try {
      const [duelPage, creatorPage] = await Promise.all([
        request<{ items: RegieDuel[] }>("/api/duels", "GET"),
        request<{ items: Creator[] }>("/api/createurs", "GET"),
      ]);
      setDuels(duelPage.items); setCreators(creatorPage.items);
    } catch (reason) { setError(errorMessage(reason)); }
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
      const duel = await request<RegieDuel>("/api/duels", "POST", { question, category, creatorAId, mediaAId, creatorBId, mediaBId, opensAt, votingClosesAt });
      setDuels((current) => [...current, duel].sort((a, b) => a.opensAt.localeCompare(b.opensAt))); setMessage("Duel publié.");
    } catch (reason) { setError(errorMessage(reason)); }
    finally { setBusy(false); }
  }
  const creatorA = creators.find((creator) => creator.id === creatorAId); const creatorB = creators.find((creator) => creator.id === creatorBId);

  return <main style={{ maxWidth: 960, margin: "0 auto", padding: "32px 16px" }}>
    <h1>Duels programmés</h1>{message && <p role="status">{message}</p>}{error && <p role="alert" style={{ color: "var(--err)" }}>{error}</p>}
    <ul style={{ listStyle: "none", padding: 0, display: "grid", gap: 12 }}>
      {duels.map((duel) => <li key={duel.id} style={{ border: "1px solid var(--line)", padding: 16 }}>
        <strong>{duel.question}</strong><p>{duel.category} · {duel.state} · {duel.voterCount} votant(s)</p>
        <p>{duel.creatorA.name} ({duel.creatorA.campName ?? duel.creatorA.campColorId}) contre {duel.creatorB.name} ({duel.creatorB.campName ?? duel.creatorB.campColorId})</p>
        <p>{new Date(duel.opensAt).toLocaleString("fr-FR")} — fermeture {new Date(duel.votingClosesAt).toLocaleString("fr-FR")}</p>
      </li>)}
    </ul>
    <h2>Nouveau duel</h2><p>Toutes les heures sont celles du Bénin (UTC+01:00). Le verdict est fixé à 21 h.</p>
    <form onSubmit={publish} style={{ display: "grid", gap: 12, maxWidth: 620 }}>
      <label>Question<input required maxLength={200} value={question} onChange={(event) => setQuestion(event.target.value)} /></label>
      <label>Catégorie<input required maxLength={80} value={category} onChange={(event) => setCategory(event.target.value)} /></label>
      <fieldset><legend>Camp A{creatorA && ` — ${creatorA.name} · ${creatorA.campName ?? creatorA.campColorId}`}</legend>
        <select required value={creatorAId} onChange={(event) => { setCreatorAId(event.target.value); setMediaAId(""); void loadMedia(event.target.value, "A"); }}><option value="">Choisir un créateur</option>{creators.map((creator) => <option key={creator.id} value={creator.id}>{creator.name}</option>)}</select>
        <select required value={mediaAId} onChange={(event) => setMediaAId(event.target.value)}><option value="">Choisir un média approuvé</option>{mediaA.map((media) => <option key={media.id} value={media.id}>{media.mediaType} {media.durationSeconds ? `${media.durationSeconds} s` : ""}</option>)}</select>
        {mediaAId && mediaA.find((media) => media.id === mediaAId)?.previewUrl && <img alt="Aperçu du camp A" src={mediaA.find((media) => media.id === mediaAId)?.previewUrl} style={{ maxWidth: 240 }} />}
      </fieldset>
      <fieldset><legend>Camp B{creatorB && ` — ${creatorB.name} · ${creatorB.campName ?? creatorB.campColorId}`}</legend>
        <select required value={creatorBId} onChange={(event) => { setCreatorBId(event.target.value); setMediaBId(""); void loadMedia(event.target.value, "B"); }}><option value="">Choisir un créateur</option>{creators.map((creator) => <option key={creator.id} value={creator.id}>{creator.name}</option>)}</select>
        <select required value={mediaBId} onChange={(event) => setMediaBId(event.target.value)}><option value="">Choisir un média approuvé</option>{mediaB.map((media) => <option key={media.id} value={media.id}>{media.mediaType} {media.durationSeconds ? `${media.durationSeconds} s` : ""}</option>)}</select>
        {mediaBId && mediaB.find((media) => media.id === mediaBId)?.previewUrl && <img alt="Aperçu du camp B" src={mediaB.find((media) => media.id === mediaBId)?.previewUrl} style={{ maxWidth: 240 }} />}
      </fieldset>
      <label>Jour<input required type="date" value={day} onChange={(event) => setDay(event.target.value)} /></label>
      <label>Ouverture<input required type="time" value={openTime} onChange={(event) => setOpenTime(event.target.value)} /></label>
      <label>Fermeture, au plus tard à 20 h 55<input required type="time" max="20:55" value={closeTime} onChange={(event) => setCloseTime(event.target.value)} /></label>
      <strong>Verdict : 21 h (heure du Bénin)</strong>
      <button type="submit" disabled={busy}>Publier le duel</button>
    </form>
  </main>;
}

async function request<T>(path: string, method: "GET" | "POST", body?: object): Promise<T> {
  const response = await fetch(path, { method, headers: body ? { "content-type": "application/json" } : undefined, body: body ? JSON.stringify(body) : undefined, cache: "no-store" });
  const payload = await response.json().catch(() => null);
  if (!response.ok) throw new Error(typeof payload?.message === "string" ? payload.message : "Opération impossible.");
  return payload as T;
}
function errorMessage(reason: unknown): string { return reason instanceof Error ? reason.message : "Une erreur inattendue est survenue."; }
