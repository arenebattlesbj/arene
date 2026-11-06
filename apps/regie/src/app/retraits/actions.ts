"use server";

import { cookies } from "next/headers.js";
import { redirect } from "next/navigation.js";
import { ACCESS_COOKIE, apiUrl } from "../../lib/session";

export async function recordCreatorIncome(formData: FormData): Promise<never> {
  const creatorId = formString(formData, "creatorId");
  const operation = formString(formData, "operation");
  const amountFcfa = formString(formData, "amountFcfa");
  const referenceId = formString(formData, "referenceId");
  if (!creatorId || !["battle_cachet", "season_prize"].includes(operation) || !amountFcfa || !referenceId) {
    redirect("/retraits?erreur=revenu");
  }
  const response = await authorizedPost("/regie/wallet/incomes", {
    creatorId,
    operation,
    amountFcfa: Number(amountFcfa),
    referenceId,
  }, `income-${operation}-${referenceId}`);
  redirect(response.ok ? "/retraits?succes=revenu" : "/retraits?erreur=revenu");
}

export async function transitionWithdrawal(formData: FormData): Promise<never> {
  const id = formString(formData, "id");
  const status = formString(formData, "status");
  const action = {
    validated: "valider",
    paid: "payer",
    rejected: "refuser",
  }[status];
  if (!id || !action || !/^[\da-f-]{36}$/iu.test(id)) redirect("/retraits?erreur=retrait");
  const response = await authorizedPost(
    `/regie/wallet/withdrawals/${id}/${action}`,
    undefined,
    `withdrawal-${id}-${status}`,
  );
  redirect(response.ok ? "/retraits?succes=retrait" : "/retraits?erreur=retrait");
}

async function authorizedPost(
  path: string,
  body?: object,
  idempotencyKey?: string,
): Promise<Response> {
  const accessToken = (await cookies()).get(ACCESS_COOKIE)?.value;
  if (!accessToken) redirect("/connexion");
  try {
    return await fetch(apiUrl(path), {
      method: "POST",
      headers: {
        authorization: `Bearer ${accessToken}`,
        ...(idempotencyKey ? { "idempotency-key": idempotencyKey } : {}),
        ...(body ? { "content-type": "application/json" } : {}),
      },
      ...(body ? { body: JSON.stringify(body) } : {}),
      cache: "no-store",
    });
  } catch {
    redirect("/retraits?erreur=api");
  }
}

function formString(formData: FormData, key: string): string {
  const value = formData.get(key);
  return typeof value === "string" ? value.trim() : "";
}
