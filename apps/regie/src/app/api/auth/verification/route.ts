import { NextRequest, NextResponse } from "next/server.js";
import { apiUrl, setAuthCookies, hasRegieRole, validOrigin, ensureDeviceKey } from "../../../../lib/session.ts";

export async function POST(request: NextRequest) {
  if (!validOrigin(request)) return jsonWithDevice(request, { message: "Origine refusée." }, 403);
  let response: Response;
  try {
    response = await fetch(apiUrl("/auth/connexion/verification"), {
      method: "POST",
      headers: { "content-type": "application/json" },
      body: JSON.stringify(await request.json()),
      cache: "no-store",
    });
  } catch {
    return jsonWithDevice(request, { message: "L’API Arène est momentanément indisponible." }, 502);
  }
  const tokens = await response.json().catch(() => null);
  if (!response.ok) return jsonWithDevice(request, { message: errorMessage(tokens) }, response.status);
  const meResponse = await fetch(apiUrl("/moi"), { headers: { authorization: `Bearer ${tokens.accessToken}` }, cache: "no-store" }).catch(() => null);
  const me = meResponse ? await meResponse.json().catch(() => null) : null;
  if (!meResponse?.ok || !me) return jsonWithDevice(request, { message: "Impossible de vérifier le compte." }, 401);
  if (!hasRegieRole(me.roles)) {
    await fetch(apiUrl("/auth/deconnexion"), { method: "POST", headers: { "content-type": "application/json" }, body: JSON.stringify({ refreshToken: tokens.refreshToken }), cache: "no-store" }).catch(() => undefined);
    return jsonWithDevice(request, { message: "Ce compte n’a pas accès à la régie." }, 403);
  }
  const result = jsonWithDevice(request, { pseudo: me.pseudo }, 200);
  setAuthCookies(result, tokens, me.pseudo);
  return result;
}

function jsonWithDevice(request: NextRequest, body: unknown, status: number): NextResponse {
  const response = NextResponse.json(body, { status });
  ensureDeviceKey(request, response);
  return response;
}

function errorMessage(data: unknown): string {
  if (!data || typeof data !== "object" || !("message" in data)) return "Connexion impossible.";
  const message = data.message;
  return typeof message === "string" ? message : "Connexion impossible.";
}
