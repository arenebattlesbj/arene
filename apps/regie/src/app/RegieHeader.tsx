"use client";

import { BadgeCheck, CalendarDays, Clapperboard, Images, LayoutDashboard, LogOut, Megaphone, Newspaper, Swords } from "lucide-react";
import { usePathname } from "next/navigation";
import type { ComponentType, SVGProps } from "react";

type Icon = ComponentType<SVGProps<SVGSVGElement>>;
const groups: Array<{ label: string; links: Array<[string, string, Icon]> }> = [
  { label: "Pilotage", links: [["/", "Tableau de bord", LayoutDashboard], ["/duels", "Duels", Swords], ["/batailles", "Grands directs", Clapperboard], ["/saisons", "Saisons", CalendarDays]] },
  { label: "Contenus", links: [["/medias", "Médias à approuver", Images], ["/publications", "Publications", Newspaper], ["/campagnes", "Campagnes", Megaphone]] },
  { label: "Créateurs", links: [["/demandes-createur", "Demandes créateur", BadgeCheck], ["/defis-acceptes", "Défis acceptés", CalendarDays]] },
];

async function logout() {
  await fetch("/api/auth/deconnexion", { method: "POST" }).catch(() => undefined);
  window.location.assign("/connexion");
}

export default function RegieHeader({ pseudo }: { pseudo?: string }) {
  const pathname = usePathname();
  if (!pseudo || pathname === "/connexion") return null;
  const isActive = (href: string) => (href === "/" ? pathname === "/" : pathname.startsWith(href));
  const navigation = groups.map((group) => <div key={group.label}>
    <div className="nav-label">{group.label}</div>
    {group.links.map(([href, label, Icon]) => (
      <a key={href} href={href} className="nav-link" data-active={isActive(href)} aria-current={isActive(href) ? "page" : undefined}>
        <Icon aria-hidden="true" />{label}
      </a>
    ))}
  </div>);
  const footer = <div className="sidebar-footer">
    <span className="avatar" aria-hidden="true">{pseudo.slice(0, 1).toUpperCase()}</span>
    <div className="who"><strong>{pseudo}</strong><span>Équipe Arène</span></div>
    <button type="button" className="icon-btn" onClick={() => void logout()} aria-label="Se déconnecter" title="Se déconnecter"><LogOut aria-hidden="true" /></button>
  </div>;
  return <>
    <aside className="sidebar" aria-label="Navigation de la régie">
      <a href="/" className="sidebar-logo" aria-label="Arène, tableau de bord">
        <img src="/images/arene-logo.webp" alt="Arène" width={148} height={55} />
        <span className="chip-regie">Régie</span>
      </a>
      <nav>{navigation}</nav>
      {footer}
    </aside>
    <details className="mobile-menu">
      <summary><img src="/images/arene-logo.webp" alt="Arène" width={104} height={39} /><span className="chip-regie">Régie</span></summary>
      <nav>{navigation}{footer}</nav>
    </details>
  </>;
}
