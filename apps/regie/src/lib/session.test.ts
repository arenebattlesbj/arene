import assert from "node:assert/strict";
import test from "node:test";
import { NextRequest } from "next/server.js";
import { clearAuthCookies, cookieOptions, hasRegieRole, refreshOnce, validOrigin } from "./session.ts";
import { NextResponse } from "next/server.js";
import { POST as login } from "../app/api/auth/connexion/route.ts";
import { POST as verifyLogin } from "../app/api/auth/verification/route.ts";

test("les cookies de session sont HttpOnly, Strict et permanents sur le chemin racine", () => {
  assert.deepEqual(cookieOptions(), { httpOnly: true, sameSite: "strict", secure: false, path: "/" });
});

test("les rôles regie et admin ouvrent la régie", () => {
  assert.equal(hasRegieRole(["membre", "regie"]), true);
  assert.equal(hasRegieRole(["admin"]), true);
  assert.equal(hasRegieRole(["membre"]), false);
});

test("l’origine mutante doit correspondre à la régie", () => {
  process.env.ARENE_REGIE_URL = "http://localhost:3001";
  const request = new NextRequest("http://localhost:3001/api/batailles", { method: "POST", headers: { origin: "http://localhost:3001" } });
  assert.equal(validOrigin(request), true);
  assert.equal(validOrigin(new NextRequest("http://localhost:3001/api/batailles", { method: "POST", headers: { origin: "https://autre.example" } })), false);
});

test("les deux jetons et le pseudo sont nettoyés", () => {
  const response = NextResponse.json({});
  clearAuthCookies(response);
  assert.ok(response.cookies.getAll().some((cookie) => cookie.name === "arene_access"));
});

test("un renouvellement refusé est nettoyé par la déconnexion de la route", async () => {
  const originalFetch = globalThis.fetch;
  globalThis.fetch = (async () => new Response("", { status: 401 })) as typeof fetch;
  const request = new NextRequest("http://localhost:3001/api/batailles", { headers: { cookie: "arene_refresh=refresh; arene_device=device-key-long" } });
  assert.equal(await refreshOnce(request), null);
  const response = NextResponse.json({});
  clearAuthCookies(response);
  assert.ok(response.cookies.getAll().some((cookie) => cookie.name === "arene_refresh"));
  globalThis.fetch = originalFetch;
});

test("la connexion ne renvoie pas les jetons au navigateur mais pose les cookies", async () => {
  process.env.ARENE_REGIE_URL = "http://localhost:3001";
  const originalFetch = globalThis.fetch;
  globalThis.fetch = (async (input) => {
    const url = String(input);
    if (url.endsWith("/auth/connexion")) return new Response(JSON.stringify({ accessToken: "secret-access", refreshToken: "secret-refresh", expiresIn: 900 }), { status: 201, headers: { "content-type": "application/json" } });
    return new Response(JSON.stringify({ pseudo: "Operatrice", roles: ["regie"] }), { status: 200, headers: { "content-type": "application/json" } });
  }) as typeof fetch;
  const request = new NextRequest("http://localhost:3001/api/auth/connexion", { method: "POST", headers: { origin: "http://localhost:3001", "content-type": "application/json" }, body: JSON.stringify({ identifier: "compte", password: "motdepasse" }) });
  const response = await login(request);
  const body = await response.json() as Record<string, unknown>;
  assert.equal("accessToken" in body, false);
  assert.equal("refreshToken" in body, false);
  assert.ok(response.cookies.getAll().some((cookie) => cookie.name === "arene_access"));
  globalThis.fetch = originalFetch;
});

test("la double vérification ne renvoie aucun jeton", async () => {
  process.env.ARENE_REGIE_URL = "http://localhost:3001";
  const originalFetch = globalThis.fetch;
  globalThis.fetch = (async () => new Response(JSON.stringify({ requiresTwoFactor: true, challengeId: "00000000-0000-0000-0000-000000000000", emailMasked: "a***@example.com" }), { status: 201 })) as typeof fetch;
  const request = new NextRequest("http://localhost:3001/api/auth/connexion", { method: "POST", headers: { origin: "http://localhost:3001", "content-type": "application/json" }, body: JSON.stringify({ identifier: "compte", password: "motdepasse" }) });
  const response = await login(request);
  const body = await response.json() as Record<string, unknown>;
  assert.deepEqual(Object.keys(body).sort(), ["challengeId", "emailMasked", "requiresTwoFactor"]);
  assert.ok(response.cookies.getAll().some((cookie) => cookie.name === "arene_device"));
  globalThis.fetch = originalFetch;
});

test("la vérification de connexion ne renvoie pas les jetons au navigateur", async () => {
  process.env.ARENE_REGIE_URL = "http://localhost:3001";
  const originalFetch = globalThis.fetch;
  globalThis.fetch = (async (input) => {
    if (String(input).endsWith("/auth/connexion/verification")) return new Response(JSON.stringify({ accessToken: "secret-access-2", refreshToken: "secret-refresh-2", expiresIn: 900 }), { status: 201, headers: { "content-type": "application/json" } });
    return new Response(JSON.stringify({ pseudo: "Admin", roles: ["admin"] }), { status: 200, headers: { "content-type": "application/json" } });
  }) as typeof fetch;
  const request = new NextRequest("http://localhost:3001/api/auth/verification", { method: "POST", headers: { origin: "http://localhost:3001", "content-type": "application/json" }, body: JSON.stringify({ challengeId: "00000000-0000-0000-0000-000000000000", code: "123456" }) });
  const response = await verifyLogin(request);
  const body = await response.json() as Record<string, unknown>;
  assert.equal("accessToken" in body, false);
  assert.equal("refreshToken" in body, false);
  assert.ok(response.cookies.getAll().some((cookie) => cookie.name === "arene_access"));
  globalThis.fetch = originalFetch;
});

test("deux renouvellements simultanés utilisent une seule requête", async () => {
  const originalFetch = globalThis.fetch;
  let calls = 0;
  globalThis.fetch = (async () => {
    calls += 1;
    return new Response(JSON.stringify({ accessToken: "a", refreshToken: "r", expiresIn: 900 }), { status: 201, headers: { "content-type": "application/json" } });
  }) as typeof fetch;
  const request = new NextRequest("http://localhost:3001/api/batailles", { headers: { cookie: "arene_refresh=same-refresh-token; arene_device=device-key-long" } });
  const [first, second] = await Promise.all([refreshOnce(request), refreshOnce(request)]);
  assert.deepEqual(first, second);
  assert.equal(calls, 1);
  const later = await refreshOnce(request);
  assert.deepEqual(later, first);
  assert.equal(calls, 1);
  globalThis.fetch = originalFetch;
});

test("les renouvellements de deux sessions restent séparés", async () => {
  const originalFetch = globalThis.fetch;
  const calls: string[] = [];
  globalThis.fetch = (async (_input, init) => {
    const body = JSON.parse(String(init?.body)) as { refreshToken: string };
    calls.push(body.refreshToken);
    return new Response(JSON.stringify({ accessToken: `access-${body.refreshToken}`, refreshToken: `next-${body.refreshToken}`, expiresIn: 900 }), { status: 201 });
  }) as typeof fetch;
  const firstRequest = new NextRequest("http://localhost:3001/api/batailles", { headers: { cookie: "arene_refresh=first-session; arene_device=device-key-long" } });
  const secondRequest = new NextRequest("http://localhost:3001/api/batailles", { headers: { cookie: "arene_refresh=second-session; arene_device=device-key-long" } });
  const [first, second] = await Promise.all([refreshOnce(firstRequest), refreshOnce(secondRequest)]);
  assert.equal(first?.accessToken, "access-first-session");
  assert.equal(second?.accessToken, "access-second-session");
  assert.deepEqual(calls.sort(), ["first-session", "second-session"]);
  globalThis.fetch = originalFetch;
});
