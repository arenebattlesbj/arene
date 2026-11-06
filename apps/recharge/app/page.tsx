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
          <input type="hidden" name="idempotencyKey" value={randomUUID()} />
          <fieldset className="packs">
            <legend>Choisis ton pack</legend>
            {[
              { id: "credits-500", amount: "500" },
              { id: "credits-1000", amount: "1 000" },
              { id: "credits-2000", amount: "2 000" },
              { id: "credits-5000", amount: "5 000" },
            ].map(({ id, amount }) => (
              <label className="pack" key={id}>
                <input type="radio" name="packId" value={id} defaultChecked={id === "credits-1000"} />
                <span>
                  <strong>{amount} crédits</strong>
                  <span>1 crédit = 1 FCFA</span>
                </span>
                <strong>{amount} FCFA</strong>
              </label>
            ))}
          </fieldset>
          <p className="limit">La limite de recharge du jour est réglée dans ton portefeuille Arène.</p>
          <button type="submit">Continuer avec Mobile Money</button>
        </form>
        <p className="secure">Paiement traité par FedaPay. Tes crédits sont ajoutés après confirmation du paiement.</p>
      </section>
      <footer>Arène · Le public décide</footer>
    </main>
  );
}
