import { randomUUID } from "node:crypto";
import { beginRecharge } from "./recharge-action";

export default async function RechargePage({
  searchParams,
}: {
  searchParams: Promise<{ erreur?: string }>;
}) {
  const { erreur } = await searchParams;
  return (
    <main className="page">
      <header className="brand" aria-label="Arène">
        <span className="brand-mark">A</span>
        <strong>ARÈNE</strong>
      </header>
      <section className="card">
        <p className="eyebrow">PORTEFEUILLE ARÈNE</p>
        <h1>Recharge tes crédits</h1>
        <p className="intro">Choisis un compte Arène et confirme ton paiement Mobile Money.</p>
        {erreur && <p className="error" role="alert">La recharge n’a pas pu être lancée. Vérifie les informations et réessaie.</p>}
        <form action={beginRecharge}>
          <label htmlFor="target">E-mail, pseudo ou numéro du compte Arène</label>
          <input id="target" name="target" minLength={3} maxLength={128} required autoComplete="username" placeholder="ex. awa@gmail.com, AwaDanse ou 01 97 00 00 00" />
          <input type="hidden" name="packId" value="credits-1000" />
          <input type="hidden" name="idempotencyKey" value={randomUUID()} />
          <div className="pack">
            <div>
              <strong>1 000 crédits</strong>
              <span>1 crédit = 1 FCFA</span>
            </div>
            <strong>1 000 FCFA</strong>
          </div>
          <p className="limit">La limite de recharge du jour est réglée dans ton portefeuille Arène.</p>
          <button type="submit">Continuer avec Mobile Money</button>
        </form>
        <p className="secure">Paiement traité par FedaPay. Tes crédits sont ajoutés après confirmation du paiement.</p>
      </section>
      <footer>Arène · Le public décide</footer>
    </main>
  );
}
