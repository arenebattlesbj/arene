import { BadRequestException, ConflictException, Injectable, NotFoundException } from "@nestjs/common";
import { MediaService } from "../media/media.service.ts";
import { NotificationsService } from "../notifications/push-sender.ts";
import { isUniqueViolation } from "../db/database.ts";
import { ProfilesRepository } from "./profiles.repository.ts";
import { CreatorApplicationsRepository } from "./creator-applications.repository.ts";

@Injectable()
export class CreatorApplicationsService {
  private readonly applications: CreatorApplicationsRepository;
  private readonly media: MediaService;
  private readonly notifications: NotificationsService;
  private readonly profiles: ProfilesRepository;

  constructor(
    applications: CreatorApplicationsRepository,
    media: MediaService,
    notifications: NotificationsService,
    profiles: ProfilesRepository,
  ) {
    this.applications = applications;
    this.media = media;
    this.notifications = notifications;
    this.profiles = profiles;
  }

  async mine(userId: string) {
    const [application, profile] = await Promise.all([
      this.applications.mine(userId),
      this.profiles.profile(userId, userId),
    ]);
    return {
      status: profile?.verified ? "accepted" : application?.status ?? "none",
      application: application ? toResponse(application) : null,
    };
  }

  async submit(
    userId: string,
    input: { creatorName: string; category: string; mediaId: string; rulesAccepted: boolean },
    idempotencyKey: string | undefined,
  ) {
    const creatorName = input.creatorName.trim();
    const category = input.category.trim();
    if (!idempotencyKey || idempotencyKey.trim().length < 16 || idempotencyKey.length > 128) {
      throw new BadRequestException("La clé d’envoi est invalide.");
    }
    if (!input.rulesAccepted) {
      throw new BadRequestException("Tu dois accepter les règles de la communauté.");
    }
    if (creatorName.length < 1 || creatorName.length > 40 || category.length < 1 || category.length > 80) {
      throw new BadRequestException("Le pseudo ou la catégorie est invalide.");
    }
    const profile = await this.profiles.profile(userId, userId);
    if (!profile) throw new NotFoundException("Ce profil est introuvable.");
    if (profile.verified) throw new ConflictException("Ton compte est déjà celui d’un créateur vérifié.");
    const [media] = await this.media.ownedVariants(userId, [input.mediaId]);
    if (!media) throw new BadRequestException("Le média doit t’appartenir et être disponible pour modération.");
    return toResponse(await this.applications.submit({
      userId,
      creatorName,
      category,
      mediaId: input.mediaId,
      idempotencyKey,
    }));
  }

  async pending(limitInput: number) {
    if (!Number.isSafeInteger(limitInput) || limitInput < 1) {
      throw new BadRequestException("La taille de page est invalide.");
    }
    const applications = await this.applications.pending(Math.min(limitInput, 50));
    const items = await Promise.all(applications.map(async (application) => {
      const [media] = await this.media.ownedVariants(application.userId, [application.mediaId]);
      return {
        ...toResponse(application),
        accountName: application.accountName,
        mediaType: media?.mediaType ?? null,
        mediaUrl: media?.variants.image ?? media?.variants.thumbnail ?? null,
      };
    }));
    return { items };
  }

  async decide(
    moderatorId: string,
    applicationId: string,
    decision: "accept" | "reject",
    reasonInput: string | undefined,
    idempotencyKey: string,
  ) {
    const reason = reasonInput?.trim() ?? "";
    if (!idempotencyKey || idempotencyKey.trim().length < 16 || idempotencyKey.length > 128) {
      throw new BadRequestException("La clé d’envoi est invalide.");
    }
    if (decision === "reject" && (reason.length < 1 || reason.length > 500)) {
      throw new BadRequestException("Une raison de refus de 1 à 500 caractères est requise.");
    }
    if (decision === "accept") {
      const application = await this.applications.mineById(applicationId);
      if (!application) throw new NotFoundException("Cette demande est introuvable.");
      await this.media.requireApprovedOwned(application.userId, [application.mediaId]);
    }
    try {
      return await this.applications.transaction(async (tx) => {
        const application = await this.applications.decide(tx, {
          applicationId,
          moderatorId,
          status: decision === "accept" ? "accepted" : "rejected",
          reason: decision === "reject" ? reason : null,
          idempotencyKey,
        });
        if (!application) throw new NotFoundException("Cette demande est introuvable.");
        await this.notifications.notifyInTransaction(tx, {
          recipientId: application.userId,
          sourceUserId: moderatorId,
          eventKey: `creator-application:${application.id}:${application.status}`,
          category: "challenge",
          title: decision === "accept" ? "Ta demande est acceptée" : "Ta demande est refusée",
          body: decision === "accept"
            ? "Ton profil créateur vérifié et ta tribu sont prêts."
            : `Ta demande a été refusée. ${reason}`,
          routeType: "profile",
          routeId: application.userId,
        });
        return toResponse(application);
      });
    } catch (error) {
      if (isUniqueViolation(error)) {
        throw new ConflictException("Ce pseudo de créateur est déjà utilisé.");
      }
      throw error;
    }
  }
}

function toResponse(application: {
  id: string;
  creatorName: string;
  category: string;
  mediaId: string;
  status: string;
  reason: string | null;
  createdAt: Date;
}) {
  return {
    id: application.id,
    creatorName: application.creatorName,
    category: application.category,
    mediaId: application.mediaId,
    status: application.status,
    reason: application.reason,
    createdAt: application.createdAt,
  };
}
