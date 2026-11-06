import "reflect-metadata";
import assert from "node:assert/strict";
import { test } from "node:test";
import { ServiceUnavailableException, UnauthorizedException, type ExecutionContext } from "@nestjs/common";
import { Reflector } from "@nestjs/core";
import { Test } from "@nestjs/testing";
import { CLOCK } from "../clock.ts";
import { CONFIG, loadConfig } from "../config.ts";
import { InMemoryRateLimitStore, RATE_LIMIT_STORE } from "../rate-limit.ts";
import { AuthGuard, OptionalAuth } from "./auth.guards.ts";
import { AuthRepository, type AuthUser, type EmailCodePurpose } from "./auth.repository.ts";
import { AuthService, type AuthenticatedIdentity } from "./auth.service.ts";
import { IDENTITY_VERIFIER } from "./identity-verifier.ts";
import { MAILER, type Mailer } from "./mailer.ts";
import {
  hasAccountCapacity,
  hasValidVerificationCode,
  isDisposableEmail,
  isValidDeviceKey,
  isValidEmail,
  isValidPassword,
  isValidPhone,
  isValidPseudo,
  normalizeEmail,
  normalizePhone,
} from "./auth.ts";

test("l'adresse e-mail est normalisée et vérifiée", () => {
  assert.equal(normalizeEmail("  Afi@Example.com "), "afi@example.com");
  assert.equal(isValidEmail("a@example.bj"), true);
  assert.equal(isValidEmail("sans-arobase"), false);
  assert.equal(isValidEmail("a@b"), false);
});

test("les mots de passe et pseudos respectent les formats prévus", () => {
  assert.equal(isValidPassword("12345678"), true);
  assert.equal(isValidPassword("court"), false);
  assert.equal(isValidPseudo("Afi_2026"), true);
  assert.equal(isValidPseudo("ab"), false);
  assert.equal(isValidPseudo("pseudo!"), false);
});

test("les domaines jetables sont refusés sans distinguer les majuscules", () => {
  assert.equal(isDisposableEmail("test@YOPMAIL.COM"), true);
  assert.equal(isDisposableEmail("test@example.com"), false);
});

test("un code exige six chiffres, une expiration future et moins de cinq essais", () => {
  const now = new Date("2026-10-30T10:00:00Z");
  assert.equal(hasValidVerificationCode("123456", "123456", new Date(now.getTime() + 1), 4, now), true);
  assert.equal(hasValidVerificationCode("123456", "654321", new Date(now.getTime() + 1), 0, now), false);
  assert.equal(hasValidVerificationCode("12345x", "12345x", new Date(now.getTime() + 1), 0, now), false);
  assert.equal(hasValidVerificationCode("123456", "123456", now, 0, now), false);
  assert.equal(hasValidVerificationCode("123456", "123456", new Date(now.getTime() + 1), 5, now), false);
});

test("l'identité déclarée de développement n'est autorisée que dans les tests", () => {
  assert.equal(loadConfig({ NODE_ENV: "test", ARENE_DEV_IDENTITY: "1" }).devIdentity, true);
  assert.equal(loadConfig({ NODE_ENV: "development", ARENE_DEV_IDENTITY: "1" }).devIdentity, false);
  assert.equal(loadConfig({ NODE_ENV: "production", ARENE_DEV_IDENTITY: "1" }).devIdentity, false);
});

test("les paramètres Brevo sont lus depuis l'environnement", () => {
  const config = loadConfig({
    BREVO_API_KEY: "brevo-test-key",
    BREVO_SENDER_EMAIL: "noreply@example.bj",
    BREVO_SENDER_NAME: "Arène",
  });
  assert.equal(config.brevoApiKey, "brevo-test-key");
  assert.equal(config.brevoSenderEmail, "noreply@example.bj");
  assert.equal(config.brevoSenderName, "Arène");
});

test("l'adresse publique de partage est une origine HTTP(S) validée", () => {
  assert.equal(
    loadConfig({ PUBLIC_BASE_URL: "https://arene.example.bj/app/" }).publicBaseUrl,
    "https://arene.example.bj",
  );
  assert.throws(() => loadConfig({ PUBLIC_BASE_URL: "javascript:alert(1)" }));
});

test("une panne e-mail ne fait pas échouer la demande de récupération", async () => {
  const email = "reset@example.bj";
  const user: AuthUser = {
    id: "00000000-0000-4000-8000-000000000001",
    email,
    emailVerifiedAt: new Date(),
    passwordHash: "hash",
    pseudo: "ResetUser",
    phone: null,
    status: "active",
    createdAt: new Date(),
    roles: ["membre"],
    twoFactorEnabled: false,
  };
  let codeCreated = false;
  const repository = {
    findUserByEmail: async () => user,
    createEmailCode: async (_userId: string, purpose: EmailCodePurpose) => {
      assert.equal(purpose, "password_reset");
      codeCreated = true;
    },
  };
  const mailer: Mailer = {
    async sendCode(receivedEmail, code, purpose) {
      assert.equal(receivedEmail, email);
      assert.match(code, /^\d{6}$/u);
      assert.equal(purpose, "password_reset");
      throw new ServiceUnavailableException("erreur fournisseur sensible");
    },
  };
  const moduleRef = await Test.createTestingModule({
    providers: [
      AuthService,
      { provide: AuthRepository, useValue: repository },
      {
        provide: CONFIG,
        useValue: loadConfig({ NODE_ENV: "test", JWT_SECRET: "test-auth-secret-for-unit-tests-012345" }),
      },
      { provide: CLOCK, useValue: { now: () => new Date() } },
      { provide: MAILER, useValue: mailer },
      { provide: IDENTITY_VERIFIER, useValue: {} },
      { provide: RATE_LIMIT_STORE, useValue: new InMemoryRateLimitStore() },
    ],
  }).compile();
  const messages: unknown[][] = [];
  const originalError = console.error;
  console.error = (...args: unknown[]) => messages.push(args);

  try {
    await assert.doesNotReject(() => moduleRef.get(AuthService).requestPasswordReset(email));
  } finally {
    console.error = originalError;
    await moduleRef.close();
  }

  assert.equal(codeCreated, true);
  assert.deepEqual(messages, [["Échec d’envoi du code de récupération par e-mail."]]);
});

test("trois comptes sur trente jours passent, le quatrième est refusé", () => {
  assert.equal(hasAccountCapacity(0), true);
  assert.equal(hasAccountCapacity(2), true);
  assert.equal(hasAccountCapacity(3), false);
});

test("les clés d'appareil et les téléphones facultatifs sont validés", () => {
  assert.equal(isValidDeviceKey("device-key-123"), true);
  assert.equal(isValidDeviceKey("short"), false);
  assert.equal(isValidPhone("+22901234567"), true);
  assert.equal(normalizePhone("01 90 00 00 01"), "+2290190000001");
  assert.equal(normalizePhone("+229 01 90 00 00 01"), "+2290190000001");
  assert.equal(normalizePhone("229 01 90 00 00 01"), "+2290190000001");
  assert.equal(normalizePhone("00229 01 90 00 00 01"), "+2290190000001");
  assert.equal(isValidPhone("01 90 00 00 01"), true);
  assert.equal(isValidPhone("229 01 90 00 00 01"), true);
  assert.equal(isValidPhone("00229 01 90 00 00 01"), true);
  assert.equal(isValidPhone("letters"), false);
});

test("les renvois de code sont limités à un par minute et cinq par heure", async () => {
  let now = Date.parse("2026-11-04T08:00:00Z");
  const rateLimits = new InMemoryRateLimitStore(() => now);
  let codeCount = 0;
  const repository = {
    createPendingVerificationCode: async () => {
      codeCount += 1;
      return true;
    },
  };
  const mailer: Mailer = {
    async sendCode() {},
  };
  const moduleRef = await Test.createTestingModule({
    providers: [
      AuthService,
      { provide: AuthRepository, useValue: repository },
      {
        provide: CONFIG,
        useValue: loadConfig({ NODE_ENV: "test", JWT_SECRET: "test-auth-secret-for-unit-tests-012345" }),
      },
      { provide: CLOCK, useValue: { now: () => new Date(now) } },
      { provide: MAILER, useValue: mailer },
      { provide: IDENTITY_VERIFIER, useValue: {} },
      { provide: RATE_LIMIT_STORE, useValue: rateLimits },
    ],
  }).compile();

  try {
    const auth = moduleRef.get(AuthService);
    const email = "resend@example.bj";
    await auth.resendVerificationCode(email);
    await auth.resendVerificationCode(email);
    assert.equal(codeCount, 1);

    for (let count = 1; count < 5; count += 1) {
      now += 60_001;
      await auth.resendVerificationCode(email);
    }
    now += 60_001;
    await auth.resendVerificationCode(email);
    assert.equal(codeCount, 5);

    now += 60 * 60_000;
    await auth.resendVerificationCode(email);
    assert.equal(codeCount, 6);
  } finally {
    await moduleRef.close();
  }
});

test("les routes de lecture marquées acceptent l’absence de jeton uniquement", async () => {
  const identity: AuthenticatedIdentity = {
    userId: "00000000-0000-4000-8000-000000000001",
    deviceId: "device-key-123",
    accountCreatedAt: new Date(0),
    accountVerified: true,
    roles: ["membre"],
  };
  const auth: Pick<AuthService, "verifyAccessToken"> = {
    verifyAccessToken: async (token) => {
      if (token !== "valid-token") throw new UnauthorizedException("Jeton d’accès invalide.");
      return identity;
    },
  };
  const guard = new AuthGuard(auth, new Reflector());
  const optionalRead = new AuthGuardTestHandlers().optionalRead;
  const protectedAction = new AuthGuardTestHandlers().protectedAction;

  assert.equal(await guard.canActivate(executionContext(optionalRead)), true);
  await assert.rejects(
    () => guard.canActivate(executionContext(protectedAction)),
    UnauthorizedException,
  );
  await assert.rejects(
    () => guard.canActivate(executionContext(optionalRead, "Bearer invalid-token")),
    UnauthorizedException,
  );
  await assert.rejects(
    () => guard.canActivate(executionContext(optionalRead, "Bearer ")),
    UnauthorizedException,
  );
  assert.equal(await guard.canActivate(executionContext(optionalRead, "Bearer valid-token")), true);
});

class AuthGuardTestHandlers {
  @OptionalAuth()
  optionalRead(): void {}

  protectedAction(): void {}
}

function executionContext(handler: () => void, authorization?: string): ExecutionContext {
  const request: { headers: { authorization?: string }; user?: AuthenticatedIdentity } = {
    headers: {},
  };
  if (authorization !== undefined) request.headers.authorization = authorization;
  return {
    switchToHttp: () => ({ getRequest: () => request }),
    getHandler: () => handler,
  } as unknown as ExecutionContext;
}
