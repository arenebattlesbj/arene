import {
  BadRequestException,
  ConflictException,
  Inject,
  Injectable,
  NotFoundException,
} from "@nestjs/common";
import { randomUUID } from "node:crypto";
import { CLOCK, type Clock } from "../clock.ts";
import { AuthService } from "../auth/auth.service.ts";
import { NotificationsService } from "../notifications/push-sender.ts";
import { ProfilesService } from "../profiles/profiles.service.ts";
import { PostsService } from "../posts/posts.service.ts";
import { decodeContentCursor, encodeContentCursor } from "../posts/posts.ts";
import { ModerationRepository, type ReportRecord } from "./moderation.repository.ts";
import type { ModerationDecision, ReportCategory, ReportTargetType } from "./moderation.ts";

const PAGE_SIZE_MAX = 50;

@Injectable()
export class ModerationService {
  private readonly repository: ModerationRepository;
  private readonly profiles: ProfilesService;
  private readonly posts: PostsService;
  private readonly auth: AuthService;
  private readonly notifications: NotificationsService;
  private readonly clock: Clock;

  constructor(
    repository: ModerationRepository,
    profiles: ProfilesService,
    posts: PostsService,
    auth: AuthService,
    notifications: NotificationsService,
    @Inject(CLOCK) clock: Clock,
  ) {
    this.repository = repository;
    this.profiles = profiles;
    this.posts = posts;
    this.auth = auth;
    this.notifications = notifications;
    this.clock = clock;
  }

  async report(reporterId: string, input: {
    targetType: ReportTargetType;
    targetId: string;
    category: ReportCategory;
    comment?: string;
  }): Promise<ReportRecord> {
    const comment = input.comment?.trim() || null;
    if (comment && comment.length > 500) throw new BadRequestException("Le commentaire est limité à 500 caractères.");
    if (input.targetType === "account") {
      await this.profiles.getProfile(input.targetId, reporterId);
    } else if (input.targetType === "duel") {
      if (!(await this.repository.duelReportTargetExists(input.targetId))) {
        throw new NotFoundException("Ce contenu est introuvable.");
      }
    } else if (input.targetType === "challenge") {
      if (!(await this.repository.challengeReportTargetExists(input.targetId))) {
        throw new NotFoundException("Ce contenu est introuvable.");
      }
    } else if (!(await this.posts.reportTargetExists(input.targetType, input.targetId))) {
      throw new NotFoundException("Ce contenu est introuvable.");
    }
    return this.repository.createReport({ ...input, reporterId, comment });
  }

  async reportQueue(cursorInput: string | undefined, limitInput: number) {
    const cursor = decodeContentCursor(cursorInput);
    if (cursorInput && !cursor) throw new BadRequestException("Le curseur des signalements est invalide.");
    if (!Number.isSafeInteger(limitInput) || limitInput < 1) {
      throw new BadRequestException("La taille de page doit être positive.");
    }
    const limit = Math.min(limitInput, PAGE_SIZE_MAX);
    const reports = await this.repository.reports(cursor, limit);
    const hasMore = reports.length > limit;
    const items = reports.slice(0, limit);
    const last = items.at(-1);
    return {
      items,
      nextCursor: hasMore && last ? encodeContentCursor({ createdAt: last.createdAt, id: last.id }) : null,
    };
  }

  async decide(
    moderatorId: string,
    reportId: string,
    decision: ModerationDecision,
    reasonInput: string,
  ): Promise<{ reportId: string; decision: ModerationDecision }> {
    const reason = reasonInput.trim();
    if (reason.length < 1 || reason.length > 500) {
      throw new BadRequestException("Un motif de 1 à 500 caractères est requis.");
    }
    const existing = await this.repository.findDecision(reportId);
    if (existing) {
      if (existing.action === decision) return { reportId, decision };
      throw new ConflictException("Un autre traitement est déjà enregistré pour ce signalement.");
    }

    await this.repository.transaction(async (tx) => {
      const report = await this.repository.reportInTransaction(tx, reportId);
      if (!report || report.status !== "open") throw new NotFoundException("Ce signalement est introuvable ou déjà traité.");
      if (decision === "hide" || decision === "restore") {
        if (report.targetType === "account" || report.targetType === "duel" || report.targetType === "challenge") {
          throw new BadRequestException("Cette cible ne peut pas être masquée depuis cette action.");
        }
        await this.posts.setModerationVisibilityInTransaction(
          tx,
          report.targetType,
          report.targetId,
          decision === "hide",
        );
      }
      if (decision === "suspend_7_days") {
        if (report.targetType !== "account") {
          throw new BadRequestException("Une suspension temporaire vise uniquement un compte.");
        }
        await this.auth.suspendAccountInTransaction(
          tx,
          report.targetId,
          new Date(this.clock.now().getTime() + 7 * 24 * 60 * 60 * 1000),
        );
      }
      await this.repository.recordDecisionInTransaction(tx, {
        reportId,
        moderatorId,
        targetType: report.targetType,
        targetId: report.targetId,
        action: decision,
        reason,
        correlationId: randomUUID(),
      });
      await this.notifications.notifyInTransaction(tx, {
        recipientId: report.reporterId,
        sourceUserId: moderatorId,
        eventKey: `moderation:${reportId}`,
        category: "moderation",
        title: "Signalement traité",
        body: "L’équipe a pris en compte ton signalement.",
        routeType: "moderation",
        routeId: reportId,
      });
    });
    return { reportId, decision };
  }
}
