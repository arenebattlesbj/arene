import { applicationDefault, getApps, initializeApp } from "firebase-admin/app";
import { getMessaging } from "firebase-admin/messaging";
import {
  BadRequestException,
  Inject,
  Injectable,
  ServiceUnavailableException,
  type OnModuleDestroy,
  type OnModuleInit,
} from "@nestjs/common";
import { CONFIG, type AppConfig } from "../config.ts";
import type { DatabaseTransaction } from "../db/database.ts";
import { BlocksService } from "../moderation/blocks.service.ts";
import { MediaService } from "../media/media.service.ts";
import { NotificationsRepository } from "./notifications.repository.ts";
import {
  categoriesForFilter,
  decryptPushToken,
  encryptPushToken,
  hashPushToken,
  isNotificationRouteType,
  type NotificationInput,
} from "./notifications.ts";

export const PUSH_SENDER = Symbol("PUSH_SENDER");

export interface PushSender {
  send(
    token: string,
    notification: Pick<NotificationInput, "title" | "body" | "routeType" | "routeId">,
  ): Promise<void>;
}

@Injectable()
export class FirebasePushSender implements PushSender {
  private readonly config: AppConfig;

  constructor(@Inject(CONFIG) config: AppConfig) {
    this.config = config;
  }

  async send(
    token: string,
    notification: Pick<NotificationInput, "title" | "body" | "routeType" | "routeId">,
  ): Promise<void> {
    const projectId = this.config.firebaseProjectId;
    if (!projectId) throw new ServiceUnavailableException("Le projet Firebase n’est pas configuré.");
    const app =
      getApps().find((candidate) => candidate.options.projectId === projectId) ??
      initializeApp(
        {
          credential: applicationDefault(),
          projectId,
        },
        `arene-${projectId}`,
      );
    await getMessaging(app).send({
      token,
      notification: { title: notification.title, body: notification.body },
      data: { routeType: notification.routeType, routeId: notification.routeId },
    });
  }
}

@Injectable()
export class NotificationsService implements OnModuleInit, OnModuleDestroy {
  private readonly repository: NotificationsRepository;
  private readonly blocks: BlocksService;
  private readonly sender: PushSender;
  private readonly config: AppConfig;
  private readonly media: MediaService;
  private dispatchTimer: NodeJS.Timeout | undefined;
  private dispatching = false;

  constructor(
    repository: NotificationsRepository,
    blocks: BlocksService,
    @Inject(PUSH_SENDER) sender: PushSender,
    @Inject(CONFIG) config: AppConfig,
    media: MediaService,
  ) {
    this.repository = repository;
    this.blocks = blocks;
    this.sender = sender;
    this.config = config;
    this.media = media;
  }

  onModuleInit(): void {
    if (!this.config.firebasePushEnabled) return;
    if (!this.config.firebaseProjectId || !this.config.notificationTokenEncryptionKey) {
      throw new Error("FCM activé sans projet Firebase ou clé de chiffrement des jetons.");
    }
    this.dispatchTimer = setInterval(() => {
      void this.dispatchPending().catch((error: unknown) => {
        console.error("La file FCM n’a pas pu être traitée.", error);
      });
    }, 5000);
    this.dispatchTimer.unref();
  }

  onModuleDestroy(): void {
    clearInterval(this.dispatchTimer);
  }

  async inbox(
    userId: string,
    cursorInput?: string,
    limitInput = 20,
    filter: import("./notifications.ts").NotificationFilter = "all",
  ) {
    const cursor = decodeCursor(cursorInput);
    if (cursorInput && !cursor) throw new BadRequestException("Le curseur des notifications est invalide.");
    if (!Number.isSafeInteger(limitInput) || limitInput < 1) {
      throw new BadRequestException("La taille de page est invalide.");
    }
    const limit = Math.min(limitInput, 50);
    const rows = await this.repository.inbox(
      userId,
      await this.blocks.blockedIds(userId),
      cursor,
      limit,
      categoriesForFilter(filter),
    );
    const hasMore = rows.length > limit;
    const pageRows = rows.slice(0, limit);
    const avatarIds = [...new Set(pageRows
      .map((row) => row.sourceAvatarMediaId)
      .filter((id): id is string => id !== null))];
    const variants = avatarIds.length ? await this.media.displayVariants(avatarIds) : [];
    const avatars = new Map(
      variants.flatMap((item) => item ? [[item.mediaId, item.variants.image ?? null] as const] : []),
    );
    const items = pageRows.map(({ sourceAvatarMediaId, ...row }) => ({
      ...row,
      sourceAvatarUrl: sourceAvatarMediaId ? avatars.get(sourceAvatarMediaId) ?? null : null,
    }));
    const last = items.at(-1);
    return {
      items,
      nextCursor: hasMore && last ? encodeCursor({ createdAt: last.createdAt, id: last.id }) : null,
    };
  }

  async unreadCount(userId: string): Promise<{ count: number }> {
    return { count: await this.repository.unreadCount(userId, await this.blocks.blockedIds(userId)) };
  }

  registerToken(userId: string, deviceId: string, token: string): Promise<void> {
    const key = this.config.notificationTokenEncryptionKey;
    if (!key) throw new ServiceUnavailableException("La clé de chiffrement des jetons push n’est pas configurée.");
    return this.repository.registerToken(userId, deviceId, hashPushToken(token), encryptPushToken(token, key));
  }

  unregisterDevice(userId: string, deviceId: string): Promise<void> {
    return this.repository.unregisterDevice(userId, deviceId);
  }

  markRead(userId: string, notificationId: string): Promise<boolean> {
    return this.repository.markRead(userId, notificationId);
  }

  markAllRead(userId: string): Promise<number> {
    return this.repository.markAllRead(userId);
  }

  preferences(userId: string) {
    return this.repository.preferences(userId);
  }

  setPreference(userId: string, category: NotificationInput["category"], pushEnabled: boolean) {
    return this.repository.setPreference(userId, category, pushEnabled);
  }

  async notify(input: NotificationInput): Promise<void> {
    if (input.sourceUserId && (await this.blocks.areBlocked(input.sourceUserId, input.recipientId))) return;
    await this.repository.create(input);
  }

  notifyEnabledUsers(input: Omit<NotificationInput, "recipientId">): Promise<void> {
    return this.repository.createForEnabledUsers(input);
  }

  async notifyInTransaction(tx: DatabaseTransaction, input: NotificationInput): Promise<void> {
    if (
      input.sourceUserId &&
      (await this.blocks.areBlockedInTransaction(tx, input.sourceUserId, input.recipientId))
    ) return;
    await this.repository.createInTransaction(tx, input);
  }

  async dispatchPending(): Promise<void> {
    if (!this.config.firebasePushEnabled || this.dispatching) return;
    this.dispatching = true;
    try {
      const key = this.config.notificationTokenEncryptionKey;
      if (!key) throw new ServiceUnavailableException("La clé de chiffrement des jetons push n’est pas configurée.");
      const deliveries = await this.repository.claimDue(20);
      for (const delivery of deliveries) {
        try {
          await this.sender.send(decryptPushToken(delivery.tokenCiphertext, key), {
            title: delivery.title,
            body: delivery.body,
            routeType: requireRouteType(delivery.routeType),
            routeId: delivery.routeId,
          });
          await this.repository.completeDelivery(delivery.id);
        } catch (error) {
          const errorCode = pushErrorCode(error);
          await this.repository.failDelivery(
            delivery.id,
            delivery.tokenId,
            errorCode,
            errorCode === "messaging/registration-token-not-registered" ||
              errorCode === "messaging/invalid-registration-token",
          );
          console.error(`Échec d’envoi FCM pour la livraison ${delivery.id} (${errorCode}).`);
        }
      }
    } finally {
      this.dispatching = false;
    }
  }
}

function encodeCursor(cursor: { createdAt: Date; id: string }): string {
  return Buffer.from(JSON.stringify({ createdAt: cursor.createdAt.toISOString(), id: cursor.id })).toString("base64url");
}

function decodeCursor(value: string | undefined): { createdAt: Date; id: string } | null {
  if (!value || value.length > 512) return null;
  try {
    const parsed: unknown = JSON.parse(Buffer.from(value, "base64url").toString("utf8"));
    if (
      typeof parsed !== "object" ||
      parsed === null ||
      !("createdAt" in parsed) ||
      !("id" in parsed) ||
      typeof parsed.createdAt !== "string" ||
      typeof parsed.id !== "string" ||
      !/^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/iu.test(parsed.id)
    ) return null;
    const createdAt = new Date(parsed.createdAt);
    if (!Number.isFinite(createdAt.getTime())) return null;
    return { createdAt, id: parsed.id };
  } catch {
    return null;
  }
}

function requireRouteType(value: string): NotificationInput["routeType"] {
  if (!isNotificationRouteType(value)) throw new ServiceUnavailableException("Une route de notification est invalide.");
  return value;
}

function pushErrorCode(error: unknown): string {
  if (typeof error !== "object" || error === null || !("code" in error) || typeof error.code !== "string") {
    return "unknown";
  }
  return error.code.slice(0, 100);
}
