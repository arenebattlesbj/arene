"use server";

import { redirect } from "next/navigation";

export async function requestDeletionCode(formData: FormData): Promise<never> {
  const email = formData.get("email");
  if (typeof email !== "string" || !email.includes("@") || email.length > 254) {
    redirect("/supprimer-mon-compte?erreur=1");
  }
  const result = await callApi("/auth/suppression-web/code", { email });
  if (!result) redirect("/supprimer-mon-compte?erreur=1");
  redirect("/supprimer-mon-compte?etape=code");
}

export async function confirmDeletion(formData: FormData): Promise<never> {
  const email = formData.get("email");
  const code = formData.get("code");
  if (
    typeof email !== "string" ||
    !email.includes("@") ||
    email.length > 254 ||
    typeof code !== "string" ||
    !/^\d{6}$/u.test(code)
  ) {
    redirect("/supprimer-mon-compte?etape=code&erreur=1");
  }
  const result = await callApi("/auth/suppression-web/confirmation", { email, code });
  if (!result) redirect("/supprimer-mon-compte?etape=code&erreur=1");
  redirect("/supprimer-mon-compte?terminee=1");
}

async function callApi(path: string, body: Record<string, string>): Promise<boolean> {
  const apiUrl = process.env.ARENE_API_URL;
  if (!apiUrl) return false;
  let response: Response;
  try {
    response = await fetch(new URL(path, apiUrl), {
      method: "POST",
      headers: { "content-type": "application/json" },
      body: JSON.stringify(body),
      cache: "no-store",
    });
  } catch {
    return false;
  }
  return response.ok;
}
