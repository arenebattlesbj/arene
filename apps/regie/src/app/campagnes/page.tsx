"use client";

import { useState, type FormEvent } from "react";

type CampaignStatus = "planned" | "active" | "paused" | "ended";

interface Campaign {
  id: string;
  brandName: string;
  duelId: string;
  startsAt: string;
  endsAt: string;
  status: CampaignStatus;
  createdAt: string;
  updatedAt: string;
}

interface CampaignForm {
  brandName: string;
  duelId: string;
  startsAt: string;
  endsAt: string;
}

const EMPTY_FORM: CampaignForm = { brandName: "", duelId: "", startsAt: "", endsAt: "" };
const STATUS_LABELS: Record<CampaignStatus, string> = {
  planned: "Programmée",
  active: "Active",
  paused: "En pause",
  ended: "Terminée",
};

export default function CampaignsPage() {
  const [token, setToken] = useState("");
  const [campaigns, setCampaigns] = useState<Campaign[]>([]);
  const [form, setForm] = useState<CampaignForm>(EMPTY_FORM);
  const [busy, setBusy] = useState(false);
  const [message, setMessage] = useState("");
  const [error, setError] = useState("");

  async function loadCampaigns() {
    setBusy(true);
    setMessage("");
    setError("");
    try {
      const result = await request<{ items: Campaign[] }>("/api/campagnes", token, "GET", undefined, isCampaignPage);
      setCampaigns(result.items);
      setMessage(`${result.items.length} campagne(s) chargée(s).`);
    } catch (reason) {
      setError(errorMessage(reason));
    } finally {
      setBusy(false);
    }
  }

  async function createCampaign(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setBusy(true);
    setMessage("");
    setError("");
    try {
      const result = await request<Campaign>(
        "/api/campagnes",
        token,
        "POST",
        {
          brandName: form.brandName,
          duelId: form.duelId,
          startsAt: new Date(form.startsAt).toISOString(),
          endsAt: new Date(form.endsAt).toISOString(),
        },
        isCampaign,
      );
      setCampaigns((current) => [result, ...current]);
      setForm(EMPTY_FORM);
      setMessage("Campagne créée en état « Programmée ».");
    } catch (reason) {
      setError(errorMessage(reason));
    } finally {
      setBusy(false);
    }
  }

  async function changeStatus(id: string, status: CampaignStatus) {
    setBusy(true);
    setMessage("");
    setError("");
    try {
      const result = await request<Campaign>(
        "/api/campagnes",
        token,
        "PATCH",
        { id, status },
        isCampaign,
      );
      setCampaigns((current) => current.map((campaign) => campaign.id === id ? result : campaign));
      setMessage("État de la campagne mis à jour.");
    } catch (reason) {
      setError(errorMessage(reason));
    } finally {
      setBusy(false);
    }
  }

  return (
    <main style={{ maxWidth: 860, margin: "0 auto", padding: "32px 16px" }}>
      <a href="/">← Retour à la régie</a>
      <h1>Campagnes sponsorisées</h1>
      <p style={{ color: "var(--muted)" }}>
        Une campagne présente un duel votable. Elle ne modifie ni les voix ni le verdict.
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
      <button type="button" disabled={busy || !token.trim()} onClick={loadCampaigns}>
        Charger les campagnes
      </button>

      <section>
        <h2>Créer une campagne</h2>
        <form onSubmit={createCampaign} style={{ display: "grid", gap: 12, maxWidth: 520 }}>
          <label>
            Marque
            <input
              required
              maxLength={100}
              value={form.brandName}
              onChange={(event) => setForm({ ...form, brandName: event.target.value })}
            />
          </label>
          <label>
            Identifiant du duel
            <input
              required
              value={form.duelId}
              onChange={(event) => setForm({ ...form, duelId: event.target.value })}
              placeholder="UUID du duel publié"
            />
          </label>
          <label>
            Début de diffusion
            <input
              required
              type="datetime-local"
              value={form.startsAt}
              onChange={(event) => setForm({ ...form, startsAt: event.target.value })}
            />
          </label>
          <label>
            Fin de diffusion
            <input
              required
              type="datetime-local"
              value={form.endsAt}
              onChange={(event) => setForm({ ...form, endsAt: event.target.value })}
            />
          </label>
          <button type="submit" disabled={busy || !token.trim()}>
            Créer la campagne
          </button>
        </form>
      </section>

      {message && <p role="status">{message}</p>}
      {error && <p role="alert" style={{ color: "var(--err)" }}>{error}</p>}

      <section>
        <h2>Campagnes enregistrées</h2>
        {campaigns.length === 0 ? (
          <p style={{ color: "var(--muted)" }}>Aucune campagne chargée.</p>
        ) : (
          <ul style={{ display: "grid", gap: 16, padding: 0, listStyle: "none" }}>
            {campaigns.map((campaign) => (
              <li key={campaign.id} style={{ border: "1px solid var(--line)", borderRadius: 8, padding: 16 }}>
                <strong>{campaign.brandName}</strong>
                <p>Duel : {campaign.duelId}</p>
                <p>
                  Du {new Date(campaign.startsAt).toLocaleString("fr-FR")} au{" "}
                  {new Date(campaign.endsAt).toLocaleString("fr-FR")}
                </p>
                <label>
                  État{" "}
                  <select
                    value={campaign.status}
                    disabled={busy || !token.trim()}
                    onChange={(event) => {
                      if (isCampaignStatus(event.target.value)) {
                        void changeStatus(campaign.id, event.target.value);
                      }
                    }}
                  >
                    {Object.entries(STATUS_LABELS).map(([value, label]) => (
                      <option key={value} value={value}>{label}</option>
                    ))}
                  </select>
                </label>
              </li>
            ))}
          </ul>
        )}
      </section>
    </main>
  );
}



async function request<T>(
  path: string,
  token: string,
  method: "GET" | "POST" | "PATCH",
  body: object | undefined,
  isExpected: (value: unknown) => value is T,
): Promise<T> {
  const response = await fetch(path, {
    method,
    headers: {
      authorization: `Bearer ${token.trim()}`,
      ...(body ? { "content-type": "application/json" } : {}),
    },
    body: body ? JSON.stringify(body) : undefined,
    cache: "no-store",
  });
  let payload: unknown;
  try {
    payload = await response.json();
  } catch {
    throw new Error("La réponse de l’API n’est pas lisible.");
  }
  if (!response.ok) throw new Error(errorMessage(payload));
  if (!isExpected(payload)) throw new Error("La réponse de l’API ne correspond pas au contrat attendu.");
  return payload;
}

function isCampaign(value: unknown): value is Campaign {
  if (typeof value !== "object" || value === null) return false;
  const campaign = value as Record<string, unknown>;
  return (
    typeof campaign.id === "string" &&
    typeof campaign.brandName === "string" &&
    typeof campaign.duelId === "string" &&
    typeof campaign.startsAt === "string" &&
    typeof campaign.endsAt === "string" &&
    typeof campaign.createdAt === "string" &&
    typeof campaign.updatedAt === "string" &&
    isCampaignStatus(campaign.status)
  );
}

function isCampaignStatus(value: unknown): value is CampaignStatus {
  return value === "planned" || value === "active" || value === "paused" || value === "ended";
}

function isCampaignPage(value: unknown): value is { items: Campaign[] } {
  if (typeof value !== "object" || value === null || !("items" in value) || !Array.isArray(value.items)) {
    return false;
  }
  return value.items.every(isCampaign);
}

function errorMessage(reason: unknown): string {
  if (reason instanceof Error) return reason.message;
  if (typeof reason === "object" && reason !== null && "message" in reason && typeof reason.message === "string") {
    return reason.message;
  }
  return "Une erreur inattendue a empêché l’opération.";
}
