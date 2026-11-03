"use client";

import { BadgeCheck, Check, CheckCircle2, Film, Image as ImageIcon, ImageUp, Inbox, X } from "lucide-react";
import { useEffect, useState, type FormEvent } from "react";
import { Loading, PageHeader } from "../ui";

interface QueueItem { id: string; mediaType: "image" | "video"; durationSeconds: number | null; createdAt: string; authorPseudo: string; authorVerified: boolean; }
interface Preview { previewUrl: string; mediaType: string }

export default function MediaPage() {
  const [items, setItems] = useState<QueueItem[]>([]);
  const [previews, setPreviews] = useState<Record<string, Preview | "erreur">>({});
  const [refusing, setRefusing] = useState<string | null>(null);
  const [reason, setReason] = useState("");
  const [working, setWorking] = useState<string | null>(null);
  const [message, setMessage] = useState("");
  const [error, setError] = useState("");
  const [busy, setBusy] = useState(true);
  const [loaded, setLoaded] = useState(false);

  async function load() {
    setError(""); setBusy(true);
    try {
      const page = await request<{ items: QueueItem[] }>("/api/medias?limit=50", "GET");
      setItems(page.items); setLoaded(true);
      // Les aperçus sont des liens signés de courte durée : on les demande au chargement de la file.
      for (const item of page.items) {
        void request<Preview>(`/api/medias/${item.id}`, "GET")
          .then((preview) => setPreviews((current) => ({ ...current, [item.id]: preview })))
          .catch(() => setPreviews((current) => ({ ...current, [item.id]: "erreur" })));
      }
    } catch (reason) { setLoaded(false); setError(errorMessage(reason)); }
    finally { setBusy(false); }
  }
  useEffect(() => { void load(); }, []);

  async function decide(item: QueueItem, approved: boolean, event?: FormEvent) {
    event?.preventDefault();
    if (!approved && (reason.trim().length < 1 || reason.trim().length > 500)) { setError("Le motif doit contenir entre 1 et 500 caractères."); return; }
    setWorking(item.id); setError(""); setMessage("");
    try {
      await request(`/api/medias/${item.id}`, "POST", { approved, reason: approved ? undefined : reason.trim() });
      setItems((current) => current.filter((entry) => entry.id !== item.id));
      setRefusing(null); setReason("");
      setMessage(approved ? `${kindLabel(item)} de ${item.authorPseudo} approuvée.` : `${kindLabel(item)} de ${item.authorPseudo} refusée. Le créateur recevra le motif.`);
    } catch (reason) { setError(errorMessage(reason)); }
    finally { setWorking(null); }
  }

  return <main>
    <PageHeader icon={<ImageUp />} title="Médias à approuver" subtitle="Rien n’est publié sans un regard humain : jamais le physique d’une personne, jamais de politique." >
      {loaded && <span className="tag"><Inbox aria-hidden="true" />{items.length} en attente</span>}
    </PageHeader>

    {message && <p role="status" className="alert-success"><CheckCircle2 aria-hidden="true" />{message}</p>}
    {error && <p role="alert">{error} <button type="button" className="btn-secondary" onClick={() => void load()}>Réessayer</button></p>}
    {busy && <Loading>Chargement de la file…</Loading>}
    {loaded && !busy && !error && items.length === 0 && <div className="empty-state"><Inbox aria-hidden="true" /><p>Rien à approuver pour le moment.</p></div>}

    <ul className="media-grid">
      {items.map((item) => {
        const preview = previews[item.id];
        return <li key={item.id} className="media-card">
          <div className="media-thumb">
            {preview && preview !== "erreur" && (preview.mediaType === "video"
              ? <video controls preload="metadata" src={preview.previewUrl} />
              : <img src={preview.previewUrl} alt={`${kindLabel(item)} envoyée par ${item.authorPseudo}`} />)}
            {preview === "erreur" && <span>Aperçu indisponible</span>}
            {!preview && <span className="loading">Aperçu…</span>}
            <span className="kind">{item.mediaType === "video" ? <Film aria-hidden="true" /> : <ImageIcon aria-hidden="true" />}{item.mediaType === "video" ? `Vidéo${item.durationSeconds ? ` · ${Math.round(item.durationSeconds)} s` : ""}` : "Photo"}</span>
          </div>
          <div className="media-body">
            <div>
              <div className="author">{item.authorPseudo}{item.authorVerified && <BadgeCheck aria-label="Créateur vérifié" />}</div>
              <div className="when">Envoyée le {new Date(item.createdAt).toLocaleString("fr-FR", { day: "numeric", month: "long", hour: "2-digit", minute: "2-digit" })}</div>
            </div>
            {refusing === item.id
              ? <form onSubmit={(event) => void decide(item, false, event)} className="reason-form">
                  <label>Motif du refus (le créateur le recevra)<textarea required minLength={1} maxLength={500} value={reason} onChange={(event) => setReason(event.target.value)} placeholder="Exemple : on ne compare jamais le physique d’une personne." /></label>
                  <div className="media-actions">
                    <button type="button" className="btn-ghost" onClick={() => { setRefusing(null); setReason(""); }}>Annuler</button>
                    <button type="submit" className="btn-danger" disabled={working === item.id}>Confirmer le refus</button>
                  </div>
                </form>
              : <div className="media-actions">
                  <button type="button" className="btn-success" disabled={working === item.id} onClick={() => void decide(item, true)}><Check aria-hidden="true" />Approuver</button>
                  <button type="button" className="btn-danger" disabled={working === item.id} onClick={() => { setRefusing(item.id); setReason(""); }}><X aria-hidden="true" />Refuser</button>
                </div>}
          </div>
        </li>;
      })}
    </ul>
  </main>;
}

function kindLabel(item: QueueItem): string { return item.mediaType === "video" ? "Vidéo" : "Photo"; }

async function request<T>(path: string, method: "GET" | "POST", body?: object): Promise<T> {
  const response = await fetch(path, { method, headers: body ? { "content-type": "application/json" } : undefined, body: body ? JSON.stringify(body) : undefined, cache: "no-store" });
  const payload = await response.json().catch(() => null);
  if (!response.ok) throw new Error(typeof payload?.message === "string" ? payload.message : "Opération impossible.");
  return payload as T;
}
function errorMessage(reason: unknown): string { return reason instanceof Error ? reason.message : "Une erreur inattendue est survenue."; }
