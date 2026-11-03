import { events } from "@arene/contracts";

const official = Object.values(events).filter((spec) => spec.official).length;

export default function Home() {
  return (
    <main>
      <h1 className="page-title">Régie Arène</h1>
      <p className="page-subtitle">Pilotage de l’arène · {official} événements officiels connus du serveur.</p>
      <div className="media-grid">
        <a className="card block" href="/batailles"><strong>Grands directs</strong><p>Manches, moments, incidents et verdicts.</p></a>
        <a className="card block" href="/duels"><strong>Duels</strong><p>Programmer les prochains duels.</p></a>
        <a className="card block" href="/medias"><strong>Médias</strong><p>Approuver les vidéos et photos.</p></a>
        <a className="card block" href="/campagnes"><strong>Campagnes</strong><p>Gérer les partenaires et la diffusion.</p></a>
      </div>
    </main>
  );
}
