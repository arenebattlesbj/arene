import { cookies } from "next/headers.js";
import { NextRequest, NextResponse } from "next/server.js";
import { createHash, randomBytes } from "node:crypto";

export const ACCESS_COOKIE = "arene_access";
export const REFRESH_COOKIE = "arene_refresh";
export const DEVICE_COOKIE = "arene_device";
export const PSEUDO_COOKIE = "arene_pseudo";

export interface AuthTokens {
  accessToken: string;
  refreshToken: string;
  expiresIn: number;
}

export function cookieOptions(httpOnly = true) {
  return {
    httpOnly,
    sameSite: "strict" as const,
    secure: process.env.NODE_ENV === "production",
    path: "/",
  };
}

export function newDeviceKey(): string {
  return randomBytes(32).toString("base64url");
}

export async function getDeviceKey(): Promise<string> {
  const store = await cookies();
  const existing = store.get(DEVICE_COOKIE)?.value;
  if (existing && /^[\w-]{8,200}$/u.test(existing)) return existing;
  throw new Error("Clé d’appareil absente. Renouvelez la réponse de connexion.");
}

export function ensureDeviceKey(request: NextRequest, response: NextResponse): string {
  const existing = request.cookies.get(DEVICE_COOKIE)?.value;
  if (existing && /^[\w-]{8,200}$/u.test(existing)) return existing;
  const key = newDeviceKey();
  response.cookies.set(DEVICE_COOKIE, key, cookieOptions());
  return key;
}

export function setAuthCookies(response: NextResponse, tokens: AuthTokens, pseudo: string): void {
  setTokenCookies(response, tokens);
  response.cookies.set(PSEUDO_COOKIE, encodeURIComponent(pseudo), cookieOptions());
}

export function setTokenCookies(response: NextResponse, tokens: AuthTokens): void {
  response.cookies.set(ACCESS_COOKIE, tokens.accessToken, cookieOptions());
  response.cookies.set(REFRESH_COOKIE, tokens.refreshToken, cookieOptions());
}

export function clearAuthCookies(response: NextResponse): void {
  response.cookies.delete(ACCESS_COOKIE);
  response.cookies.delete(REFRESH_COOKIE);
  response.cookies.delete(PSEUDO_COOKIE);
}

export function hasRegieRole(roles: unknown): boolean {
  return Array.isArray(roles) && roles.some((role) => role === "regie" || role === "admin");
}

export function validOrigin(request: NextRequest): boolean {
  if (!["POST", "PATCH", "DELETE"].includes(request.method)) return true;
  const origin = request.headers.get("origin");
  if (!origin) return false;
  const expected = new URL(process.env.ARENE_REGIE_URL ?? `http://localhost:${process.env.PORT ?? 3001}`).origin;
  return origin === expected;
}

const refreshResults = new Map<string, Promise<AuthTokens | null>>();

export async function refreshOnce(request: NextRequest): Promise<AuthTokens | null> {
  const refreshToken = request.cookies.get(REFRESH_COOKIE)?.value;
  if (!refreshToken) return null;
  const key = createHash("sha256").update(refreshToken).digest("hex");
  const cached = refreshResults.get(key);
  if (cached) return cached;

  const promise = refreshTokens(request);
  refreshResults.set(key, promise);
  void promise.then(() => {
    const cleanupTimer = setTimeout(() => {
      if (refreshResults.get(key) === promise) refreshResults.delete(key);
    }, 30_000);
    cleanupTimer.unref();
  });
  return promise;
}

async function refreshTokens(request: NextRequest): Promise<AuthTokens | null> {
  const refreshToken = request.cookies.get(REFRESH_COOKIE)?.value;
  const deviceKey = request.cookies.get(DEVICE_COOKIE)?.value;
  if (!refreshToken || !deviceKey) return null;
  try {
    const response = await fetch(apiUrl("/auth/renouveler"), {
      method: "POST",
      headers: { "content-type": "application/json" },
      body: JSON.stringify({ refreshToken, deviceKey }),
      cache: "no-store",
    });
    if (!response.ok) return null;
    const tokens = await response.json() as AuthTokens;
    return isAuthTokens(tokens) ? tokens : null;
  } catch {
    return null;
  }
}

export function apiUrl(path: string): URL {
  return new URL(path, process.env.ARENE_API_URL ?? "http://localhost:3000");
}

export async function forwardAuthorized(request: NextRequest, path: string, query?: string) {
  if (!validOrigin(request)) return { response: NextResponse.json({ message: "Origine refusée." }, { status: 403 }), tokens: null };
  let accessToken = request.cookies.get(ACCESS_COOKIE)?.value;
  if (!accessToken) return { response: NextResponse.json({ message: "Session requise." }, { status: 401 }), tokens: null };
  let response = await fetchApi(path, query, request, accessToken);
  let tokens: AuthTokens | null = null;
  if (response.status === 401) {
    tokens = await refreshOnce(request);
    if (!tokens) return { response: NextResponse.json({ message: "Session expirée." }, { status: 401 }), tokens: null };
    response = await fetchApi(path, query, request, tokens.accessToken);
  }
  return { response: copyResponse(response), tokens };
}

async function fetchApi(path: string, query: string | undefined, request: NextRequest, accessToken: string): Promise<Response> {
  const url = apiUrl(path);
  if (query) url.search = query;
  const headers = new Headers();
  headers.set("authorization", `Bearer ${accessToken}`);
  const idempotencyKey = request.headers.get("idempotency-key");
  if (idempotencyKey) headers.set("idempotency-key", idempotencyKey);
  if (!["GET", "HEAD"].includes(request.method)) headers.set("content-type", "application/json");
  try {
    return await fetch(url, {
      method: request.method,
      headers,
      body: ["GET", "HEAD"].includes(request.method) ? undefined : await request.text(),
      cache: "no-store",
    });
  } catch {
    return new Response(JSON.stringify({ message: "L’API Arène est momentanément indisponible." }), { status: 502, headers: { "content-type": "application/json" } });
  }
}

function copyResponse(response: Response): NextResponse {
  const headers = new Headers();
  const contentType = response.headers.get("content-type");
  if (contentType) headers.set("content-type", contentType);
  return new NextResponse(response.body, { status: response.status, headers });
}

function isAuthTokens(value: AuthTokens): boolean {
  return typeof value?.accessToken === "string" && typeof value?.refreshToken === "string" && typeof value?.expiresIn === "number";
}
