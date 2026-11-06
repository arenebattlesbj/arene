"use server";

import { redirect } from "next/navigation";

export async function beginRecharge(formData: FormData): Promise<never> {
  const apiUrl = process.env.ARENE_API_URL;
  const target = formData.get("target");
  const packId = formData.get("packId");
  const idempotencyKey = formData.get("idempotencyKey");
  if (
    !apiUrl ||
    typeof target !== "string" ||
    typeof packId !== "string" ||
    typeof idempotencyKey !== "string" ||
    !/^[\w-]{8,128}$/u.test(idempotencyKey)
  ) {
    redirect("/?erreur=1");
  }

  let response: Response;
  try {
    response = await fetch(new URL("/wallet/recharges/fedapay", apiUrl), {
      method: "POST",
      headers: {
        "content-type": "application/json",
        "idempotency-key": idempotencyKey,
      },
      body: JSON.stringify({ target, packId, idempotencyKey }),
      cache: "no-store",
    });
  } catch {
    redirect("/?erreur=1");
  }
  if (!response.ok) redirect("/?erreur=1");
  const body: unknown = await response.json();
  if (
    typeof body !== "object" ||
    body === null ||
    !("paymentUrl" in body) ||
    typeof body.paymentUrl !== "string"
  ) {
    redirect("/?erreur=1");
  }
  let paymentUrl: URL;
  try {
    paymentUrl = new URL(body.paymentUrl);
  } catch {
    redirect("/?erreur=1");
  }
  if (paymentUrl.protocol !== "https:" || !paymentUrl.hostname.endsWith(".fedapay.com")) {
    redirect("/?erreur=1");
  }
  redirect(paymentUrl.toString());
}
