"use client";

import { useEffect, useState, type FormEvent } from "react";

interface QueueItem { id: string; mediaType: "image" | "video"; durationSeconds: number | null; createdAt: string; authorPseudo: string; authorVerified: boolean; }

export default function MediaPage() {
  const [items, setItems] = useState<QueueItem[]>([]);
  const [selected, setSelected] = useState<QueueItem | null>(null);
  const [preview, setPreview] = useState<{ previewUrl: string; mediaType: string } | null>(null);
  const [reason, setReason] = useState("");
  const [showReason, setShowReason] = useState(false);
  const [message, setMessage] = useState("");
  const [error, setError] = useState("");
  const [busy, setBusy] = useState(false);

  async function load() {
    setError(""); setBusy(true);
    try { setItems((await request<{ items: QueueItem[] }>("/api/medias", "GET")).items); }
    catch (reason) { setError(errorMessage(reason)); }
    finally { setBusy(false); }
  }
  useEffect(() => { void load(); }, []);

  async function openPreview(item: QueueItem) {
    setSelected(item); setPreview(null); setShowReason(false); setReason(""); setError("");
    try { setPreview(await request(`/api/medias/${item.id}`, "GET")); }
    catch (reason) { setError(errorMessage(reason)); }
  }
  async function decide(approved: boolean, event?: FormEvent) {
    event?.preventDefault(); if (!selected) return;
    if (!approved && (reason.trim().length < 1 || reason.trim().length > 500)) { setError("Le motif doit contenir entre 1 et 500 caractères."); return; }
    setBusy(true); setError(""); setMessage("");
    try {
      await request(`/api/medias/${selected.id}`, "POST", { approved, reason: approved ? undefined : reason.trim() });
      setItems((current) => current.filter((item) => item.id !== selected.id)); setSelected(null); setPreview(null); setMessage("Décision enregistrée.");
    } catch (reason) { setError(errorMessage(reason)); }
    finally { setBusy(false); }
  }

  return <main style={{ maxWidth: 960, margin: "0 auto", padding: "32px 16px" }}>
    <h1>Vidéos et photos à approuver</h1>
    {message && <p role="status">{message}</p>}{error && <p role="alert" style={{ color: "var(--err)" }}>{error}</p>}
    {items.length === 0 && !busy && <p>Rien à approuver pour le moment.</p>}
    <ul style={{ display: "grid", gap: 12, padding: 0, listStyle: "none" }}>
      {items.map((item) => <li key={item.id} style={{ border: "1px solid var(--line)", padding: 16 }}>
        <button type="button" onClick={() => void openPreview(item)}><strong>{item.authorPseudo}</strong> — {item.mediaType === "image" ? "Photo" : "Vidéo"}</button>
        <p>{item.authorVerified ? "Créateur vérifié" : "Créateur non vérifié"} · {item.durationSeconds ? `${item.durationSeconds} s` : "Durée indisponible"}</p>
        <p>{new Date(item.createdAt).toLocaleString("fr-FR")}</p>
      </li>)}
    </ul>
    {selected && <section style={{ borderTop: "1px solid var(--line)", marginTop: 24, paddingTop: 24 }}>
      <h2>Aperçu de {selected.authorPseudo}</h2>
      {preview && (preview.mediaType === "video" ? <video controls src={preview.previewUrl} style={{ maxWidth: "100%" }} /> : <img src={preview.previewUrl} alt="Aperçu du média" style={{ maxWidth: "100%" }} />)}
      <div style={{ display: "flex", gap: 12, marginTop: 16 }}>
        <button type="button" disabled={busy} onClick={() => void decide(true)}>Approuver</button>
        <button type="button" disabled={busy} onClick={() => setShowReason(true)}>Refuser</button>
      </div>
      {showReason && <form onSubmit={(event) => void decide(false, event)} style={{ maxWidth: 520, marginTop: 16 }}>
        <label>Motif obligatoire (1 à 500 caractères)<textarea required minLength={1} maxLength={500} value={reason} onChange={(event) => setReason(event.target.value)} /></label>
        <button type="submit" disabled={busy}>Confirmer le refus</button>
      </form>}
    </section>}
  </main>;
}

async function request<T>(path: string, method: "GET" | "POST", body?: object): Promise<T> {
  const response = await fetch(path, { method, headers: body ? { "content-type": "application/json" } : undefined, body: body ? JSON.stringify(body) : undefined, cache: "no-store" });
  const payload = await response.json().catch(() => null);
  if (!response.ok) throw new Error(typeof payload?.message === "string" ? payload.message : "Opération impossible.");
  return payload as T;
}
function errorMessage(reason: unknown): string { return reason instanceof Error ? reason.message : "Une erreur inattendue est survenue."; }
