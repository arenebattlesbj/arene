"use client";

import { FormEvent, useState } from "react";

export default function LoginPage() {
  const [identifier, setIdentifier] = useState("");
  const [password, setPassword] = useState("");
  const [challengeId, setChallengeId] = useState("");
  const [emailMasked, setEmailMasked] = useState("");
  const [code, setCode] = useState("");
  const [error, setError] = useState("");
  const [busy, setBusy] = useState(false);

  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault(); setBusy(true); setError("");
    try {
      const response = await fetch("/api/auth/connexion", { method: "POST", headers: { "content-type": "application/json" }, body: JSON.stringify({ identifier, password }) });
      const data = await response.json();
      if (!response.ok) throw new Error(data.message ?? "Connexion impossible.");
      if (data.requiresTwoFactor) { setChallengeId(data.challengeId); setEmailMasked(data.emailMasked); return; }
      window.location.assign("/");
    } catch (reason) { setError(reason instanceof Error ? reason.message : "Connexion impossible."); }
    finally { setBusy(false); }
  }

  async function verify(event: FormEvent<HTMLFormElement>) {
    event.preventDefault(); setBusy(true); setError("");
    try {
      const response = await fetch("/api/auth/verification", { method: "POST", headers: { "content-type": "application/json" }, body: JSON.stringify({ challengeId, code }) });
      const data = await response.json();
      if (!response.ok) throw new Error(data.message ?? "Code refusé.");
      window.location.assign("/");
    } catch (reason) { setError(reason instanceof Error ? reason.message : "Code refusé."); }
    finally { setBusy(false); }
  }

  return <main className="login-page">
    <section className="login-card">
      <h1>ARÈNE</h1>
      <p className="page-subtitle text-center">Connexion à la régie</p>
    {!challengeId ? <form onSubmit={submit}>
      <label>Identifiant<input value={identifier} onChange={(e) => setIdentifier(e.target.value)} required autoComplete="username" /></label>
      <label>Mot de passe<input type="password" value={password} onChange={(e) => setPassword(e.target.value)} required autoComplete="current-password" /></label>
      <button className="btn-primary" disabled={busy || !identifier || !password}>{busy ? "Connexion…" : "Se connecter"}</button>
    </form> : <form onSubmit={verify}>
      <p>Code envoyé à {emailMasked}.</p>
      <label>Code de vérification<input inputMode="numeric" autoComplete="one-time-code" pattern="[0-9]{6}" maxLength={6} value={code} onChange={(e) => setCode(e.target.value.replace(/\D/g, ""))} required /></label>
      <button className="btn-primary" disabled={busy || code.length !== 6}>{busy ? "Vérification…" : "Valider"}</button>
    </form>}
    {error && <p role="alert">{error}</p>}
    </section>
  </main>;
}
