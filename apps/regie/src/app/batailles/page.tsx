"use client";

import { Clapperboard, RefreshCw } from "lucide-react";
import { PageHeader } from "../ui";
import { useEffect, useState, type FormEvent } from "react";

type BattleStatus = "SCHEDULED" | "PREPARATION" | "LIVE" | "ENDED" | "INTERRUPTED" | string;
type OfficialEvent = { type: string; [key: string]: unknown };

interface Battle {
  id: string;
  creatorAId: string;
  creatorBId: string;
  status: BattleStatus;
  lastSeq: number;
  createdAt: string;
  scheduledAt: string | null;
}

interface BattleForm {
  creatorA: string;
  creatorB: string;
  finalTierMinSupporters: string;
  scheduledAt: string;
}

const INITIAL_FORM: BattleForm = { creatorA: "", creatorB: "", finalTierMinSupporters: "10", scheduledAt: "" };

export default function BattlesPage() {
  const [battles, setBattles] = useState<Battle[]>([]);
  const [events, setEvents] = useState<Record<string, OfficialEvent[]>>({});
  const [form, setForm] = useState<BattleForm>(INITIAL_FORM);
  const [busy, setBusy] = useState(true); const [loaded, setLoaded] = useState(false);
  const [message, setMessage] = useState("");
  const [error, setError] = useState("");

  async function loadBattles() {
    setBusy(true);
    setError("");
    setMessage("");
    try {
      const loaded = await request<Battle[]>("/api/batailles", "GET", undefined, isBattleList);
      setBattles(loaded);
      const logs = await Promise.all(loaded.map(async (battle) => {
        const log = await request<OfficialEvent[]>(
          `/api/batailles/${battle.id}/events?after=${Math.max(0, battle.lastSeq - 100)}`,
          "GET",
          undefined,
          isEventList,
        );
        return [battle.id, log] as const;
      }));
      setEvents(Object.fromEntries(logs));
      setLoaded(true);
      setMessage(`${loaded.length} bataille(s) chargée(s).`);
    } catch (reason) {
      setLoaded(false);
      setError(errorMessage(reason));
    } finally {
      setBusy(false);
    }
  }

  useEffect(() => { void loadBattles(); }, []);

  async function createBattle(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setBusy(true);
    setError("");
    setMessage("");
    try {
      await request<{ id: string }>(
        "/api/batailles",
        "POST",
        {
          creatorA: form.creatorA,
          creatorB: form.creatorB,
          specialEvent: false,
          finalTierMinSupporters: Number(form.finalTierMinSupporters),
          ...(form.scheduledAt ? { scheduledAt: new Date(form.scheduledAt).toISOString() } : {}),
        },
        isIdResponse,
      );
      setForm(INITIAL_FORM);
      setMessage("Bataille créée. Recharge la liste pour la piloter.");
      await loadBattles();
    } catch (reason) {
      setError(errorMessage(reason));
    } finally {
      setBusy(false);
    }
  }

  async function command(battle: Battle, action: string, body?: object) {
    setBusy(true);
    setError("");
    setMessage("");
    try {
      if (action === "truth") {
        await request(`/api/verdicts/battles/${battle.id}/truth`, "POST", undefined, isObject);
      } else {
        await request(
          `/api/batailles/${battle.id}/${action}`,
          "POST",
          body,
          action === "performances" || action === "jury" || action === "moments" || action === "reveal"
            ? isObject
            : isEmptyResponse,
        );
      }
      setMessage("Commande acceptée par le serveur.");
      await loadBattles();
    } catch (reason) {
      setError(errorMessage(reason));
    } finally {
      setBusy(false);
    }
  }

  return (
    <main>
      <PageHeader icon={<Clapperboard />} title="Grands directs" subtitle="Le serveur décide des transitions et ferme les votes. Aucun décompte de voix avant le verdict.">
        <button type="button" className="btn-secondary" disabled={busy} onClick={loadBattles}><RefreshCw aria-hidden="true" />Actualiser les batailles</button>
      </PageHeader>

      <section>
        <h2>Créer une bataille ordinaire</h2>
        <form onSubmit={createBattle} className="narrow-form">
          <label>
            Identifiant du créateur A
            <input required maxLength={64} value={form.creatorA} onChange={(event) => setForm({ ...form, creatorA: event.target.value })} />
          </label>
          <label>
            Identifiant du créateur B
            <input required maxLength={64} value={form.creatorB} onChange={(event) => setForm({ ...form, creatorB: event.target.value })} />
          </label>
          <label>
            Supporters requis pour le dernier palier
            <input
              required
              type="number"
              min={1}
              step={1}
              value={form.finalTierMinSupporters}
              onChange={(event) => setForm({ ...form, finalTierMinSupporters: event.target.value })}
            />
          </label>
          <label>
            Heure prévue du direct (facultatif)
            <input
              type="datetime-local"
              value={form.scheduledAt}
              onChange={(event) => setForm({ ...form, scheduledAt: event.target.value })}
            />
          </label>
          <button type="submit" disabled={busy}>Créer</button>
        </form>
      </section>

      {busy && <p role="status">Chargement des batailles…</p>}
      {message && <p role="status">{message}</p>}
      {error && <><p role="alert">{error}</p><button type="button" onClick={() => void loadBattles()}>Réessayer</button></>}

      <section>
        <h2>Batailles</h2>
        {loaded && !busy && !error && battles.length === 0 ? <p className="empty-state">Aucune bataille chargée.</p> : !error && battles.length > 0 ? (
          <ul className="record-list">
            {battles.map((battle) => (
              <li key={battle.id} className="card">
                <strong>{battle.creatorAId} contre {battle.creatorBId}</strong>
                <p>État : {battle.status} · Événement officiel n° {battle.lastSeq}</p>
                {battle.scheduledAt && <p>Prévu le : {new Date(battle.scheduledAt).toLocaleString("fr-FR")}</p>}
                <p className="break-anywhere">Bataille : {battle.id}</p>
                <BattleControls
                  battle={battle}
                  events={events[battle.id] ?? []}
                  busy={busy}
                  run={(action, body) => command(battle, action, body)}
                />
              </li>
            ))}
          </ul>
        ) : null}
      </section>
    </main>
  );
}

function BattleControls({
  battle,
  events,
  busy,
  run,
}: {
  battle: Battle;
  events: OfficialEvent[];
  busy: boolean;
  run: (action: string, body?: object) => void;
}) {
  const last = events.at(-1);
  const lastType = last?.type;
  const lastMoment = last?.type === "MOMENT_TRIGGERED" ? last.moment : undefined;
  const lastPerformanceSide = [...events].reverse().find((event) => event.type === "PERFORMANCE_STARTED")?.side;
  const round = [...events].reverse().find((event) => event.type === "ROUND_STARTED")?.round;
  const lastRoundReveal = [...events].reverse().find((event) => event.type === "ROUND_REVEALED");
  const isDecided = lastRoundReveal !== undefined &&
    typeof lastRoundReveal.pointsA === "number" &&
    typeof lastRoundReveal.pointsB === "number" &&
    lastRoundReveal.pointsA !== lastRoundReveal.pointsB;

  if (battle.status === "INTERRUPTED") {
    return <p role="alert">Direct interrompu au redémarrage du serveur. Aucun vote ni résultat n’a été repris.</p>;
  }
  if (battle.status === "ENDED") return <p>Direct terminé.</p>;

  return (
    <div className="battle-controls">
      <section className="control-panel"><h3>Déroulé</h3><div className="control-grid">
        {battle.status === "SCHEDULED" && <button disabled={busy} onClick={() => run("preparation")}>Préparer</button>}
        {battle.status === "PREPARATION" && <button disabled={busy} onClick={() => run("start")}>Démarrer le direct</button>}
        {battle.status === "LIVE" && <>
          {(lastType === "BATTLE_STATUS_CHANGED" || lastType === "ROUND_REPLAYED" || (lastType === "ROUND_REVEALED" && !isDecided)) && <button disabled={busy} onClick={() => run("rounds")}>Ouvrir la manche suivante</button>}
          {lastType === "ROUND_STARTED" && <button disabled={busy} onClick={() => run("performances", { side: "A" })}>Passage A</button>}
          {lastType === "PERFORMANCE_STARTED" && lastPerformanceSide === "A" && <button disabled={busy} onClick={() => run("performances", { side: "B" })}>Passage B</button>}
          {lastType === "PERFORMANCE_STARTED" && lastPerformanceSide === "B" && <button disabled={busy} onClick={() => run("vote/open")}>Ouvrir les votes</button>}
          {lastType === "VOTE_OPENED" && <p>Vote ouvert ; fermeture automatique par l’horloge du serveur.</p>}
          {lastType === "VOTE_CLOSED" && <button disabled={busy} onClick={() => run("reveal")}>Révéler la manche</button>}
          {lastType === "ROUND_REVEALED" && Number(round) >= 3 && isDecided && <button disabled={busy} onClick={() => run("truth")}>Déclencher le verdict</button>}
          {lastMoment === "TRUTH" && <button disabled={busy} onClick={() => run("end")}>Terminer le direct</button>}
        </>}
        {lastType === "VOTE_OPENED" && <p>Manche {String(round)} · résultats cachés jusqu’à la révélation.</p>}
      </div></section>
      {battle.status === "LIVE" && <section className="control-panel"><h3>Moments</h3><div className="control-grid">
        <button disabled={busy} onClick={() => run("moments", { moment: "CREATORS_ENTRANCE" })}>Entrée des créateurs</button>
        <button disabled={busy} onClick={() => run("moments", { moment: "FINAL_COUNTDOWN" })}>Compte à rebours final</button>
      </div></section>}
      {battle.status === "LIVE" && <section className="control-panel incident-panel"><h3>Incidents</h3><div className="control-grid">
        <button className="btn-danger" disabled={busy || !["PERFORMANCE_STARTED", "VOTE_OPENED", "ROUND_PAUSED"].includes(String(lastType))} onClick={() => run("pause", { reason: "Incident signalé par la régie" })}>Mettre en pause</button>
        {lastType === "ROUND_PAUSED" && <button className="btn-danger" disabled={busy} onClick={() => run("resume")}>Reprendre</button>}
        {lastType === "ROUND_PAUSED" && <button className="btn-danger" disabled={busy} onClick={() => run("replay")}>Rejouer la manche</button>}
      </div></section>}
    </div>
  );
}

async function request<T>(
  path: string,
  method: "GET" | "POST",
  body: object | undefined,
  isExpected: (value: unknown) => value is T,
): Promise<T> {
  const response = await fetch(path, {
    method,
    headers: body ? { "content-type": "application/json" } : undefined,
    body: body ? JSON.stringify(body) : undefined,
    cache: "no-store",
  });
  let payload: unknown;
  if (response.status !== 204) {
    try {
      payload = await response.json();
    } catch {
      throw new Error("La réponse de l’API n’est pas lisible.");
    }
  }
  if (!response.ok) throw new Error(errorMessage(payload));
  if (!isExpected(payload)) throw new Error("La réponse de l’API ne correspond pas au contrat attendu.");
  return payload;
}

function isBattle(value: unknown): value is Battle {
  if (typeof value !== "object" || value === null) return false;
  const battle = value as Record<string, unknown>;
  return typeof battle.id === "string" && typeof battle.creatorAId === "string" &&
    typeof battle.creatorBId === "string" && typeof battle.status === "string" &&
    typeof battle.lastSeq === "number" && typeof battle.createdAt === "string";
}

function isBattleList(value: unknown): value is Battle[] {
  return Array.isArray(value) && value.every(isBattle);
}

function isEventList(value: unknown): value is OfficialEvent[] {
  return Array.isArray(value) && value.every((event) => typeof event === "object" && event !== null && "type" in event);
}

function isIdResponse(value: unknown): value is { id: string } {
  return typeof value === "object" && value !== null && "id" in value && typeof value.id === "string";
}

function isObject(value: unknown): value is object {
  return typeof value === "object" && value !== null;
}

function isEmptyResponse(value: unknown): value is undefined {
  return value === undefined;
}

function errorMessage(reason: unknown): string {
  if (reason instanceof Error) return reason.message;
  if (typeof reason === "object" && reason !== null && "message" in reason && typeof reason.message === "string") {
    return reason.message;
  }
  return "Une erreur inattendue a empêché l’opération.";
}
