"use client";

import { usePathname } from "next/navigation";
import LogoutButton from "./LogoutButton";

const links = [
  ["/", "Accueil"], ["/batailles", "Grands directs"], ["/duels", "Duels"],
  ["/medias", "Médias"], ["/campagnes", "Campagnes"],
] as const;

export default function RegieHeader({ pseudo }: { pseudo?: string }) {
  const pathname = usePathname();
  if (!pseudo) return null;
  const navigation = links.map(([href, label]) => (
    <a key={href} href={href} data-active={pathname === href}>{label}</a>
  ));
  return <>
    <aside className="sidebar">
      <div className="brand">ARÈNE <span>· Régie</span></div>
      <nav>{navigation}</nav>
      <div className="sidebar-footer"><strong>{pseudo}</strong><LogoutButton /></div>
    </aside>
    <details className="mobile-menu">
      <summary>ARÈNE · Régie</summary>
      <nav>{navigation}<strong>{pseudo}</strong><LogoutButton /></nav>
    </details>
  </>;
}
