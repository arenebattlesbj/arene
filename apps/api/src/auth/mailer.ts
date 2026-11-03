import { Injectable, ServiceUnavailableException } from "@nestjs/common";
import type { AppConfig } from "../config.ts";
import type { EmailCodePurpose } from "./auth.repository.ts";

export const MAILER = Symbol("MAILER");

export interface Mailer {
  sendCode(email: string, code: string, purpose: EmailCodePurpose): Promise<void>;
}

@Injectable()
export class ConsoleMailer implements Mailer {
  async sendCode(_email: string, _code: string, _purpose: EmailCodePurpose): Promise<void> {
    console.info("Simulation d'envoi d'un e-mail d'authentification.");
  }
}

@Injectable()
export class UnavailableMailer implements Mailer {
  async sendCode(_email: string, _code: string, _purpose: EmailCodePurpose): Promise<void> {
    throw new ServiceUnavailableException("L'envoi des e-mails n'est pas encore configuré.");
  }
}

const BREVO_EMAIL_URL = "https://api.brevo.com/v3/smtp/email";
const BREVO_TIMEOUT_MS = 10_000;

type EmailCopy = {
  subject: string;
  introduction: string;
};

const EMAIL_COPY: Record<EmailCodePurpose, EmailCopy> = {
  verification: {
    subject: "Vérifie ton adresse e-mail — Arène",
    introduction: "Voici le code pour vérifier ton adresse e-mail Arène.",
  },
  password_reset: {
    subject: "Réinitialisation de ton mot de passe — Arène",
    introduction: "Voici le code pour choisir un nouveau mot de passe Arène.",
  },
  login_2fa: {
    subject: "Code de confirmation de connexion — Arène",
    introduction: "Voici le code pour confirmer ta connexion à Arène.",
  },
  email_change: {
    subject: "Confirmation de ta nouvelle adresse — Arène",
    introduction: "Voici le code pour confirmer cette adresse e-mail sur Arène.",
  },
  security_confirmation: {
    subject: "Confirmation de sécurité — Arène",
    introduction: "Voici le code demandé pour confirmer cette action de sécurité.",
  },
  account_delete: {
    subject: "Confirmation de suppression du compte — Arène",
    introduction: "Voici le code pour confirmer ta demande de suppression de compte.",
  },
};

export class BrevoMailer implements Mailer {
  constructor(
    apiKey: string,
    senderEmail: string,
    senderName: string,
    send: typeof fetch = globalThis.fetch,
  ) {
    this.apiKey = apiKey;
    this.senderEmail = senderEmail;
    this.senderName = senderName;
    this.send = send;
  }

  private readonly apiKey: string;
  private readonly senderEmail: string;
  private readonly senderName: string;
  private readonly send: typeof fetch;

  async sendCode(
    email: string,
    code: string,
    purpose: EmailCodePurpose,
  ): Promise<void> {
    const copy = EMAIL_COPY[purpose];
    let response: Response;
    try {
      response = await this.send(BREVO_EMAIL_URL, {
        method: "POST",
        headers: {
          accept: "application/json",
          "api-key": this.apiKey,
          "content-type": "application/json",
        },
        body: JSON.stringify({
          sender: { email: this.senderEmail, name: this.senderName },
          to: [{ email }],
          subject: copy.subject,
          textContent: `${copy.introduction}\n\n${code}\n\nCe code est valable 15 minutes. Si tu n’es pas à l’origine de cette demande, ignore cet e-mail.`,
        }),
        signal: AbortSignal.timeout(BREVO_TIMEOUT_MS),
      });
    } catch {
      throw new ServiceUnavailableException(
        "Le service d’envoi d’e-mails est temporairement indisponible.",
      );
    }

    if (!response.ok) {
      throw new ServiceUnavailableException(
        "Le service d’envoi d’e-mails est temporairement indisponible.",
      );
    }
  }
}

export function createMailer(config: AppConfig): Mailer {
  const apiKey = config.brevoApiKey?.trim();
  const senderEmail = config.brevoSenderEmail?.trim();
  const senderName = config.brevoSenderName?.trim();
  const hasBrevoConfig = Boolean(apiKey || senderEmail || senderName);

  if (apiKey && senderEmail && senderName) {
    return new BrevoMailer(apiKey, senderEmail, senderName);
  }
  if (hasBrevoConfig) return new UnavailableMailer();
  if (config.nodeEnv === "development" || config.nodeEnv === "test") {
    return new ConsoleMailer();
  }
  return new UnavailableMailer();
}
