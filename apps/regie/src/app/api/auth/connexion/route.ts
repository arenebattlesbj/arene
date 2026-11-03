import { NextRequest, NextResponse } from "next/server.js";
import { apiUrl, ensureDeviceKey, setAuthCookies, hasRegieRole, validOrigin } from "../../../../lib/session.ts";

export async function POST(request: NextRequest) {
  if (!validOrigin(request)) return jsonWithDevice(request, { message: "Origine refusée." }, 403);
  let deviceKey: string;
  let response: Response;
  try {
    const probe = NextResponse.next();
    deviceKey = ensureDeviceKey(request, probe);
    response = await fetch(apiUrl("/auth/connexion"), {
      method: "POST",
      headers: { "content-type": "application/json" },
      body: JSON.stringify({ ...(await request.json()) as object, deviceKey, platform: "web" }),
      cache: "no-store",
    });
  } catch {
    return jsonWithDevice(request, { message: "L’API Arène est momentanément indisponible." }, 502);
  }
  const data = await response.json().catch(() => null);
  if (!response.ok) return jsonWithDevice(request, { message: errorMessage(data) }, response.status);
  if (data?.requiresTwoFactor) {
    return jsonWithDevice(request, {
      requiresTwoFactor: true,
      challengeId: data.challengeId,
      emailMasked: data.emailMasked,
    }, 200);
  }
  const result = jsonWithDevice(request, { pseudo: "" }, 200);
  return await finishLogin(request, result, data);
}

async function finishLogin(request: NextRequest, result: NextResponse, tokens: { accessToken: string; refreshToken: string; expiresIn: number }) {
  let meResponse: Response;
  try {
    meResponse = await fetch(apiUrl("/moi"), { headers: { authorization: `Bearer ${tokens.accessToken}` }, cache: "no-store" });
  } catch {
    return NextResponse.json({ message: "Impossible de vérifier le compte." }, { status: 502 });
  }
  const me = await meResponse.json().catch(() => null);
  if (!meResponse.ok) return jsonWithDevice(request, { message: "Impossible de vérifier le compte." }, 401);
  if (!hasRegieRole(me.roles)) {
    await fetch(apiUrl("/auth/deconnexion"), { method: "POST", headers: { "content-type": "application/json" }, body: JSON.stringify({ refreshToken: tokens.refreshToken }), cache: "no-store" }).catch(() => undefined);
    return jsonWithDevice(request, { message: "Ce compte n’a pas accès à la régie." }, 403);
  }
  const success = jsonWithDevice(request, { pseudo: me.pseudo }, 200);
  setAuthCookies(success, tokens, me.pseudo);
  return success;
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
