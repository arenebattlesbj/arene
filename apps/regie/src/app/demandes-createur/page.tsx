"use client";

import { BadgeCheck, Check, CheckCircle2, Image as ImageIcon, Inbox, RefreshCw, X } from "lucide-react";
import { useEffect, useState, type FormEvent } from "react";
import { Loading, PageHeader } from "../ui";

interface CreatorApplication {
  id: string;
  creatorName: string;
  category: string;
  mediaId: string;
  status: "pending";
  reason: string | null;
  createdAt: string;
  accountName: string;
  mediaType: "image" | "video" | null;
  mediaUrl: string | null;
}

export default function CreatorApplicationsPage() {
  const [items, setItems] = useState<CreatorApplication[]>([]);
  const [refusingId, setRefusingId] = useState<string | null>(null);
  const [reason, setReason] = useState("");
  const [workingId, setWorkingId] = useState<string | null>(null);
  const [busy, setBusy] = useState(true);
  const [loaded, setLoaded] = useState(false);
  const [message, setMessage] = useState("");
  const [error, setError] = useState("");

  async function load() {
    setBusy(true);
    setError("");
    try {
      const result = await request<unknown>("/api/creator-applications?limit=50", "GET");
      if (!isApplicationPage(result)) throw new Error("La liste des demandes ne correspond pas au contrat attendu.");
      setItems(result.items);
      setLoaded(true);
    } catch (cause) {
      setLoaded(false);
      setError(errorMessage(cause));
    } finally {
      setBusy(false);
    }
  }

  useEffect(() => { void load(); }, []);

  async function decide(application: CreatorApplication, decision: "accept" | "reject", event?: FormEvent) {
    event?.preventDefault();
    const trimmedReason = reason.trim();
    if (decision === "reject" && (trimmedReason.length < 1 || trimmedReason.length > 500)) {
      setError("Le motif doit contenir entre 1 et 500 caractères.");
      return;
    }

    setWorkingId(application.id);
    setError("");
    setMessage("");
    try {
      await request<unknown>(
        `/api/creator-applications/${encodeURIComponent(application.id)}/decision`,
        "POST",
        decision === "reject" ? { decision, reason: trimmedReason } : { decision },
        crypto.randomUUID(),
      );
      setItems((current) => current.filter((item) => item.id !== application.id));
      setRefusingId(null);
      setReason("");
      setMessage(decision === "accept"
        ? `Demande acceptée pour ${application.creatorName}. Le serveur a créé son profil vérifié et sa tribu.`
        : `Demande refusée pour ${application.creatorName}. Le motif sera transmis au créateur.`);
    } catch (cause) {
      setError(errorMessage(cause));
    } finally {
      setWorkingId(null);
    }
  }

  return <main>
    <PageHeader icon={<BadgeCheck />} title="Demandes créateur" subtitle="Examine les présentations avant de vérifier un nouveau créateur.">
      {loaded && <span className="tag"><Inbox aria-hidden="true" />{items.length} en attente</span>}
      <button type="button" className="btn-secondary" disabled={busy} onClick={() => void load()}><RefreshCw aria-hidden="true" />Actualiser</button>
    </PageHeader>

    {message && <p role="status" className="alert-success"><CheckCircle2 aria-hidden="true" />{message}</p>}
    {error && <p role="alert">{error} <button type="button" className="btn-secondary" disabled={busy} onClick={() => void load()}>Réessayer</button></p>}
    {busy && !loaded && <Loading>Chargement des demandes…</Loading>}
    {loaded && !busy && !error && items.length === 0 && <div className="empty-state"><Inbox aria-hidden="true" /><p>Aucune demande en attente.</p></div>}

    <ul className="media-grid">
      {items.map((application) => <li key={application.id} className="media-card">
        <div className="media-thumb">
          {application.mediaUrl
            ? <a className="application-preview-link" href={application.mediaUrl} target="_blank" rel="noreferrer">
                <img
                  src={application.mediaUrl}
                  alt={application.mediaType === "video"
                    ? `Aperçu de la vidéo de présentation de ${application.creatorName}`
                    : `Photo de présentation de ${application.creatorName}`}
                />
              </a>
            : <span>Aperçu indisponible</span>}
          <span className="kind"><ImageIcon aria-hidden="true" />{application.mediaType === "video" ? "Vidéo de présentation" : "Présentation"}</span>
        </div>
        <div className="media-body">
          <div>
            <div className="author">{application.creatorName}<span className="pill">En attente</span></div>
            <p className="when">Compte : {application.accountName} · Catégorie : {application.category}</p>
            <p className="when">Envoyée le {formatBeninDate(application.createdAt)}</p>
            {application.mediaType === "video" && <p className="when">L’aperçu est une image fixe de la vidéo.</p>}
          </div>
          {refusingId === application.id
            ? <form className="reason-form" onSubmit={(event) => void decide(application, "reject", event)}>
                <label>
                  Motif du refus (transmis au créateur)
                  <textarea
                    required
                    minLength={1}
                    maxLength={500}
                    value={reason}
                    onChange={(event) => setReason(event.target.value)}
                    placeholder="Explique brièvement la raison du refus."
                  />
                </label>
                <div className="media-actions">
                  <button type="button" className="btn-ghost" disabled={workingId === application.id} onClick={() => { setRefusingId(null); setReason(""); }}>Annuler</button>
                  <button type="submit" className="btn-danger" disabled={workingId === application.id}>Confirmer le refus</button>
                </div>
              </form>
            : <div className="media-actions">
                <button type="button" className="btn-success" disabled={workingId === application.id} onClick={() => void decide(application, "accept")}><Check aria-hidden="true" />Accepter</button>
                <button type="button" className="btn-danger" disabled={workingId === application.id} onClick={() => { setRefusingId(application.id); setReason(""); }}><X aria-hidden="true" />Refuser</button>
              </div>}
        </div>
      </li>)}
    </ul>
  </main>;
}

function isApplicationPage(value: unknown): value is { items: CreatorApplication[] } {
  if (!isRecord(value) || !Array.isArray(value.items)) return false;
  return value.items.every((item) =>
    isRecord(item) &&
    typeof item.id === "string" &&
    typeof item.creatorName === "string" &&
    typeof item.category === "string" &&
    typeof item.mediaId === "string" &&
    item.status === "pending" &&
    (item.reason === null || typeof item.reason === "string") &&
    typeof item.createdAt === "string" &&
    typeof item.accountName === "string" &&
    (item.mediaType === null || item.mediaType === "image" || item.mediaType === "video") &&
    (item.mediaUrl === null || typeof item.mediaUrl === "string")
  );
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
