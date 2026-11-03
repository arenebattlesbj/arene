"use client";

import { Clock3 } from "lucide-react";
import { useEffect, useState, type ReactNode } from "react";

/** Identifiants de couleur envoyés par le serveur (migration 017) → couleurs de la charte (D-036). */
export const CAMP_COLORS: Record<string, string> = {
  lagoon: "#35C8FF", electric_blue: "#4D8DFF", violet: "#C084FC", rose: "#FF74B8",
  turquoise: "#35D6C1", citron: "#C3E86D", jade: "#54D6A4", coral: "#FF7474",
};

export function campColor(campColorId: string | null | undefined): string | undefined {
  return (campColorId && CAMP_COLORS[campColorId]) || undefined;
}

export function PageHeader({ icon, title, subtitle, children }: { icon: ReactNode; title: string; subtitle?: string; children?: ReactNode }) {
  return <header className="page-header">
    <div className="titles">
      <span className="header-icon" aria-hidden="true">{icon}</span>
      <div><h1 className="page-title">{title}</h1>{subtitle && <p className="page-subtitle">{subtitle}</p>}</div>
    </div>
    <div className="header-actions">{children}<BeninClock /></div>
  </header>;
}

/** Heure du Bénin (UTC+1), quel que soit le fuseau de l'ordinateur. */
export function beninParts(now = new Date()) {
  const benin = new Date(now.getTime() + 60 * 60 * 1000);
  return { hours: benin.getUTCHours(), minutes: benin.getUTCMinutes(), seconds: benin.getUTCSeconds(), day: benin.toISOString().slice(0, 10) };
}

export function useNow(intervalMs = 1000): Date | null {
  const [now, setNow] = useState<Date | null>(null);
  useEffect(() => {
    setNow(new Date());
    const timer = setInterval(() => setNow(new Date()), intervalMs);
    return () => clearInterval(timer);
  }, [intervalMs]);
  return now;
}

export function BeninClock() {
  const now = useNow(1000);
  const parts = now ? beninParts(now) : null;
  return <span className="clock" aria-live="off">
    <Clock3 aria-hidden="true" />
    <span>Bénin</span>
    <strong className="tabular">{parts ? `${pad(parts.hours)}:${pad(parts.minutes)}:${pad(parts.seconds)}` : "--:--:--"}</strong>
  </span>;
}

export function CampBadge({ campName, campColorId }: { campName: string | null; campColorId: string | null }) {
  const color = campColor(campColorId);
  return <span className="camp-badge">
    <span className="camp-dot" style={{ backgroundColor: color ?? "transparent", color: color ?? "transparent" }} aria-hidden="true" />
    {campName ?? "Camp sans nom"}
  </span>;
}

const STATES: Record<string, { label: string; className: string }> = {
  scheduled: { label: "Programmé", className: "pill-programme" },
  open: { label: "Vote ouvert", className: "pill-ouvert" },
  closed: { label: "Scellé", className: "pill-scelle" },
  completed: { label: "Verdict rendu", className: "pill-termine" },
};

export function DuelState({ state }: { state: string }) {
  const known = STATES[state] ?? { label: state, className: "" };
  return <span className={`pill ${known.className}`}>{known.label}</span>;
}

export function Loading({ children }: { children: ReactNode }) {
  return <p role="status" className="loading">{children}</p>;
}

export function beninTime(iso: string): string {
  const parts = beninParts(new Date(iso));
  return `${parts.hours} h ${pad(parts.minutes)}`;
}

export function beninDayLabel(iso: string, now = new Date()): string {
  const day = beninParts(new Date(iso)).day;
  const today = beninParts(now).day;
  const tomorrow = beninParts(new Date(now.getTime() + 86_400_000)).day;
  if (day === today) return "Aujourd’hui";
  if (day === tomorrow) return "Demain";
  return new Date(`${day}T12:00:00Z`).toLocaleDateString("fr-FR", { weekday: "long", day: "numeric", month: "long", timeZone: "UTC" });
}

export function pad(value: number): string { return String(value).padStart(2, "0"); }
