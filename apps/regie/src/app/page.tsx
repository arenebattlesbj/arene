"use client";

import { ArrowRight, CalendarClock, Clapperboard, ImageUp, LayoutDashboard, Megaphone, Radio, Sparkles, Swords, Users } from "lucide-react";
import { useEffect, useState } from "react";
import { beninDayLabel, beninParts, beninTime, CampBadge, campColor, Loading, PageHeader, pad, useNow } from "./ui";

interface Camp { name: string; campName: string | null; campColorId: string | null }
interface RegieDuel { id: string; question: string; category: string; opensAt: string; votingClosesAt: string; verdictAt: string; state: string; voterCount: number; creatorA: Camp; creatorB: Camp }
interface Battle { id: string; status: string }
interface Snapshot { pendingMedia: number | null; duels: RegieDuel[] | null; liveBattles: number | null }

export default function Dashboard() {
  const [data, setData] = useState<Snapshot>({ pendingMedia: null, duels: null, liveBattles: null });
  const [error, setError] = useState("");
  const [loading, setLoading] = useState(true);
  const now = useNow(1000);

  async function load() {
    setLoading(true); setError("");
    const [media, duels, battles] = await Promise.allSettled([
      read<{ items: unknown[]; nextCursor: string | null }>("/api/medias?limit=50"),
      read<{ items: RegieDuel[] }>("/api/duels"),
      read<Battle[]>("/api/batailles"),
    ]);
    setData({
      pendingMedia: media.status === "fulfilled" ? media.value.items.length : null,
      duels: duels.status === "fulfilled" ? duels.value.items : null,
      liveBattles: battles.status === "fulfilled" ? battles.value.filter((battle) => battle.status === "LIVE").length : null,
    });
    const failed = [media, duels, battles].find((result) => result.status === "rejected");
    if (failed?.status === "rejected") setError(failed.reason instanceof Error ? failed.reason.message : "Certaines données n’ont pas pu être lues.");
    setLoading(false);
  }
  useEffect(() => { void load(); }, []);

  const today = now ? beninParts(now).day : null;
  const todayDuels = (data.duels ?? []).filter((duel) => today && beninParts(new Date(duel.opensAt)).day === today);
  const upcoming = (data.duels ?? []).filter((duel) => duel.state !== "completed").slice(0, 5);
  const votersToday = todayDuels.reduce((sum, duel) => sum + duel.voterCount, 0);

  return <main>
    <PageHeader icon={<LayoutDashboard />} title="Tableau de bord" subtitle="Tout ce qui se passe dans l’arène aujourd’hui." />

    <VerdictHero now={now} duelsToday={todayDuels.length} />

    {error && <p role="alert">{error} <button type="button" className="btn-secondary" onClick={() => void load()}>Réessayer</button></p>}

    <div className="stats">
      <Stat href="/medias" icon={<ImageUp />} accent="#f25f14" value={data.pendingMedia} suffix={data.pendingMedia === 50 ? "+" : ""} label="Médias à approuver" loading={loading} />
      <Stat href="/duels" icon={<Swords />} accent="#35c8ff" value={data.duels ? todayDuels.length : null} label="Duels aujourd’hui" loading={loading} />
      <Stat href="/duels" icon={<Users />} accent="#3fbf8f" value={data.duels ? votersToday : null} label="Votants aujourd’hui" loading={loading} />
      <Stat href="/batailles" icon={<Radio />} accent="#ff5a4e" value={data.liveBattles} label="Grands directs en cours" loading={loading} />
    </div>

    <div className="dash-cols">
      <section className="panel" aria-labelledby="prochains">
        <div className="panel-head"><div className="t"><CalendarClock aria-hidden="true" /><h2 id="prochains">Prochains duels</h2></div><a href="/duels" className="count">Tout voir →</a></div>
        {loading && <Loading>Chargement des duels…</Loading>}
        {!loading && data.duels && upcoming.length === 0 && <div className="empty-state"><Swords aria-hidden="true" /><p>Aucun duel programmé.</p><a href="/duels#nouveau-duel"><button type="button" className="btn-primary">Créer un duel</button></a></div>}
        {upcoming.length > 0 && <ul className="mini-duels">
          {upcoming.map((duel) => <li key={duel.id} className="mini-duel" style={{ borderLeft: `3px solid ${campColor(duel.creatorA.campColorId) ?? "#173352"}` }}>
            <span className="heure">{beninTime(duel.opensAt)}</span>
            <div className="q"><b>{duel.question}</b><div className="camp-list"><CampBadge campName={duel.creatorA.campName} campColorId={duel.creatorA.campColorId} /><CampBadge campName={duel.creatorB.campName} campColorId={duel.creatorB.campColorId} /></div></div>
            <span className="tag">{beninDayLabel(duel.opensAt, now ?? new Date())} · {duel.voterCount} votant{duel.voterCount > 1 ? "s" : ""}</span>
          </li>)}
        </ul>}
      </section>

      <section className="panel" aria-labelledby="raccourcis">
        <div className="panel-head"><div className="t"><Sparkles aria-hidden="true" /><h2 id="raccourcis">Raccourcis</h2></div></div>
        <div className="actions">
          <Action href="/duels#nouveau-duel" icon={<Swords />} title="Programmer un duel" text="Deux créateurs, une question, verdict à 21 h." />
          <Action href="/medias" icon={<ImageUp />} title="Approuver les médias" text="Rien n’est publié sans un regard humain." />
          <Action href="/batailles" icon={<Clapperboard />} title="Piloter un grand direct" text="Manches, moments et incidents." />
          <Action href="/campagnes" icon={<Megaphone />} title="Gérer les campagnes" text="« Présenté par » un partenaire." />
        </div>
      </section>
    </div>
  </main>;
}

function VerdictHero({ now, duelsToday }: { now: Date | null; duelsToday: number }) {
  const parts = now ? beninParts(now) : null;
  const secondsLeft = parts ? Math.max(0, 21 * 3600 - (parts.hours * 3600 + parts.minutes * 60 + parts.seconds)) : null;
  const passed = secondsLeft === 0;
  return <section className="hero" aria-label="L’Heure du Verdict">
    <div>
      <span className="eyebrow"><Sparkles aria-hidden="true" />Chaque soir · heure du Bénin</span>
      <h2>L’Heure du Verdict</h2>
      <p>{passed ? "Les verdicts du jour sont révélés. Rendez-vous demain à 21 h." : `${duelsToday} duel${duelsToday > 1 ? "s" : ""} révélé${duelsToday > 1 ? "s" : ""} à la même seconde sur tous les écrans, à 21 h.`}</p>
      {!passed && <div className="countdown" aria-label="Temps avant le verdict">
        <div><strong>{secondsLeft === null ? "--" : pad(Math.floor(secondsLeft / 3600))}</strong><span>heures</span></div>
        <div><strong>{secondsLeft === null ? "--" : pad(Math.floor((secondsLeft % 3600) / 60))}</strong><span>minutes</span></div>
        <div><strong>{secondsLeft === null ? "--" : pad(secondsLeft % 60)}</strong><span>secondes</span></div>
      </div>}
    </div>
    <img className="trophy" src="/images/coupe-verdict.webp" alt="" width={210} height={210} />
  </section>;
}

function Stat({ href, icon, accent, value, suffix = "", label, loading }: { href: string; icon: React.ReactNode; accent: string; value: number | null; suffix?: string; label: string; loading: boolean }) {
  return <a href={href} className="stat" style={{ ["--accent" as string]: accent }}>
    <span className="ico" aria-hidden="true">{icon}</span>
    <strong>{loading ? "…" : value === null ? "—" : `${value}${suffix}`}</strong>
    <span>{label}</span>
  </a>;
}

function Action({ href, icon, title, text }: { href: string; icon: React.ReactNode; title: string; text: string }) {
  return <a href={href} className="action"><span className="ico" aria-hidden="true">{icon}</span><div><b>{title}</b><span>{text}</span></div><ArrowRight aria-hidden="true" /></a>;
}

async function read<T>(path: string): Promise<T> {
  const response = await fetch(path, { cache: "no-store" });
  const payload = await response.json().catch(() => null);
  if (!response.ok) throw new Error(typeof payload?.message === "string" ? payload.message : "Lecture impossible.");
  return payload as T;
}
