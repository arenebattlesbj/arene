import { cookies } from "next/headers";
import { PSEUDO_COOKIE } from "../lib/session";
import LogoutButton from "./LogoutButton";

export default async function RegieHeader() {
  const store = await cookies();
  const pseudo = store.get(PSEUDO_COOKIE)?.value;
  if (!pseudo) return null;
  return <header>
    <strong>{decodeURIComponent(pseudo)}</strong>
    <nav>
      <a href="/">Accueil</a>
      <a href="/batailles">Batailles</a>
      <a href="/campagnes">Campagnes</a>
      <a href="/medias">Médias</a>
      <a href="/duels">Duels</a>
    </nav>
    <LogoutButton />
  </header>;
}
