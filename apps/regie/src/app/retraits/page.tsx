import { cookies } from "next/headers.js";
import { Banknote, CheckCircle2 } from "lucide-react";
import { ACCESS_COOKIE, apiUrl } from "../../lib/session";
import { PageHeader } from "../ui";
import { recordCreatorIncome, transitionWithdrawal } from "./actions";

interface Withdrawal {
  id: string;
  creatorName: string;
  amountFcfa: number;
  mobileNumber: string;
  status: "requested" | "validated";
  createdAt: string;
}

export default async function WithdrawalsPage({
  searchParams,
}: {
  searchParams: Promise<{ erreur?: string; succes?: string }>;
}) {
  const { erreur, succes } = await searchParams;
  const accessToken = (await cookies()).get(ACCESS_COOKIE)?.value;
  let withdrawals: Withdrawal[] = [];
  let loadError = !accessToken;
  if (accessToken) {
    try {
      const response = await fetch(apiUrl("/regie/wallet/withdrawals"), {
        headers: { authorization: `Bearer ${accessToken}` },
        cache: "no-store",
      });
      if (response.ok) withdrawals = await response.json() as Withdrawal[];
      else loadError = true;
    } catch {
      loadError = true;
    }
  }

  return (
    <main>
      <PageHeader
        icon={<Banknote aria-hidden="true" />}
        title="Revenus créateurs"
        subtitle="Enregistre les cachets et prix de saison, puis valide les versements Mobile Money."
      />
      {erreur && <p className="notice error" role="alert">L’action n’a pas abouti. Vérifie les informations et réessaie.</p>}
      {succes && <p className="notice success" role="status">L’action a été enregistrée.</p>}

      <section>
        <h2>Enregistrer un cachet ou un prix</h2>
        <p>Les montants sont des revenus Arène distincts des crédits et des cadeaux.</p>
        <form action={recordCreatorIncome} className="narrow-form">
          <label>
            Identifiant du créateur vérifié
            <input name="creatorId" required maxLength={36} />
          </label>
          <label>
            Origine
            <select name="operation" defaultValue="battle_cachet">
              <option value="battle_cachet">Cachet de bataille</option>
              <option value="season_prize">Prix de saison</option>
            </select>
          </label>
          <label>
            Montant en FCFA
            <input name="amountFcfa" type="number" min={1} step={1} required />
          </label>
          <label>
            Identifiant de la bataille ou de la saison
            <input name="referenceId" required maxLength={36} />
          </label>
          <button className="btn-primary" type="submit">Enregistrer le revenu</button>
        </form>
      </section>

      <section>
        <div className="panel-head">
          <div className="t"><CheckCircle2 aria-hidden="true" /><h2>Retraits à traiter</h2></div>
          <span className="count">{withdrawals.length} en cours</span>
        </div>
        {loadError ? (
          <p role="alert">La file des retraits n’a pas pu être chargée. Vérifie ta session et réessaie.</p>
        ) : withdrawals.length === 0 ? (
          <p>Aucun retrait en attente.</p>
        ) : (
          <div className="table-wrap">
            <table>
              <thead>
                <tr><th>Créateur</th><th>Montant</th><th>Mobile Money</th><th>État</th><th>Actions</th></tr>
              </thead>
              <tbody>
                {withdrawals.map((withdrawal) => (
                  <tr key={withdrawal.id}>
                    <td>{withdrawal.creatorName}</td>
                    <td>{withdrawal.amountFcfa.toLocaleString("fr-FR")} FCFA</td>
                    <td>{withdrawal.mobileNumber}</td>
                    <td>{withdrawal.status === "requested" ? "À valider" : "Validé · paiement manuel à effectuer"}</td>
                    <td>
                      <div className="actions">
                        {withdrawal.status === "requested" && (
                          <WithdrawalAction id={withdrawal.id} status="validated" label="Valider" />
                        )}
                        {withdrawal.status === "validated" && (
                          <WithdrawalAction id={withdrawal.id} status="paid" label="Marquer payé" />
                        )}
                        <WithdrawalAction id={withdrawal.id} status="rejected" label="Refuser" />
                      </div>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </section>
    </main>
  );
}

function WithdrawalAction({
  id,
  status,
  label,
}: {
  id: string;
  status: "validated" | "paid" | "rejected";
  label: string;
}) {
  return (
    <form action={transitionWithdrawal}>
      <input type="hidden" name="id" value={id} />
      <input type="hidden" name="status" value={status} />
      <button className={status === "rejected" ? "btn-secondary" : "btn-primary"} type="submit">{label}</button>
    </form>
  );
}
