import assert from "node:assert/strict";
import { test } from "node:test";
import { ServiceUnavailableException } from "@nestjs/common";
import { loadConfig } from "../config.ts";
import {
  BrevoMailer,
  ConsoleMailer,
  UnavailableMailer,
  createMailer,
} from "./mailer.ts";
import type { EmailCodePurpose } from "./auth.repository.ts";

test("Brevo envoie le code au destinataire avec les données transactionnelles", async () => {
  let requestUrl = "";
  let requestInit: RequestInit | undefined;
  const mailer = new BrevoMailer(
    "brevo-test-secret",
    "noreply@example.bj",
    "Arène",
    async (input, init) => {
      requestUrl = String(input);
      requestInit = init;
      return new Response(null, { status: 201 });
    },
  );

  await mailer.sendCode("membre@example.bj", "123456", "password_reset");

  assert.equal(requestUrl, "https://api.brevo.com/v3/smtp/email");
  assert.equal(requestInit?.method, "POST");
  assert.equal(new Headers(requestInit?.headers).get("api-key"), "brevo-test-secret");
  const body = JSON.parse(String(requestInit?.body)) as {
    sender: { email: string; name: string };
    to: { email: string }[];
    subject: string;
    textContent: string;
  };
  assert.deepEqual(body.sender, { email: "noreply@example.bj", name: "Arène" });
  assert.deepEqual(body.to, [{ email: "membre@example.bj" }]);
  assert.equal(body.subject, "Réinitialisation de ton mot de passe — Arène");
  assert.match(body.textContent, /123456/u);
  assert.match(body.textContent, /15 minutes/u);
});

test("chaque usage de code a un objet d’e-mail adapté", async () => {
  const subjects: string[] = [];
  const purposes: EmailCodePurpose[] = [
    "verification",
    "password_reset",
    "login_2fa",
    "email_change",
    "security_confirmation",
    "account_delete",
  ];
  const mailer = new BrevoMailer(
    "brevo-test-secret",
    "noreply@example.bj",
    "Arène",
    async (_input, init) => {
      const body = JSON.parse(String(init?.body)) as { subject: string };
      subjects.push(body.subject);
      return new Response(null, { status: 201 });
    },
  );

  for (const [index, purpose] of purposes.entries()) {
    await mailer.sendCode("membre@example.bj", String(index).padStart(6, "0"), purpose);
  }

  assert.equal(new Set(subjects).size, purposes.length);
});

test("les erreurs Brevo ne révèlent ni le code ni le secret", async () => {
  for (const send of [
    async () => new Response("sensitive provider response", { status: 500 }),
    async () => {
      throw new Error("transport failure");
    },
  ]) {
    const mailer = new BrevoMailer(
      "brevo-test-secret",
      "noreply@example.bj",
      "Arène",
      send,
    );

    await assert.rejects(
      mailer.sendCode("membre@example.bj", "123456", "verification"),
      (error: unknown) => {
        assert.ok(error instanceof ServiceUnavailableException);
        assert.doesNotMatch(error.message, /123456|brevo-test-secret|sensitive/u);
        return true;
      },
    );
  }
});

test("le mailer est sélectionné selon l’environnement et la configuration", async () => {
  assert.ok(
    createMailer(loadConfig({ NODE_ENV: "development" })) instanceof ConsoleMailer,
  );
  assert.ok(createMailer(loadConfig({ NODE_ENV: "test" })) instanceof ConsoleMailer);
  assert.ok(
    createMailer(loadConfig({ NODE_ENV: "production" })) instanceof UnavailableMailer,
  );
  assert.ok(
    createMailer(
      loadConfig({
        NODE_ENV: "development",
        BREVO_API_KEY: "api-key",
        BREVO_SENDER_EMAIL: "noreply@example.bj",
        BREVO_SENDER_NAME: "Arène",
      }),
    ) instanceof BrevoMailer,
  );

  const incompleteMailer = createMailer(
    loadConfig({ NODE_ENV: "development", BREVO_API_KEY: "partial-key" }),
  );
  assert.ok(incompleteMailer instanceof UnavailableMailer);
  await assert.rejects(
    incompleteMailer.sendCode("membre@example.bj", "123456", "verification"),
    ServiceUnavailableException,
  );
});
