"use client";

import { CalendarDays, CheckCircle2, Clock3, Film, Image as ImageIcon, Plus, Swords, Trophy, Users } from "lucide-react";
import { useEffect, useState, type FormEvent } from "react";
import { beninDateIso, validateDifferentCreators, validateVotingClose } from "../../lib/duel-schedule";
import { beninDayLabel, beninParts, beninTime, CampBadge, campColor, DuelState, Loading, PageHeader, useNow } from "../ui";

interface Creator { id: string; name: string; campName: string | null; campColorId: string | null; }
interface Media { id: string; mediaType: "image" | "video"; previewUrl: string; durationSeconds: number | null; }
interface RegieDuel { id: string; question: string; category: string; opensAt: string; votingClosesAt: string; verdictAt: string; state: string; voterCount: number; creatorA: Creator; creatorB: Creator; }
const todayInBenin = () => beninParts().day;

export default function DuelsPage() {
  const [duels, setDuels] = useState<RegieDuel[]>([]);
  const [creators, setCreators] = useState<Creator[]>([]);
  const [mediaA, setMediaA] = useState<Media[]>([]);
  const [mediaB, setMediaB] = useState<Media[]>([]);
  const [creatorAId, setCreatorAId] = useState(""); const [creatorBId, setCreatorBId] = useState("");
  const [mediaAId, setMediaAId] = useState(""); const [mediaBId, setMediaBId] = useState("");
  const [question, setQuestion] = useState(""); const [category, setCategory] = useState(""); const [day, setDay] = useState(todayInBenin()); const [openTime, setOpenTime] = useState("18:00"); const [closeTime, setCloseTime] = useState("20:55");
  const [message, setMessage] = useState(""); const [error, setError] = useState(""); const [busy, setBusy] = useState(true); const [loaded, setLoaded] = useState(false);
  const now = useNow(30_000);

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
    if (!mediaAId || !mediaBId) { setError("Choisis une vidéo ou une photo approuvée pour chaque camp."); return; }
    if (!validateVotingClose(closeTime)) { setError("La fermeture ne peut pas dépasser 20 h 55."); return; }
    try {
      setBusy(true);
      let opensAt: string; let votingClosesAt: string;
      try { opensAt = beninDateIso(day, openTime); votingClosesAt = beninDateIso(day, closeTime); }
      catch (reason) { setError(errorMessage(reason)); return; }
      // La réponse de création n'a pas la forme d'une ligne de liste : on relit la liste de la régie.
      await request<unknown>("/api/duels", "POST", { question, category, creatorAId, mediaAId, creatorBId, mediaBId, opensAt, votingClosesAt });
      await load();
      setQuestion(""); setCategory(""); setCreatorAId(""); setCreatorBId(""); setMediaAId(""); setMediaBId(""); setMediaA([]); setMediaB([]);
      setMessage("Duel publié. Il apparaîtra dans le fil à son heure d’ouverture.");
    } catch (reason) { setError(errorMessage(reason)); }
    finally { setBusy(false); }
  }

  const creatorA = creators.find((creator) => creator.id === creatorAId);
  const creatorB = creators.find((creator) => creator.id === creatorBId);
  const sameColor = creatorA?.campColorId && creatorA.campColorId === creatorB?.campColorId;
  const days = groupByDay(duels, now ?? new Date());

  return <main>
    <PageHeader icon={<Swords />} title="Duels" subtitle="Les duels des 8 prochains jours. Heure du Bénin, verdict automatique à 21 h.">
      <a href="#nouveau-duel"><button type="button" className="btn-primary"><Plus aria-hidden="true" />Nouveau duel</button></a>
    </PageHeader>

    {message && <p role="status" className="alert-success"><CheckCircle2 aria-hidden="true" />{message}</p>}
    {error && <p role="alert">{error} <button type="button" className="btn-secondary" onClick={() => void load()}>Réessayer</button></p>}
    {busy && !loaded && <Loading>Chargement des duels…</Loading>}
    {loaded && !error && duels.length === 0 && <div className="empty-state"><Swords aria-hidden="true" /><p>Aucun duel programmé pour les 8 prochains jours.</p></div>}

    {days.map(([label, list]) => <div key={label} className="day-group">
      <div className="day-title"><CalendarDays aria-hidden="true" width={16} height={16} />{label}</div>
      <div className="duel-grid">
        {list.map((duel) => <article key={duel.id} className="duel-card" style={{ ["--camp-a" as string]: campColor(duel.creatorA.campColorId) ?? "#f25f14", ["--camp-b" as string]: campColor(duel.creatorB.campColorId) ?? "#2489e8" }}>
          <div className="duel-top"><span className="tag">{duel.category}</span><DuelState state={duel.state} /></div>
          <h3 className="duel-question">{duel.question}</h3>
          <div className="versus">
            <div className="side"><strong>{duel.creatorA.name}</strong><CampBadge campName={duel.creatorA.campName} campColorId={duel.creatorA.campColorId} /></div>
            <span className="vs-badge" aria-label="contre">VS</span>
            <div className="side b"><strong>{duel.creatorB.name}</strong><CampBadge campName={duel.creatorB.campName} campColorId={duel.creatorB.campColorId} /></div>
          </div>
          <div className="duel-meta">
            <span><Clock3 aria-hidden="true" />Ouverture <b>{beninTime(duel.opensAt)}</b></span>
            <span><Clock3 aria-hidden="true" />Fermeture <b>{beninTime(duel.votingClosesAt)}</b></span>
            <span><Trophy aria-hidden="true" />Verdict <b>{beninTime(duel.verdictAt)}</b></span>
            <span><Users aria-hidden="true" /><b>{duel.voterCount}</b> votant{duel.voterCount > 1 ? "s" : ""}</span>
          </div>
        </article>)}
      </div>
    </div>)}

    <section className="panel" id="nouveau-duel" aria-labelledby="titre-nouveau">
      <div className="panel-head"><div className="t"><Plus aria-hidden="true" /><h2 id="titre-nouveau">Nouveau duel</h2></div><span className="count">Heure du Bénin (UTC+1)</span></div>
      <form onSubmit={publish}>
        <label>Question<input required maxLength={200} placeholder="Qui a le meilleur pas de danse ?" value={question} onChange={(event) => setQuestion(event.target.value)} /></label>
        <label>Catégorie<input required maxLength={80} placeholder="Danse, chant, humour, mode…" value={category} onChange={(event) => setCategory(event.target.value)} /></label>
        <div className="camp-grid">
          <CampPicker side="A" creators={creators} creator={creatorA} creatorId={creatorAId} media={mediaA} mediaId={mediaAId}
            onCreator={(id) => { setCreatorAId(id); setMediaAId(""); void loadMedia(id, "A"); }} onMedia={setMediaAId} />
          <CampPicker side="B" creators={creators} creator={creatorB} creatorId={creatorBId} media={mediaB} mediaId={mediaBId}
            onCreator={(id) => { setCreatorBId(id); setMediaBId(""); void loadMedia(id, "B"); }} onMedia={setMediaBId} />
        </div>
        {sameColor && <p role="alert">Les deux camps ont la même couleur. Le serveur en attribuera une de secours à l’un des deux (D-036).</p>}
        <div className="form-grid-3">
          <label>Jour<input required type="date" value={day} onChange={(event) => setDay(event.target.value)} /></label>
          <label>Ouverture<input required type="time" value={openTime} onChange={(event) => setOpenTime(event.target.value)} /></label>
          <label>Fermeture (20 h 55 au plus tard)<input required type="time" max="20:55" value={closeTime} onChange={(event) => setCloseTime(event.target.value)} /></label>
        </div>
        <span className="verdict-chip"><Trophy aria-hidden="true" />Verdict révélé à 21 h, sur tous les écrans à la même seconde.</span>
        <button className="btn-primary" type="submit" disabled={busy}>Publier le duel</button>
      </form>
    </section>
  </main>;
}

function CampPicker({ side, creators, creator, creatorId, media, mediaId, onCreator, onMedia }: {
  side: "A" | "B"; creators: Creator[]; creator: Creator | undefined; creatorId: string; media: Media[]; mediaId: string;
  onCreator: (id: string) => void; onMedia: (id: string) => void;
}) {
  const color = campColor(creator?.campColorId);
  return <fieldset className="camp-col" style={{ ["--camp" as string]: color ?? "#24507a" }}>
    <legend>Camp {side}</legend>
    <select required value={creatorId} onChange={(event) => onCreator(event.target.value)} aria-label={`Créateur du camp ${side}`}>
      <option value="">Choisir un créateur vérifié</option>
      {creators.map((item) => <option key={item.id} value={item.id}>{item.name}</option>)}
    </select>
    {creator && <CampBadge campName={creator.campName} campColorId={creator.campColorId} />}
    {creator && media.length === 0 && <p className="empty-state">Aucune vidéo ni photo approuvée pour {creator.name}.</p>}
    {media.length > 0 && <div className="media-picker" role="group" aria-label={`Média du camp ${side}`}>
      {media.map((item) => <button key={item.id} type="button" className="media-option" aria-pressed={item.id === mediaId} onClick={() => onMedia(item.id)}
        aria-label={`${item.mediaType === "video" ? "Vidéo" : "Photo"}${item.durationSeconds ? ` de ${Math.round(item.durationSeconds)} s` : ""}`}>
        {item.mediaType === "video" ? <video src={item.previewUrl} muted preload="metadata" /> : <img src={item.previewUrl} alt="" />}
        <span className="kind">{item.mediaType === "video" ? <><Film width={12} height={12} aria-hidden="true" /> {item.durationSeconds ? `${Math.round(item.durationSeconds)} s` : "Vidéo"}</> : <><ImageIcon width={12} height={12} aria-hidden="true" /> Photo</>}</span>
      </button>)}
    </div>}
  </fieldset>;
}

function groupByDay(duels: RegieDuel[], now: Date): Array<[string, RegieDuel[]]> {
  const groups = new Map<string, RegieDuel[]>();
  for (const duel of [...duels].sort((a, b) => a.opensAt.localeCompare(b.opensAt))) {
    const label = beninDayLabel(duel.opensAt, now);
    groups.set(label, [...(groups.get(label) ?? []), duel]);
  }
  return [...groups.entries()];
}

async function request<T>(path: string, method: "GET" | "POST", body?: object): Promise<T> {
  const response = await fetch(path, { method, headers: body ? { "content-type": "application/json" } : undefined, body: body ? JSON.stringify(body) : undefined, cache: "no-store" });
  const payload = await response.json().catch(() => null);
  if (!response.ok) throw new Error(typeof payload?.message === "string" ? payload.message : "Opération impossible.");
  return payload as T;
}
function errorMessage(reason: unknown): string { return reason instanceof Error ? reason.message : "Une erreur inattendue est survenue."; }
