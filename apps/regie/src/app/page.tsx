import { events } from "@arene/contracts";

const official = Object.values(events).filter((spec) => spec.official).length;

export default function Home() {
  return (
    <main style={{ maxWidth: 720, margin: "0 auto", padding: "48px 16px" }}>
      <h1>Régie Arène</h1>
      <p style={{ color: "var(--muted)" }}>
        En construction. La régie pilotera les batailles en direct à travers le serveur ({official} événements officiels
        connus du contrat).
      </p>
      <p>
        <a href="/batailles">Piloter les grands directs</a>
      </p>
      <p>
        <a href="/campagnes">Gérer les campagnes sponsorisées</a>
      </p>
    </main>
  );
}
