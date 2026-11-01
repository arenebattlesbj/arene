"use client";

import { useState, type FormEvent } from "react";

type BattleStatus = "SCHEDULED" | "PREPARATION" | "LIVE" | "ENDED" | "INTERRUPTED" | string;
type OfficialEvent = { type: string; [key: string]: unknown };

interface Battle {
  id: string;
  creatorAId: string;
  creatorBId: string;
  status: BattleStatus;
  lastSeq: number;
  createdAt: string;
}

interface BattleForm {
  creatorA: string;
  creatorB: string;
  finalTierMinSupporters: string;
}

const INITIAL_FORM: BattleForm = { creatorA: "", creatorB: "", finalTierMinSupporters: "10" };

export default function BattlesPage() {
  const [token, setToken] = useState("");
  const [battles, setBattles] = useState<Battle[]>([]);
  const [events, setEvents] = useState<Record<string, OfficialEvent[]>>({});
  const [form, setForm] = useState<BattleForm>(INITIAL_FORM);
  const [busy, setBusy] = useState(false);
  const [message, setMessage] = useState("");
  const [error, setError] = useState("");

  async function loadBattles() {
    setBusy(true);
    setError("");
    setMessage("");
    try {
      const loaded = await request<Battle[]>("/api/batailles", token, "GET", undefined, isBattleList);
      setBattles(loaded);
      const logs = await Promise.all(loaded.map(async (battle) => {
        const log = await request<OfficialEvent[]>(
          `/api/batailles/${battle.id}/events?after=${Math.max(0, battle.lastSeq - 100)}`,
          token,
          "GET",
          undefined,
          isEventList,
        );
        return [battle.id, log] as const;
      }));
      setEvents(Object.fromEntries(logs));
      setMessage(`${loaded.length} bataille(s) chargée(s).`);
    } catch (reason) {
      setError(errorMessage(reason));
    } finally {
      setBusy(false);
    }
  }

  async function createBattle(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setBusy(true);
    setError("");
    setMessage("");
    try {
      await request<{ id: string }>(
        "/api/batailles",
        token,
        "POST",
        {
          creatorA: form.creatorA,
          creatorB: form.creatorB,
          specialEvent: false,
          finalTierMinSupporters: Number(form.finalTierMinSupporters),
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
        await request(`/api/verdicts/battles/${battle.id}/truth`, token, "POST", undefined, isObject);
      } else {
        await request(
          `/api/batailles/${battle.id}/${action}`,
          token,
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
    <main style={{ maxWidth: 920, margin: "0 auto", padding: "32px 16px" }}>
      <a href="/">← Retour à la régie</a>
      <h1>Régie des grands directs</h1>
      <p style={{ color: "var(--muted)" }}>
        Les transitions, l’ouverture des votes et leur fermeture sont décidées par le serveur. Aucun décompte de voix
        n’est affiché avant le verdict.
      </p>

      <label style={{ display: "grid", gap: 6, maxWidth: 520 }}>
        Jeton de régie
        <input
          type="password"
          autoComplete="off"
          value={token}
          onChange={(event) => setToken(event.target.value)}
          placeholder="Jeton d’accès de l’équipe"
        />
      </label>
      <button type="button" disabled={busy || !token.trim()} onClick={loadBattles}>
        Actualiser les batailles
      </button>

      <section>
        <h2>Créer une bataille ordinaire</h2>
        <form onSubmit={createBattle} style={{ display: "grid", gap: 12, maxWidth: 520 }}>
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
          <button type="submit" disabled={busy || !token.trim()}>Créer</button>
        </form>
      </section>

      {message && <p role="status">{message}</p>}
      {error && <p role="alert" style={{ color: "var(--err)" }}>{error}</p>}

      <section>
        <h2>Batailles</h2>
        {battles.length === 0 ? <p style={{ color: "var(--muted)" }}>Aucune bataille chargée.</p> : (
          <ul style={{ display: "grid", gap: 16, padding: 0, listStyle: "none" }}>
            {battles.map((battle) => (
              <li key={battle.id} style={{ border: "1px solid var(--line)", borderRadius: 8, padding: 16 }}>
                <strong>{battle.creatorAId} contre {battle.creatorBId}</strong>
                <p>État : {battle.status} · Événement officiel n° {battle.lastSeq}</p>
                <p style={{ overflowWrap: "anywhere" }}>Bataille : {battle.id}</p>
                <BattleControls
                  battle={battle}
                  events={events[battle.id] ?? []}
                  busy={busy || !token.trim()}
                  run={(action, body) => command(battle, action, body)}
                />
              </li>
            ))}
          </ul>
        )}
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
    <div style={{ display: "flex", flexWrap: "wrap", gap: 8 }}>
      {battle.status === "SCHEDULED" && <button disabled={busy} onClick={() => run("preparation")}>Préparer</button>}
      {battle.status === "PREPARATION" && <button disabled={busy} onClick={() => run("start")}>Démarrer le direct</button>}
      {battle.status === "LIVE" && (
        <>
          {(lastType === "BATTLE_STATUS_CHANGED" || lastType === "ROUND_REPLAYED" ||
            (lastType === "ROUND_REVEALED" && !isDecided)) &&
            <button disabled={busy} onClick={() => run("rounds")}>Ouvrir la manche suivante</button>}
          {lastType === "ROUND_STARTED" &&
            <button disabled={busy} onClick={() => run("performances", { side: "A" })}>Passage A</button>}
          {lastType === "PERFORMANCE_STARTED" && lastPerformanceSide === "A" &&
            <button disabled={busy} onClick={() => run("performances", { side: "B" })}>Passage B</button>}
          {lastType === "PERFORMANCE_STARTED" && lastPerformanceSide === "B" &&
            <button disabled={busy} onClick={() => run("vote/open")}>Ouvrir les votes</button>}
          {lastType === "VOTE_OPENED" &&
            <p>Vote ouvert ; fermeture automatique par l’horloge du serveur.</p>}
          {lastType === "VOTE_CLOSED" &&
            <button disabled={busy} onClick={() => run("reveal")}>Révéler la manche</button>}
          {lastType === "ROUND_REVEALED" && Number(round) >= 3 && isDecided &&
            <button disabled={busy} onClick={() => run("truth")}>Déclencher le verdict</button>}
          {lastMoment === "TRUTH" && <button disabled={busy} onClick={() => run("end")}>Terminer le direct</button>}
          <button disabled={busy || !["PERFORMANCE_STARTED", "VOTE_OPENED", "ROUND_PAUSED"].includes(String(lastType))}
            onClick={() => run("pause", { reason: "Incident signalé par la régie" })}>Mettre en pause</button>
          {lastType === "ROUND_PAUSED" && <button disabled={busy} onClick={() => run("resume")}>Reprendre</button>}
          {lastType === "ROUND_PAUSED" && <button disabled={busy} onClick={() => run("replay")}>Rejouer la manche</button>}
          <button disabled={busy} onClick={() => run("moments", { moment: "CREATORS_ENTRANCE" })}>Entrée des créateurs</button>
          <button disabled={busy} onClick={() => run("moments", { moment: "FINAL_COUNTDOWN" })}>Compte à rebours final</button>
        </>
      )}
      {lastType === "VOTE_OPENED" &&
        <p>Manche {String(round)} · résultats cachés jusqu’à la révélation.</p>}
    </div>
  );
}

async function request<T>(
  path: string,
  token: string,
  method: "GET" | "POST",
  body: object | undefined,
  isExpected: (value: unknown) => value is T,
): Promise<T> {
  const response = await fetch(path, {
    method,
    headers: {
      authorization: `Bearer ${token}`,
      ...(body ? { "content-type": "application/json" } : {}),
    },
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
