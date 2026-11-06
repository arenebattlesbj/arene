import Link from "next/link";
import { confirmDeletion, requestDeletionCode } from "../suppression-action";

export default async function AccountDeletionPage({
  searchParams,
}: {
  searchParams: Promise<{ etape?: string; erreur?: string; terminee?: string }>;
}) {
  const { etape, erreur, terminee } = await searchParams;
  return (
    <main className="page">
      <header className="brand" aria-label="Arène">
        <span className="brand-mark">A</span>
        <strong>ARÈNE</strong>
      </header>
      <section className="card">
        <p className="eyebrow">GESTION DU COMPTE</p>
        <h1>Supprimer mon compte</h1>
        {terminee ? (
          <>
            <p className="intro">Ta demande est enregistrée. Ton compte sera supprimé définitivement dans 30 jours. Tu peux changer d’avis pendant ce délai en te reconnectant à Arène.</p>
            <Link href="/" className="secure">Retour à Arène</Link>
          </>
        ) : (
          <>
            <p className="intro">Ton profil et tes contenus personnels seront supprimés. Les écritures comptables anonymisées sont conservées lorsque la loi l’exige. Ton solde de crédits restant sera perdu.</p>
            {erreur && <p className="error" role="alert">La demande n’a pas abouti. Vérifie les informations ou réessaie.</p>}
            {etape === "code" ? (
              <form action={confirmDeletion}>
                <label htmlFor="email-confirm">Adresse e-mail du compte</label>
                <input id="email-confirm" name="email" type="email" maxLength={254} required autoComplete="email" />
                <label htmlFor="code">Code reçu par e-mail</label>
                <input id="code" name="code" inputMode="numeric" pattern="[0-9]{6}" minLength={6} maxLength={6} required autoComplete="one-time-code" />
                <button type="submit">Confirmer la demande</button>
              </form>
            ) : (
              <form action={requestDeletionCode}>
                <label htmlFor="email">Adresse e-mail du compte</label>
                <input id="email" name="email" type="email" maxLength={254} required autoComplete="email" />
                <button type="submit">Recevoir un code</button>
              </form>
            )}
            <p className="secure">La suppression devient définitive après 30 jours. Pour restaurer le compte, reconnecte-toi à l’application avant la fin du délai.</p>
          </>
        )}
      </section>
      <footer>Arène · Le public décide</footer>
    </main>
  );
}
