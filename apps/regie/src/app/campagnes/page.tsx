"use client";

import { Megaphone, RefreshCw } from "lucide-react";
import { PageHeader } from "../ui";
import { useEffect, useState, type FormEvent } from "react";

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
  const [campaigns, setCampaigns] = useState<Campaign[]>([]);
  const [form, setForm] = useState<CampaignForm>(EMPTY_FORM);
  const [busy, setBusy] = useState(true); const [loaded, setLoaded] = useState(false);
  const [message, setMessage] = useState("");
  const [error, setError] = useState("");

  async function loadCampaigns() {
    setBusy(true);
    setMessage("");
    setError("");
    try {
      const result = await request<{ items: Campaign[] }>("/api/campagnes", "GET", undefined, isCampaignPage);
      setCampaigns(result.items);
      setLoaded(true);
      setMessage(`${result.items.length} campagne(s) chargée(s).`);
    } catch (reason) {
      setLoaded(false);
      setError(errorMessage(reason));
    } finally {
      setBusy(false);
    }
  }

  useEffect(() => { void loadCampaigns(); }, []);

  async function createCampaign(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setBusy(true);
    setMessage("");
    setError("");
    try {
      const result = await request<Campaign>(
        "/api/campagnes",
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
    <main>
      <PageHeader icon={<Megaphone />} title="Campagnes" subtitle="Une marque présente un duel votable. Elle ne touche jamais aux voix ni au verdict.">
        <button type="button" className="btn-secondary" disabled={busy} onClick={loadCampaigns}><RefreshCw aria-hidden="true" />Charger les campagnes</button>
      </PageHeader>

      <section>
        <h2>Créer une campagne</h2>
        <form onSubmit={createCampaign} className="narrow-form">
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
          <button type="submit" disabled={busy}>
            Créer la campagne
          </button>
        </form>
      </section>

      {busy && <p role="status">Chargement des campagnes…</p>}
      {message && <p role="status">{message}</p>}
      {error && <><p role="alert">{error}</p><button type="button" onClick={() => void loadCampaigns()}>Réessayer</button></>}

      <section>
        <h2>Campagnes enregistrées</h2>
        {loaded && !busy && !error && campaigns.length === 0 ? (
          <p className="empty-state">Aucune campagne chargée.</p>
        ) : !error && campaigns.length > 0 ? (
          <ul className="record-list">
            {campaigns.map((campaign) => (
              <li key={campaign.id} className="card">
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
                    disabled={busy}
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
        ) : null}
      </section>
    </main>
  );
}



async function request<T>(
  path: string,
  method: "GET" | "POST" | "PATCH",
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
