"use client";

import { KeyRound, Lock, Mail, ShieldCheck } from "lucide-react";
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
    <section className="login-card" aria-labelledby="titre-connexion">
      <img className="logo" src="/images/arene-logo.webp" alt="Arène" width={210} height={78} />
      <span className="chip-regie">Régie</span>
      <h1 id="titre-connexion" className="sr-only">Connexion à la régie</h1>
      {!challengeId
        ? <>
          <p className="intro">Réservé à l’équipe d’Arène.</p>
          <form onSubmit={submit}>
            <label>Adresse e-mail ou pseudo
              <span className="field"><Mail aria-hidden="true" /><input value={identifier} onChange={(e) => setIdentifier(e.target.value)} required autoComplete="username" /></span>
            </label>
            <label>Mot de passe
              <span className="field"><Lock aria-hidden="true" /><input type="password" value={password} onChange={(e) => setPassword(e.target.value)} required autoComplete="current-password" /></span>
            </label>
            <button className="btn-primary" disabled={busy || !identifier || !password}>{busy ? "Connexion…" : "Se connecter"}</button>
          </form>
        </>
        : <>
          <p className="intro"><ShieldCheck aria-hidden="true" width={18} height={18} style={{ display: "inline", verticalAlign: "-3px", marginRight: 6, color: "#3fbf8f" }} />Code envoyé à <b>{emailMasked}</b></p>
          <form onSubmit={verify}>
            <label>Code à 6 chiffres
              <span className="field"><KeyRound aria-hidden="true" /><input className="code-input" inputMode="numeric" autoComplete="one-time-code" pattern="[0-9]{6}" maxLength={6} value={code} onChange={(e) => setCode(e.target.value.replace(/\D/g, ""))} required autoFocus /></span>
            </label>
            <button className="btn-primary" disabled={busy || code.length !== 6}>{busy ? "Vérification…" : "Valider"}</button>
          </form>
        </>}
      {error && <p role="alert">{error}</p>}
    </section>
  </main>;
}
