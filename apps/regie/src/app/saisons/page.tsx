"use client";

import { CalendarDays, RefreshCw } from "lucide-react";
import { useCallback, useEffect, useMemo, useState, type FormEvent } from "react";
import { PageHeader } from "../ui";

interface Season {
  id: string;
  name: string;
  status: string;
  startsAt: string;
  endsAt: string;
  currentWeek: number;
  totalWeeks: number;
}

interface SeasonMatch {
  id: string;
  round: number;
  position: number;
  status: string;
  duelId: string | null;
  battleId: string | null;
  scheduledAt: string | null;
  winner: { name: string } | null;
  creatorA: { name: string } | null;
  creatorB: { name: string } | null;
}

interface SeasonForm {
  name: string;
  startsAt: string;
  endsAt: string;
  participantIds: string;
  roundSchedule: string[];
}

const EMPTY_FORM: SeasonForm = {
  name: "",
  startsAt: "",
  endsAt: "",
  participantIds: "",
  roundSchedule: [],
};

export default function SeasonsPage() {
  const [season, setSeason] = useState<Season | null>(null);
  const [matches, setMatches] = useState<SeasonMatch[]>([]);
  const [form, setForm] = useState<SeasonForm>(EMPTY_FORM);
  const [busy, setBusy] = useState(false);
  const [loaded, setLoaded] = useState(false);
  const [error, setError] = useState("");
  const [message, setMessage] = useState("");
  const [duelIds, setDuelIds] = useState<Record<string, string>>({});
  const participantIds = useMemo(
    () => form.participantIds.split(/\s+/u).filter(Boolean),
    [form.participantIds],
  );
  const roundCount = participantIds.length >= 2
    ? Math.ceil(Math.log2(participantIds.length))
    : 0;

  const loadSeason = useCallback(async () => {
    setBusy(true);
    setError("");
    try {
      const current = await request<Season | null>("/api/saisons", "GET");
      setSeason(current);
      if (current) {
        const page = await request<{ items: SeasonMatch[] }>(
          `/api/saisons/${encodeURIComponent(current.id)}/matches?limit=50`,
          "GET",
        );
        setMatches(page.items);
      } else {
        setMatches([]);
      }
      setLoaded(true);
    } catch (reason) {
      setLoaded(false);
      setError(messageFor(reason));
    } finally {
      setBusy(false);
    }
  }, []);

  useEffect(() => { void loadSeason(); }, [loadSeason]);

  function updateParticipants(value: string) {
    const count = value.split(/\s+/u).filter(Boolean).length;
    const rounds = count >= 2 ? Math.ceil(Math.log2(count)) : 0;
    setForm((current) => ({
      ...current,
      participantIds: value,
      roundSchedule: Array.from(
        { length: rounds },
        (_, index) => current.roundSchedule[index] ?? "",
      ),
    }));
  }

  async function createSeason(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setBusy(true);
    setError("");
    setMessage("");
    try {
      const result = await request<{ id: string }>(
        "/api/saisons",
        "POST",
        {
          name: form.name.trim(),
          startsAt: new Date(form.startsAt).toISOString(),
          endsAt: new Date(form.endsAt).toISOString(),
          participantIds,
          roundSchedule: form.roundSchedule.map((date) => new Date(date).toISOString()),
        },
      );
      setMessage("Saison créée. Les vainqueurs avanceront automatiquement au verdict.");
      setForm(EMPTY_FORM);
      await loadSeason();
      if (!result.id) throw new Error("Le serveur n’a pas confirmé la saison créée.");
    } catch (reason) {
      setError(messageFor(reason));
    } finally {
      setBusy(false);
    }
  }

  async function attachDuel(match: SeasonMatch) {
    if (!season) return;
    const duelId = duelIds[match.id]?.trim();
    if (!duelId) {
      setError("Saisis l’identifiant du duel prévu pour ces deux créateurs.");
      return;
    }
    setBusy(true);
    setError("");
    setMessage("");
    try {
      await request(
        `/api/saisons/${encodeURIComponent(season.id)}/matches/${encodeURIComponent(match.id)}/duel`,
        "POST",
        { duelId },
      );
      setMessage("Duel associé. Le match s’activera à l’heure prévue.");
      await loadSeason();
    } catch (reason) {
      setError(messageFor(reason));
    } finally {
      setBusy(false);
    }
  }

  return (
    <main>
      <PageHeader
        icon={<CalendarDays />}
        title="Saisons"
        subtitle="Créer le tableau et suivre l’avancement des créateurs vérifiés."
      >
        <button type="button" className="btn-secondary" disabled={busy} onClick={() => void loadSeason()}>
          <RefreshCw aria-hidden="true" />Actualiser
        </button>
      </PageHeader>

      <section>
        <h2>Créer une saison</h2>
        <form onSubmit={createSeason} className="narrow-form">
          <label>
            Nom de la saison
            <input required maxLength={120} value={form.name} onChange={(event) => setForm({ ...form, name: event.target.value })} />
          </label>
          <label>
            Début
            <input required type="datetime-local" value={form.startsAt} onChange={(event) => setForm({ ...form, startsAt: event.target.value })} />
          </label>
          <label>
            Fin
            <input required type="datetime-local" value={form.endsAt} onChange={(event) => setForm({ ...form, endsAt: event.target.value })} />
          </label>
          <label>
            Identifiants des créateurs vérifiés (un par ligne, de 2 à 16)
            <textarea required rows={5} value={form.participantIds} onChange={(event) => updateParticipants(event.target.value)} />
          </label>
          {form.roundSchedule.map((date, index) => (
            <label key={index}>
              Date du {roundName(index + 1, roundCount)}
              <input
                required
                type="datetime-local"
                value={date}
                onChange={(event) => setForm((current) => ({
                  ...current,
                  roundSchedule: current.roundSchedule.map((value, round) => round === index ? event.target.value : value),
                }))}
              />
            </label>
          ))}
          <button type="submit" disabled={busy || roundCount === 0 || !form.roundSchedule.every(Boolean)}>
            Créer la saison
          </button>
        </form>
      </section>

      {busy && <p role="status">Chargement…</p>}
      {message && <p role="status">{message}</p>}
      {error && <p role="alert">{error}</p>}

      <section>
        <h2>Avancement</h2>
        {loaded && !busy && !error && !season && <p className="empty-state">Aucune saison en cours ou programmée.</p>}
        {season && (
          <>
            <article className="card">
              <h3>{season.name}</h3>
              <p>Semaine {season.currentWeek} sur {season.totalWeeks} · {season.status}</p>
              <p>{new Date(season.startsAt).toLocaleDateString("fr-FR")} – {new Date(season.endsAt).toLocaleDateString("fr-FR")}</p>
            </article>
            <ul className="record-list">
              {matches.map((match) => (
                <li key={match.id} className="card">
                  <strong>{roundName(match.round, season.totalWeeks)} · Match {match.position + 1}</strong>
                  <p>{match.creatorA?.name ?? "À venir"} contre {match.creatorB?.name ?? "À venir"}</p>
                  <p>État : {match.status}{match.winner ? ` · Vainqueur : ${match.winner.name}` : ""}</p>
                  {match.scheduledAt && <p>Prévu le {new Date(match.scheduledAt).toLocaleString("fr-FR")}</p>}
                  {!match.duelId && !match.battleId && match.creatorA && match.creatorB && match.status === "scheduled" && (
                    <div className="narrow-form">
                      <label>
                        Identifiant du duel {match.creatorA.name} contre {match.creatorB.name}
                        <input
                          required
                          value={duelIds[match.id] ?? ""}
                          onChange={(event) => setDuelIds((current) => ({ ...current, [match.id]: event.target.value }))}
                        />
                      </label>
                      <button type="button" disabled={busy} onClick={() => void attachDuel(match)}>
                        Associer le duel
                      </button>
                    </div>
                  )}
                </li>
              ))}
            </ul>
          </>
        )}
      </section>
    </main>
  );
}

async function request<T>(path: string, method: "GET" | "POST", body?: unknown): Promise<T> {
  const response = await fetch(path, {
    method,
    headers: body === undefined ? undefined : { "Content-Type": "application/json" },
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  const data: unknown = await response.json().catch(() => null);
  if (!response.ok) {
    const message = data && typeof data === "object" && "message" in data
      ? String(data.message)
      : `La requête a échoué (${response.status}).`;
    throw new Error(message);
  }
  return data as T;
}

function messageFor(reason: unknown): string {
  return reason instanceof Error ? reason.message : "La requête a échoué.";
}

function roundName(round: number, total: number): string {
  const remaining = total - round;
  if (remaining === 0) return "Finale";
  if (remaining === 1) return "Demi-finale";
  if (remaining === 2) return "Quart de finale";
  return `Tour ${round}`;
}
