"use client";

import { Check, CheckCircle2, Inbox, MessageSquareText, Newspaper, X } from "lucide-react";
import { useEffect, useState, type FormEvent } from "react";
import { Loading, PageHeader } from "../ui";

type Kind = "posts" | "stories" | "comments";
interface Media { mediaId: string; mediaType: "image" | "video"; variants: Record<string, string> }
interface Item {
  id: string; ownerName?: string; body?: string | null; visibility?: string; createdAt: string;
  expiresAt?: string; media?: Media[]; postId?: string;
}

const TABS: Array<[Kind, string]> = [["posts", "Publications"], ["stories", "Stories"], ["comments", "Commentaires"]];

export default function PublicationsPage() {
  const [kind, setKind] = useState<Kind>("posts");
  const [items, setItems] = useState<Item[]>([]);
  const [refusing, setRefusing] = useState<string | null>(null);
  const [reason, setReason] = useState("");
  const [working, setWorking] = useState<string | null>(null);
  const [message, setMessage] = useState("");
  const [error, setError] = useState("");
  const [busy, setBusy] = useState(true);
  const [loaded, setLoaded] = useState(false);

  async function load(target: Kind = kind) {
    setBusy(true); setError(""); setLoaded(false);
    try {
      const page = await request<{ items: Item[] }>(`/api/publications/${target}?limit=50`, "GET");
      setItems(page.items); setLoaded(true);
    } catch (reason) { setError(errorMessage(reason)); }
    finally { setBusy(false); }
  }
  useEffect(() => { void load(kind); }, [kind]);

  async function decide(item: Item, approved: boolean, event?: FormEvent) {
    event?.preventDefault();
    if (!approved && (reason.trim().length < 1 || reason.trim().length > 500)) { setError("Le motif doit contenir entre 1 et 500 caractères."); return; }
    setWorking(item.id); setError(""); setMessage("");
    try {
      await request(`/api/publications/${kind}/${item.id}`, "POST", { approved, reason: approved ? undefined : reason.trim() });
      setItems((current) => current.filter((entry) => entry.id !== item.id));
      setRefusing(null); setReason("");
      setMessage(approved ? "Contenu publié." : "Contenu refusé. L’auteur recevra le motif.");
    } catch (reason) { setError(errorMessage(reason)); }
    finally { setWorking(null); }
  }

  return <main>
    <PageHeader icon={<Newspaper />} title="Publications" subtitle="Publications, stories et commentaires attendent un regard humain avant d’être visibles.">
      {loaded && <span className="tag"><Inbox aria-hidden="true" />{items.length} en attente</span>}
    </PageHeader>

    <div className="control-grid" role="tablist" aria-label="Type de contenu">
      {TABS.map(([value, label]) => <button key={value} type="button" role="tab" aria-selected={kind === value}
        className={kind === value ? "btn-primary" : "btn-secondary"} onClick={() => { setMessage(""); setKind(value); }}>{label}</button>)}
    </div>

    {message && <p role="status" className="alert-success"><CheckCircle2 aria-hidden="true" />{message}</p>}
    {error && <p role="alert">{error} <button type="button" className="btn-secondary" onClick={() => void load()}>Réessayer</button></p>}
    {busy && <Loading>Chargement…</Loading>}
    {loaded && !busy && items.length === 0 && <div className="empty-state"><Inbox aria-hidden="true" /><p>Rien à approuver pour le moment.</p></div>}

    <ul className="media-grid">
      {items.map((item) => {
        const media = item.media?.[0];
        const url = media ? media.variants.image ?? media.variants["720p"] ?? media.variants["360p"] ?? media.variants.thumbnail : undefined;
        return <li key={item.id} className="media-card">
          {kind !== "comments" && <div className="media-thumb">
            {url ? (media?.mediaType === "video" ? <video controls preload="metadata" src={url} /> : <img src={url} alt={`Contenu de ${item.ownerName ?? "un membre"}`} />)
              : <span><MessageSquareText aria-hidden="true" /> Texte seul</span>}
            {item.media && item.media.length > 1 && <span className="kind">{item.media.length} médias</span>}
          </div>}
          <div className="media-body">
            <div>
              {item.ownerName && <div className="author">{item.ownerName}</div>}
              <div className="when">Envoyé le {new Date(item.createdAt).toLocaleString("fr-FR", { day: "numeric", month: "long", hour: "2-digit", minute: "2-digit" })}{item.visibility ? ` · ${item.visibility === "public" ? "public" : "abonnés"}` : ""}</div>
            </div>
            {item.body && <p className="break-anywhere">{item.body}</p>}
            {refusing === item.id
              ? <form onSubmit={(event) => void decide(item, false, event)} className="reason-form">
                  <label>Motif du refus (l’auteur le recevra)<textarea required minLength={1} maxLength={500} value={reason} onChange={(event) => setReason(event.target.value)} /></label>
                  <div className="media-actions">
                    <button type="button" className="btn-ghost" onClick={() => { setRefusing(null); setReason(""); }}>Annuler</button>
                    <button type="submit" className="btn-danger" disabled={working === item.id}>Confirmer le refus</button>
                  </div>
                </form>
              : <div className="media-actions">
                  <button type="button" className="btn-success" disabled={working === item.id} onClick={() => void decide(item, true)}><Check aria-hidden="true" />Publier</button>
                  <button type="button" className="btn-danger" disabled={working === item.id} onClick={() => { setRefusing(item.id); setReason(""); }}><X aria-hidden="true" />Refuser</button>
                </div>}
          </div>
        </li>;
      })}
    </ul>
  </main>;
}

async function request<T>(path: string, method: "GET" | "POST", body?: object): Promise<T> {
  const response = await fetch(path, { method, headers: body ? { "content-type": "application/json" } : undefined, body: body ? JSON.stringify(body) : undefined, cache: "no-store" });
  const payload = await response.json().catch(() => null);
  if (!response.ok) throw new Error(typeof payload?.message === "string" ? payload.message : "Opération impossible.");
  return payload as T;
}
function errorMessage(reason: unknown): string { return reason instanceof Error ? reason.message : "Une erreur inattendue est survenue."; }
