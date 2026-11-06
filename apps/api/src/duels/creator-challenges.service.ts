import {
  BadRequestException,
  ConflictException,
  Inject,
  Injectable,
  NotFoundException,
} from "@nestjs/common";
import { randomInt, randomUUID } from "node:crypto";
import { CLOCK, type Clock } from "../clock.ts";
import { MediaService } from "../media/media.service.ts";
import { NotificationsService } from "../notifications/push-sender.ts";
import { ProfilesService } from "../profiles/profiles.service.ts";
import { BlocksService } from "../moderation/blocks.service.ts";
import { isValidCampColorId } from "../profiles/profiles.ts";
import { createDuelSchedule, resolveDuelCampColors, validDuelContent } from "./duels.ts";
import { CreatorChallengesRepository } from "./creator-challenges.repository.ts";

@Injectable()
export class CreatorChallengesService {
  private readonly repository: CreatorChallengesRepository;
  private readonly media: MediaService;
  private readonly notifications: NotificationsService;
  private readonly profiles: ProfilesService;
  private readonly blocks: BlocksService;
  private readonly clock: Clock;

  constructor(
    repository: CreatorChallengesRepository,
    media: MediaService,
    notifications: NotificationsService,
    profiles: ProfilesService,
    blocks: BlocksService,
    @Inject(CLOCK) clock: Clock,
  ) {
    this.repository = repository;
    this.media = media;
    this.notifications = notifications;
    this.profiles = profiles;
    this.blocks = blocks;
    this.clock = clock;
  }

  async mine(userId: string) {
    const records = await this.repository.listForUser(userId, this.clock.now());
    return { items: await this.withMediaUrls(records) };
  }

  async create(
    challengerId: string,
    challengedId: string,
    questionInput: string,
    mediaId: string,
    idempotencyKey: string | undefined,
  ) {
    const question = questionInput.trim();
    if (!idempotencyKey || idempotencyKey.trim().length < 16 || idempotencyKey.length > 128) {
      throw new BadRequestException("La clé d’envoi du défi est invalide.");
    }
    if (challengerId === challengedId) {
      throw new ConflictException("Tu ne peux pas te défier toi-même.");
    }
    if (!validDuelContent(question, "Défi de créateurs")) {
      throw new BadRequestException("Le thème doit contenir de 1 à 200 caractères.");
    }
    if (await this.blocks.areBlocked(challengerId, challengedId)) {
      throw new NotFoundException("Ce créateur est introuvable.");
    }
    const [challenger, challenged] = await Promise.all([
      this.profiles.getProfile(challengerId, challengerId),
      this.profiles.getProfile(challengedId, challengerId),
    ]);
    if (!challenger.verified || !challenged.verified) {
      throw new ConflictException("Seuls les créateurs vérifiés peuvent échanger un défi.");
    }
    await this.requireUsableOwnedMedia(challengerId, mediaId);
    const challenge = await this.repository.create({
      id: randomUUID(),
      challengerId,
      challengedId,
      question,
      mediaId,
      idempotencyKey,
      now: this.clock.now(),
    });
    await this.notifications.notify({
      recipientId: challengedId,
      sourceUserId: challengerId,
      eventKey: `creator-challenge:${challenge.id}:received`,
      category: "challenge",
      title: "Nouveau défi",
      body: `${challenge.challengerName} te défie : ${question}`,
      routeType: "creator_challenge",
      routeId: challenge.id,
    });
    return this.withMediaUrl(challenge);
  }

  async respond(
    challengedId: string,
    challengeId: string,
    decision: "accept" | "reject",
    responseMediaId?: string,
  ) {
    if (decision === "accept" && !responseMediaId) {
      throw new BadRequestException("Ajoute un média pour accepter le défi.");
    }
    const current = (await this.repository.listForUser(challengedId, this.clock.now()))
      .find((item) => item.id === challengeId);
    if (!current) throw new NotFoundException("Ce défi est introuvable.");
    if (await this.blocks.areBlocked(challengedId, current.challengerId)) {
      throw new NotFoundException("Ce défi est introuvable.");
    }
    if (decision === "accept") await this.requireUsableOwnedMedia(challengedId, responseMediaId!);
    const challenge = await this.repository.respond(
      challengeId,
      challengedId,
      decision === "accept" ? "accepted" : "rejected",
      decision === "accept" ? responseMediaId! : null,
      this.clock.now(),
    );
    if (!challenge) throw new NotFoundException("Ce défi est introuvable.");
    await this.notifications.notify({
      recipientId: challenge.challengerId,
      sourceUserId: challengedId,
      eventKey: `creator-challenge:${challenge.id}:${challenge.status}`,
      category: "challenge",
      title: challenge.status === "accepted" ? "Ton défi est accepté" : "Réponse à ton défi",
      body: challenge.status === "accepted"
        ? `${challenge.challengedName} a accepté ton défi.`
        : `${challenge.challengedName} te répond : « Pas cette fois ».`,
      routeType: "creator_challenge",
      routeId: challenge.id,
    });
    return this.withMediaUrl(challenge);
  }

  async regieQueue() {
    return { items: await this.withMediaUrls(await this.repository.acceptedForRegie()) };
  }

  async schedule(
    moderatorId: string,
    challengeId: string,
    opensAtInput: string,
    votingClosesAtInput: string,
  ) {
    const challenge = (await this.repository.acceptedForRegie()).find((item) => item.id === challengeId);
    if (!challenge) throw new NotFoundException("Ce défi accepté est introuvable.");
    if (await this.blocks.areBlocked(challenge.challengerId, challenge.challengedId)) {
      throw new ConflictException("Ce défi ne peut plus être programmé.");
    }
    const opensAt = new Date(opensAtInput);
    const closesAt = new Date(votingClosesAtInput);
    const schedule = createDuelSchedule(opensAt, closesAt);
    const now = this.clock.now();
    if (!schedule || opensAt <= now || schedule.verdictAt <= now) {
      throw new BadRequestException(
        "Le vote doit être programmé dans la même journée au Bénin, avec fermeture au plus tard à 20 h 55 et verdict à 21 h.",
      );
    }
    await Promise.all([
      this.media.requireApprovedOwned(challenge.challengerId, [challenge.mediaId]),
      this.media.requireApprovedOwned(challenge.challengedId, [challenge.responseMediaId!]),
    ]);
    const [creatorA, creatorB] = await Promise.all([
      this.profiles.getProfile(challenge.challengerId, moderatorId),
      this.profiles.getProfile(challenge.challengedId, moderatorId),
    ]);
    if (!creatorA.verified || !creatorB.verified) {
      throw new ConflictException("Les deux créateurs doivent rester vérifiés.");
    }
    const creatorACampColorId = creatorA.campColorId ?? "";
    const creatorBCampColorId = creatorB.campColorId ?? "";
    const [campAColorId, campBColorId] = resolveDuelCampColors(
      isValidCampColorId(creatorACampColorId) ? creatorACampColorId : "lagoon",
      isValidCampColorId(creatorBCampColorId) ? creatorBCampColorId : "electric_blue",
      randomInt(0, 2) === 0,
    );
    const duelId = randomUUID();
    const result = await this.repository.transaction((tx) =>
      this.repository.scheduleInTransaction(tx, challengeId, duelId, now, {
        question: challenge.question,
        category: "Créateurs",
        opensAt,
        closesAt,
        verdictAt: schedule.verdictAt,
        createdBy: moderatorId,
        creatorAId: challenge.challengerId,
        campAName: creatorA.campName ?? `Camp ${creatorA.name}`,
        campAColorId,
        mediaAId: challenge.mediaId,
        creatorBId: challenge.challengedId,
        campBName: creatorB.campName ?? `Camp ${creatorB.name}`,
        campBColorId,
        mediaBId: challenge.responseMediaId!,
      }),
    );
    return result;
  }

  private async requireUsableOwnedMedia(userId: string, mediaId: string) {
    const [media] = await this.media.ownedVariants(userId, [mediaId]);
    if (!media) throw new BadRequestException("Le média doit t’appartenir et être disponible pour modération.");
  }

  private async withMediaUrls(records: Awaited<ReturnType<CreatorChallengesRepository["listForUser"]>>) {
    return Promise.all(records.map((record) => this.withMediaUrl(record)));
  }

  private async withMediaUrl(record: Awaited<ReturnType<CreatorChallengesRepository["listForUser"]>>[number]) {
    const [challengerMedia] = await this.media.ownedVariants(record.challengerId, [record.mediaId]);
    const [challengedMedia] = record.responseMediaId
      ? await this.media.ownedVariants(record.challengedId, [record.responseMediaId])
      : [null];
    return {
      ...record,
      mediaUrl: challengerMedia?.variants.image ?? challengerMedia?.variants.video ?? challengerMedia?.variants.thumbnail ?? null,
      responseMediaUrl: challengedMedia?.variants.image ?? challengedMedia?.variants.video ?? challengedMedia?.variants.thumbnail ?? null,
    };
  }
}
