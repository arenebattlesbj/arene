import { BadRequestException, Injectable } from "@nestjs/common";
import { NotificationsService } from "../notifications/push-sender.ts";
import { SupportRepository } from "./support.repository.ts";

@Injectable()
export class SupportService {
  private readonly repository: SupportRepository;
  private readonly notifications: NotificationsService;

  constructor(
    repository: SupportRepository,
    notifications: NotificationsService,
  ) {
    this.repository = repository;
    this.notifications = notifications;
  }

  async create(userId: string, input: { subject: string; message: string; attachmentMediaId?: string }) {
    const subject = input.subject.trim();
    const message = input.message.trim();
    if (subject.length < 1 || subject.length > 120 || message.length < 1 || message.length > 4000) {
      throw new BadRequestException("Le sujet ou le message est trop court ou trop long.");
    }
    await this.repository.create(userId, subject, message, input.attachmentMediaId);
    return { accepted: true, message: "Merci, on te répond sous 48 h." };
  }

  messages(userId: string) {
    return this.repository.messagesForUser(userId);
  }

  inbox() {
    return this.repository.inbox();
  }

  async reply(staffId: string, messageId: string, input: { message: string }) {
    const body = input.message.trim();
    if (body.length < 1 || body.length > 4000) {
      throw new BadRequestException("La réponse doit contenir de 1 à 4 000 caractères.");
    }
    const reply = await this.repository.reply(staffId, messageId, body);
    await this.notifications.notify({
      recipientId: reply.recipientId,
      eventKey: `support:${reply.messageId}`,
      category: "moderation",
      title: "Réponse de l’équipe Arène",
      body: "L’équipe a répondu à ton message.",
      routeType: "moderation",
      routeId: reply.conversationId,
    });
    return { sent: true };
  }
}
