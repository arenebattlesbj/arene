import { randomUUID } from "node:crypto";
import { cookies } from "next/headers.js";
import { redirect } from "next/navigation.js";
import { Headset, Inbox, Send } from "lucide-react";
import { ACCESS_COOKIE, apiUrl } from "../../lib/session";
import { PageHeader } from "../ui";

interface SupportMessage {
  conversationId: string;
  subject: string;
  status: string;
  id: string;
  body: string;
  attachmentMediaId: string | null;
  staffReply: boolean;
  createdAt: string;
}

interface SupportConversation {
  id: string;
  subject: string;
  status: string;
  messages: SupportMessage[];
}

export default async function SupportPage({
  searchParams,
}: {
  searchParams: Promise<{ erreur?: string; succes?: string }>;
}) {
  const { erreur, succes } = await searchParams;
  const accessToken = (await cookies()).get(ACCESS_COOKIE)?.value;
  if (!accessToken) redirect("/connexion");

  let conversations: SupportConversation[] = [];
  let loadError = false;
  try {
    const response = await fetch(apiUrl("/regie/support/messages"), {
      headers: { authorization: `Bearer ${accessToken}` },
      cache: "no-store",
    });
    if (!response.ok) {
      loadError = true;
    } else {
      const payload: unknown = await response.json();
      if (!Array.isArray(payload)) {
        loadError = true;
      } else {
        const messages = payload.map(parseSupportMessage);
        if (messages.some((message) => message === null)) {
          loadError = true;
        } else {
          conversations = groupConversations(
            messages.filter(
              (message): message is SupportMessage => message !== null,
            ),
          );
        }
      }
    }
  } catch {
    loadError = true;
  }

  return (
    <main>
      <PageHeader
        icon={<Headset aria-hidden="true" />}
        title="Aide et support"
        subtitle="Lis les demandes reçues et réponds aux membres."
      />
      {erreur && (
        <p className="notice error" role="alert">
          La réponse n’a pas pu être envoyée. Vérifie ta session et réessaie.
        </p>
      )}
      {succes && (
        <p className="notice success" role="status">
          Ta réponse a été envoyée.
        </p>
      )}

      <section>
        <div className="panel-head">
          <div className="t">
            <Inbox aria-hidden="true" />
            <h2>Messages reçus</h2>
          </div>
          <span className="count">{conversations.length} demandes</span>
        </div>
        {loadError ? (
          <p role="alert">
            Les messages n’ont pas pu être chargés. Vérifie ta session et
            réessaie.
          </p>
        ) : conversations.length === 0 ? (
          <p>Aucune demande pour le moment.</p>
        ) : (
          <div className="support-conversations">
            {conversations.map((conversation) => (
              <article className="card" key={conversation.id}>
                <div className="panel-head">
                  <div>
                    <h3>{conversation.subject}</h3>
                    <p className="page-subtitle">
                      {conversation.status === "answered"
                        ? "Réponse envoyée"
                        : "En attente de réponse"}
                    </p>
                  </div>
                </div>
                <div className="support-messages">
                  {conversation.messages.map((message) => (
                    <div className="support-message" key={message.id}>
                      <p className="support-message-label">
                        {message.staffReply ? "Réponse de l’équipe" : "Message"}
                        {" · "}
                        {formatDate(message.createdAt)}
                      </p>
                      <p>{message.body}</p>
                      {message.attachmentMediaId && (
                        <p className="page-subtitle">Une capture est jointe.</p>
                      )}
                    </div>
                  ))}
                </div>
                {conversation.status !== "answered" && (
                  <form action={replyToSupport} className="narrow-form">
                    <input
                      name="messageId"
                      type="hidden"
                      value={
                        conversation.messages.find((message) => !message.staffReply)
                          ?.id ?? ""
                      }
                    />
                    <input
                      name="idempotencyKey"
                      type="hidden"
                      value={randomUUID()}
                    />
                    <label>
                      Ta réponse
                      <textarea
                        name="message"
                        required
                        minLength={1}
                        maxLength={4000}
                        rows={4}
                      />
                    </label>
                    <button className="btn-primary" type="submit">
                      <Send aria-hidden="true" />
                      Répondre
                    </button>
                  </form>
                )}
              </article>
            ))}
          </div>
        )}
      </section>
    </main>
  );
}

async function replyToSupport(formData: FormData): Promise<never> {
  "use server";

  const messageId = formString(formData, "messageId");
  const message = formString(formData, "message");
  const idempotencyKey = formString(formData, "idempotencyKey");
  if (
    !isUuid(messageId) ||
    !isUuid(idempotencyKey) ||
    message.length < 1 ||
    message.length > 4000
  ) {
    redirect("/aide?erreur=donnees");
  }

  const accessToken = (await cookies()).get(ACCESS_COOKIE)?.value;
  if (!accessToken) redirect("/connexion");

  let response: Response;
  try {
    response = await fetch(
      apiUrl(`/regie/support/messages/${messageId}/reply`),
      {
        method: "POST",
        headers: {
          authorization: `Bearer ${accessToken}`,
          "content-type": "application/json",
          "idempotency-key": idempotencyKey,
        },
        body: JSON.stringify({ message }),
        cache: "no-store",
      },
    );
  } catch {
    redirect("/aide?erreur=api");
  }
  redirect(response.ok ? "/aide?succes=reponse" : "/aide?erreur=reponse");
}

function formString(formData: FormData, key: string): string {
  const value = formData.get(key);
  return typeof value === "string" ? value.trim() : "";
}

function isUuid(value: string): boolean {
  return /^[\da-f]{8}-(?:[\da-f]{4}-){3}[\da-f]{12}$/iu.test(value);
}

function parseSupportMessage(value: unknown): SupportMessage | null {
  if (!isRecord(value)) return null;
  const {
    conversationId,
    subject,
    status,
    id,
    body,
    attachmentMediaId,
    staffReply,
    createdAt,
  } = value;
  if (
    typeof conversationId !== "string" ||
    typeof subject !== "string" ||
    typeof status !== "string" ||
    typeof id !== "string" ||
    typeof body !== "string" ||
    !(typeof attachmentMediaId === "string" || attachmentMediaId === null) ||
    typeof staffReply !== "boolean" ||
    typeof createdAt !== "string"
  ) {
    return null;
  }
  return {
    conversationId,
    subject,
    status,
    id,
    body,
    attachmentMediaId,
    staffReply,
    createdAt,
  };
}

function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === "object" && value !== null && !Array.isArray(value);
}

function groupConversations(
  messages: SupportMessage[],
): SupportConversation[] {
  const conversations = new Map<string, SupportConversation>();
  for (const message of messages) {
    let conversation = conversations.get(message.conversationId);
    if (!conversation) {
      conversation = {
        id: message.conversationId,
        subject: message.subject,
        status: message.status,
        messages: [],
      };
      conversations.set(message.conversationId, conversation);
    }
    conversation.messages.push(message);
    conversation.status = message.status;
  }
  return [...conversations.values()];
}

function formatDate(value: string): string {
  const date = new Date(value);
  return Number.isNaN(date.getTime())
    ? "Date inconnue"
    : date.toLocaleString("fr-FR");
}
