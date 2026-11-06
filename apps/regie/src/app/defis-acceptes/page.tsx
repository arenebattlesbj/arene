"use client";

import { CalendarDays, CheckCircle2, ExternalLink, RefreshCw, Swords } from "lucide-react";
import { useEffect, useState, type FormEvent } from "react";
import { beninDateIso, validateVotingClose } from "../../lib/duel-schedule";
import { Loading, PageHeader } from "../ui";

interface CreatorChallenge {
  id: string;
  challengerId: string;
  challengerName: string;
  challengedId: string;
  challengedName: string;
  question: string;
  mediaId: string;
  responseMediaId: string | null;
  status: "accepted";
  expiresAt: string;
  createdAt: string;
  scheduledDuelId: string | null;
  mediaUrl: string | null;
  responseMediaUrl: string | null;
}

interface ScheduleForm {
  day: string;
  opensAt: string;
  votingClosesAt: string;
}

const EMPTY_SCHEDULE: ScheduleForm = { day: "", opensAt: "", votingClosesAt: "" };

export default function AcceptedCreatorChallengesPage() {
  const [items, setItems] = useState<CreatorChallenge[]>([]);
  const [forms, setForms] = useState<Record<string, ScheduleForm>>({});
  const [workingId, setWorkingId] = useState<string | null>(null);
  const [busy, setBusy] = useState(true);
  const [loaded, setLoaded] = useState(false);
  const [message, setMessage] = useState("");
  const [error, setError] = useState("");

  async function load() {
    setBusy(true);
    setError("");
    try {
      const result = await request<unknown>("/api/creator-challenges", "GET");
      if (!isChallengePage(result)) throw new Error("La file des défis acceptés ne correspond pas au contrat attendu.");
      setItems(result.items);
      setForms((current) => Object.fromEntries(result.items.map((item) => [item.id, current[item.id] ?? EMPTY_SCHEDULE])));
      setLoaded(true);
    } catch (cause) {
      setLoaded(false);
      setError(errorMessage(cause));
    } finally {
      setBusy(false);
    }
  }

  useEffect(() => { void load(); }, []);

  function updateSchedule(id: string, update: Partial<ScheduleForm>) {
    setForms((current) => ({ ...current, [id]: { ...(current[id] ?? EMPTY_SCHEDULE), ...update } }));
  }

  async function schedule(challenge: CreatorChallenge, event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const form = forms[challenge.id] ?? EMPTY_SCHEDULE;
    if (!form.day || !form.opensAt || !form.votingClosesAt) {
      setError("Choisis le jour, l’heure d’ouverture et l’heure de fermeture.");
      return;
    }
    if (!validateVotingClose(form.votingClosesAt)) {
      setError("La fermeture du vote ne peut pas dépasser 20 h 55.");
      return;
    }
    if (form.votingClosesAt <= form.opensAt) {
      setError("La fermeture du vote doit suivre l’ouverture.");
      return;
    }

    let opensAt: string;
    let votingClosesAt: string;
    try {
      opensAt = beninDateIso(form.day, form.opensAt);
      votingClosesAt = beninDateIso(form.day, form.votingClosesAt);
    } catch (cause) {
      setError(errorMessage(cause));
      return;
    }

    setWorkingId(challenge.id);
    setError("");
    setMessage("");
    try {
      const result = await request<unknown>(
        `/api/creator-challenges/${encodeURIComponent(challenge.id)}/schedule`,
        "POST",
        { opensAt, votingClosesAt },
        crypto.randomUUID(),
      );
      if (!isScheduleResult(result)) throw new Error("La réponse de programmation ne correspond pas au contrat attendu.");
      setItems((current) => current.filter((item) => item.id !== challenge.id));
      setMessage(result.alreadyScheduled
        ? `Ce défi avait déjà été programmé (duel ${result.duelId}).`
        : `Duel programmé pour ${challenge.challengerName} et ${challenge.challengedName}.`);
    } catch (cause) {
      setError(errorMessage(cause));
    } finally {
      setWorkingId(null);
    }
  }

  return <main>
    <PageHeader icon={<CalendarDays />} title="Défis acceptés" subtitle="Programme les duels issus des défis que les deux créateurs ont acceptés.">
      {loaded && <span className="tag"><Swords aria-hidden="true" />{items.length} à programmer</span>}
      <button type="button" className="btn-secondary" disabled={busy} onClick={() => void load()}><RefreshCw aria-hidden="true" />Actualiser</button>
    </PageHeader>

    {message && <p role="status" className="alert-success"><CheckCircle2 aria-hidden="true" />{message}</p>}
    {error && <p role="alert">{error} <button type="button" className="btn-secondary" disabled={busy} onClick={() => void load()}>Réessayer</button></p>}
    {busy && !loaded && <Loading>Chargement des défis acceptés…</Loading>}
    {loaded && !busy && !error && items.length === 0 && <div className="empty-state"><Swords aria-hidden="true" /><p>Aucun défi accepté à programmer.</p></div>}

    <ul className="record-list">
      {items.map((challenge) => {
        const form = forms[challenge.id] ?? EMPTY_SCHEDULE;
        return <li key={challenge.id} className="challenge-card">
          <div className="challenge-heading">
            <div><span className="pill">À programmer</span><p className="when">Envoyé le {formatBeninDate(challenge.createdAt)}</p></div>
            <span className="tag">Créateurs</span>
          </div>
          <h2 className="challenge-question">{challenge.question}</h2>
          <div className="challenge-versus">
            <div><span>Défi lancé par</span><strong>{challenge.challengerName}</strong></div>
            <span className="vs-badge" aria-label="contre">VS</span>
            <div><span>Défi accepté par</span><strong>{challenge.challengedName}</strong></div>
          </div>
          <div className="challenge-media-links" aria-label="Médias du défi">
            <MediaLink label={`Média proposé par ${challenge.challengerName}`} url={challenge.mediaUrl} />
            <MediaLink label={`Réponse de ${challenge.challengedName}`} url={challenge.responseMediaUrl} />
          </div>
          <form className="challenge-schedule" onSubmit={(event) => void schedule(challenge, event)}>
            <div className="challenge-schedule-fields">
              <label>Jour du duel<input required type="date" value={form.day} onChange={(event) => updateSchedule(challenge.id, { day: event.target.value })} /></label>
              <label>Ouverture (heure du Bénin)<input required type="time" value={form.opensAt} onChange={(event) => updateSchedule(challenge.id, { opensAt: event.target.value })} /></label>
              <label>Fermeture du vote (20 h 55 au plus tard)<input required type="time" max="20:55" value={form.votingClosesAt} onChange={(event) => updateSchedule(challenge.id, { votingClosesAt: event.target.value })} /></label>
            </div>
            <p className="when">Le serveur vérifie l’horaire et fixe le verdict à 21 h.</p>
            <button type="submit" className="btn-primary" disabled={workingId === challenge.id}>Programmer le duel</button>
          </form>
        </li>;
      })}
    </ul>
  </main>;
}

function MediaLink({ label, url }: { label: string; url: string | null }) {
  return url
    ? <a className="challenge-media-link" href={url} target="_blank" rel="noreferrer"><span>{label}</span><ExternalLink aria-hidden="true" /></a>
    : <span className="challenge-media-link unavailable">{label} — média indisponible</span>;
}

function isChallengePage(value: unknown): value is { items: CreatorChallenge[] } {
  if (!isRecord(value) || !Array.isArray(value.items)) return false;
  return value.items.every((item) =>
    isRecord(item) &&
    typeof item.id === "string" &&
    typeof item.challengerId === "string" &&
    typeof item.challengerName === "string" &&
    typeof item.challengedId === "string" &&
    typeof item.challengedName === "string" &&
    typeof item.question === "string" &&
    typeof item.mediaId === "string" &&
    (item.responseMediaId === null || typeof item.responseMediaId === "string") &&
    item.status === "accepted" &&
    typeof item.expiresAt === "string" &&
    typeof item.createdAt === "string" &&
    (item.scheduledDuelId === null || typeof item.scheduledDuelId === "string") &&
    (item.mediaUrl === null || typeof item.mediaUrl === "string") &&
    (item.responseMediaUrl === null || typeof item.responseMediaUrl === "string")
  );
}

function isScheduleResult(value: unknown): value is { duelId: string; alreadyScheduled: boolean } {
  return isRecord(value) && typeof value.duelId === "string" && typeof value.alreadyScheduled === "boolean";
}

async function request<T>(path: string, method: "GET" | "POST", body?: object, idempotencyKey?: string): Promise<T> {
  const headers = new Headers();
  if (body) headers.set("content-type", "application/json");
  if (idempotencyKey) headers.set("idempotency-key", idempotencyKey);
  const response = await fetch(path, {
    method,
    headers,
    body: body ? JSON.stringify(body) : undefined,
    cache: "no-store",
  });
  const payload = await response.json().catch(() => null);
  if (!response.ok) throw new Error(errorMessage(payload));
  return payload as T;
}

function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === "object" && value !== null;
}

function formatBeninDate(value: string): string {
  const date = new Date(value);
  if (Number.isNaN(date.getTime())) return "Date indisponible";
  return date.toLocaleString("fr-FR", {
    timeZone: "Africa/Porto-Novo",
    day: "numeric",
    month: "long",
    year: "numeric",
    hour: "2-digit",
    minute: "2-digit",
  });
}

function errorMessage(reason: unknown): string {
  if (reason instanceof Error) return reason.message;
  if (isRecord(reason) && typeof reason.message === "string") return reason.message;
  return "Une erreur inattendue a empêché l’opération.";
}
