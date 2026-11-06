import {
  BadRequestException,
  ConflictException,
  ForbiddenException,
  Inject,
  Injectable,
  NotFoundException,
} from "@nestjs/common";
import { randomInt, randomUUID } from "node:crypto";
import { CLOCK, type Clock } from "../clock.ts";
import { ChallengesService } from "../challenges/challenges.service.ts";
import { MediaService } from "../media/media.service.ts";
import { beninActivityDay } from "../glory/glory.ts";
import { ProfilesService } from "../profiles/profiles.service.ts";
import { isValidCampColorId } from "../profiles/profiles.ts";
import { BlocksService } from "../moderation/blocks.service.ts";
import type { AuthenticatedIdentity } from "../auth/auth.service.ts";
import type { DatabaseTransaction } from "../db/database.ts";

export const VERDICT_VOTE_CANDIDATE_ID = Symbol("verdictVoteCandidateId");

import {
  createDuelSchedule,
  decodeDuelCursor,
  encodeDuelCursor,
  isDuelVoteOpen,
  isEligibleToVote,
  isVerdictHourReached,
  resolveDuelCampColors,
  validSponsorCampaign,
  validDuelContent,
  type SponsorCampaignStatus,
} from "./duels.ts";
import {
  DuelsRepository,
  type DuelVerdictCursor,
  type DuelRecord,
  type OfficialDuelSnapshot,
  type SponsorCampaignRecord,
} from "./duels.repository.ts";

const DEFAULT_DUEL_PAGE_SIZE = 10;
const MAX_DUEL_PAGE_SIZE = 50;

export interface CreateDuelInput {
  question: string;
  category: string;
  creatorAId: string;
  mediaAId: string;
  creatorBId: string;
  mediaBId: string;
  opensAt: string;
  votingClosesAt: string;
}

export interface CreateSponsorCampaignInput {
  brandName: string;
  duelId: string;
  startsAt: string;
  endsAt: string;
}

export interface UpdateSponsorCampaignInput {
  id: string;
  brandName?: string;
  startsAt?: string;
  endsAt?: string;
  status?: SponsorCampaignStatus;
}

@Injectable()
export class DuelsService {
  private readonly repository: DuelsRepository;
  private readonly media: MediaService;
  private readonly profiles: ProfilesService;
  private readonly challenges: ChallengesService;
  private readonly blocks: BlocksService;
  private readonly clock: Clock;

  constructor(
    repository: DuelsRepository,
    media: MediaService,
    profiles: ProfilesService,
    challenges: ChallengesService,
    blocks: BlocksService,
    @Inject(CLOCK) clock: Clock,
  ) {
    this.repository = repository;
    this.media = media;
    this.profiles = profiles;
    this.challenges = challenges;
    this.blocks = blocks;
    this.clock = clock;
  }

  async create(createdBy: string, input: CreateDuelInput) {
    const question = input.question.trim();
    const category = input.category.trim();
    if (!validDuelContent(question, category)) {
      throw new BadRequestException("La question ou la catégorie du duel est invalide.");
    }
    if (
      input.creatorAId === input.creatorBId ||
      input.mediaAId === input.mediaBId
    ) {
      throw new BadRequestException("Un duel exige deux créateurs et deux médias différents.");
    }
    const opensAt = new Date(input.opensAt);
    const closesAt = new Date(input.votingClosesAt);
    const schedule = createDuelSchedule(opensAt, closesAt);
    const now = this.clock.now();
    if (!schedule || opensAt <= now || schedule.verdictAt <= now) {
      throw new BadRequestException(
        "Le vote doit être programmé dans la même journée au Bénin, avec fermeture au plus tard à 20 h 55 et verdict à 21 h.",
      );
    }

    const [creatorA, creatorB] = await Promise.all([
      this.profiles.getProfile(input.creatorAId, createdBy),
      this.profiles.getProfile(input.creatorBId, createdBy),
    ]);
    if (!creatorA.verified || !creatorB.verified) {
      throw new ConflictException("Seuls les créateurs vérifiés invités par l’équipe peuvent participer à un duel.");
    }
    await Promise.all([
      this.media.requireApprovedOwned(input.creatorAId, [input.mediaAId]),
      this.media.requireApprovedOwned(input.creatorBId, [input.mediaBId]),
    ]);
    const colorA = creatorA.campColorId ?? "";
    const colorB = creatorB.campColorId ?? "";
    const [creatorACampColorId, creatorBCampColorId] = resolveDuelCampColors(
      isValidCampColorId(colorA) ? colorA : "lagoon",
      isValidCampColorId(colorB) ? colorB : "electric_blue",
      randomInt(0, 2) === 0,
    );

    const id = randomUUID();
    await this.repository.create({
      id,
      question,
      category,
      opensAt,
      closesAt,
      verdictAt: schedule.verdictAt,
      createdBy,
      creatorAId: input.creatorAId,
      creatorACampName: creatorA.campName ?? `Camp ${creatorA.name}`,
      creatorACampColorId,
      mediaAId: input.mediaAId,
      creatorBId: input.creatorBId,
      creatorBCampName: creatorB.campName ?? `Camp ${creatorB.name}`,
      creatorBCampColorId,
      mediaBId: input.mediaBId,
    });
    const created = await this.repository.find(id, null);
    if (!created) throw new NotFoundException("Le duel créé est introuvable.");
    return this.toResponse(created, null);
  }

  async regieList(): Promise<{ items: Array<Record<string, unknown>> }> {
    return { items: await this.repository.regieList(this.clock.now()) };
  }

  async page(viewerId: string | null, cursorInput?: string, limitInput = DEFAULT_DUEL_PAGE_SIZE) {
    const cursor = decodeDuelCursor(cursorInput);
    if (cursorInput && !cursor) throw new BadRequestException("Le curseur du fil est invalide.");
    if (!Number.isSafeInteger(limitInput) || limitInput < 1) {
      throw new BadRequestException("La taille de page doit être un entier positif.");
    }
    const limit = Math.min(limitInput, MAX_DUEL_PAGE_SIZE);
    const now = this.clock.now();
    const records = await this.repository.page(
      cursor,
      limit + 1,
      now,
      viewerId,
      viewerId ? await this.blocks.blockedIds(viewerId) : [],
    );
    const hasMore = records.length > limit;
    const items = await Promise.all(records.slice(0, limit).map((duel) => this.toResponse(duel, viewerId)));
    const last = records[Math.min(records.length, limit) - 1];
    return {
      items,
      nextCursor: hasMore && last
        ? encodeDuelCursor(
            { createdAt: last.createdAt, id: last.id },
            cursor?.itemsSinceLastSponsor ?? 0,
          )
        : null,
    };
  }

  async organicFeedPage(
    viewerId: string | null,
    cursorInput: string | undefined,
    limit: number,
    followedCreatorIds: string[] | null = null,
    forYou = false,
    snapshotAt?: Date,
  ) {
    const cursor = decodeDuelCursor(cursorInput);
    if (cursorInput && !cursor) throw new BadRequestException("Le curseur des duels du fil est invalide.");
    if (!Number.isSafeInteger(limit) || limit < 1 || limit > MAX_DUEL_PAGE_SIZE) {
        throw new BadRequestException("La taille de page du fil est invalide.");
    }
    const records = await this.repository.organicFeedPage(
      cursor,
      limit + 1,
      this.clock.now(),
      viewerId,
      viewerId ? await this.blocks.blockedIds(viewerId) : [],
      followedCreatorIds,
      forYou && viewerId !== null,
      snapshotAt,
    );
    return {
        items: await Promise.all(records.slice(0, limit).map((duel) => this.toResponse(duel, viewerId))),
        hasMore: records.length > limit,
    };
  }

  async feedStatus(viewerId: string): Promise<{
    remainingDuelsToVote: number;
    verdictsAvailable: boolean;
  }> {
    const now = this.clock.now();
    const excludedCreatorIds = await this.blocks.blockedIds(viewerId);
    const remainingDuelsToVote = await this.repository.countUnvotedFeedDuels(
      viewerId,
      now,
      excludedCreatorIds,
    );
    if (!isVerdictHourReached(now)) {
      return { remainingDuelsToVote, verdictsAvailable: false };
    }
    const verdictsAvailable = (await this.repository.countVerdictsForDay(
      beninActivityDay(now),
      now,
      excludedCreatorIds,
    )) > 0;
    return { remainingDuelsToVote: 0, verdictsAvailable };
  }

  async sponsoredFeedPage(viewerId: string | null, cursorInput: string | undefined, limit: number) {
    const cursor = decodeDuelCursor(cursorInput);
    if (cursorInput && !cursor) throw new BadRequestException("Le curseur sponsorisé du fil est invalide.");
    if (!Number.isSafeInteger(limit) || limit < 1 || limit > MAX_DUEL_PAGE_SIZE) {
        throw new BadRequestException("La taille de page du fil est invalide.");
    }
    const records = await this.repository.sponsoredFeedPage(
      cursor,
      limit + 1,
      this.clock.now(),
      viewerId,
      viewerId ? await this.blocks.blockedIds(viewerId) : [],
    );
    return {
        items: await Promise.all(records.slice(0, limit).map((duel) => this.toResponse(duel, viewerId))),
        hasMore: records.length > limit,
    };
  }

  async get(duelId: string, viewerId: string | null) {
    const duel = await this.repository.find(
      duelId,
      viewerId,
      viewerId ? await this.blocks.blockedIds(viewerId) : [],
    );
    if (!duel || duel.verdictAt <= this.clock.now()) throw new NotFoundException("Ce duel est introuvable.");
    return this.toResponse(duel, viewerId);
  }

  async verdictDuel(duelId: string, viewerId: string) {
    const duel = await this.repository.findForVerdict(
      duelId,
      viewerId,
      await this.blocks.blockedIds(viewerId),
      this.clock.now(),
    );
    if (!duel) throw new NotFoundException("Ce duel est introuvable.");
    return this.toVerdictResponse(duel);
  }

  async verdictsForDay(
    activityDay: string,
    viewerId: string,
    cursor: DuelVerdictCursor | null,
    limit: number,
  ) {
    const records = await this.repository.verdictsForDay(
      activityDay,
      cursor,
      limit + 1,
      viewerId,
      await this.blocks.blockedIds(viewerId),
      this.clock.now(),
    );
    const hasMore = records.length > limit;
    const items = await Promise.all(
      records.slice(0, limit).map((duel) => this.toVerdictResponse(duel)),
    );
    const last = records[Math.min(records.length, limit) - 1];
    return {
      items,
      nextCursor: hasMore && last ? { verdictAt: last.verdictAt, id: last.id } : null,
    };
  }


  async vote(
    identity: AuthenticatedIdentity,
    duelId: string,
    candidateId: string,
    idempotencyKeyInput: string | undefined,
  ) {
    const key = idempotencyKeyInput?.trim();
    if (!key || key.length < 8 || key.length > 128) {
      throw new BadRequestException("La clé d’idempotence doit contenir de 8 à 128 caractères.");
    }
    const now = this.clock.now();
    if (!isEligibleToVote(identity.accountVerified)) {
      throw new ForbiddenException("Un compte vérifié est nécessaire pour voter.");
    }
    const duel = await this.repository.find(
      duelId,
      identity.userId,
      await this.blocks.blockedIds(identity.userId),
    );
    if (!duel) throw new NotFoundException("Ce duel n’est pas disponible.");
    if (duel.candidates.some((candidate) => candidate.id === identity.userId)) {
      throw new ForbiddenException("Tu ne peux pas voter sur ton propre duel.");
    }
    if (!duel.candidates.some((candidate) => candidate.id === candidateId)) {
      throw new BadRequestException("Le candidat choisi ne participe pas à ce duel.");
    }
    if (!isDuelVoteOpen({ opensAt: duel.opensAt, closesAt: duel.closesAt, verdictAt: duel.verdictAt }, now)) {
      throw new ConflictException("La période de vote n’est pas ouverte.");
    }

    const receipt = await this.repository.transaction(async (tx) => {
      const saved = await this.repository.recordVoteInTransaction(tx, {
        duelId,
        voterId: identity.userId,
        deviceId: identity.deviceId,
        candidateId,
        idempotencyKey: key,
      });
      await this.challenges.recordDailyQuestActionInTransaction(tx, {
        userId: identity.userId,
        activityDay: beninActivityDay(saved.createdAt),
        kind: "vote",
        sourceType: "duel_vote",
        sourceId: duelId,
      });
      return saved;
    });
    const updated = await this.repository.find(duelId, identity.userId);
    if (!updated) throw new NotFoundException("Ce duel n’est plus disponible.");
    const response = await this.toResponse(updated, identity.userId);
    return {
      duelId,
      selectedCandidateId: receipt.candidateId,
      receipt: {
        id: receipt.id,
        number: receipt.receiptNumber,
        time: receipt.createdAt,
      },
      voterCount: response.voterCount,
      trend: response.trend,
    };
  }

  async pronostic(identity: AuthenticatedIdentity, duelId: string, candidateId: string) {
    if (!identity.accountVerified) {
      throw new ForbiddenException("Un compte vérifié est nécessaire pour pronostiquer.");
    }
    const now = this.clock.now();
    const duel = await this.repository.find(
      duelId,
      identity.userId,
      await this.blocks.blockedIds(identity.userId),
    );
    if (!duel) throw new NotFoundException("Ce duel n’est pas disponible.");
    if (duel.candidates.some((candidate) => candidate.id === identity.userId)) {
      throw new ForbiddenException("Tu ne peux pas pronostiquer sur ton propre duel.");
    }
    if (!duel.candidates.some((candidate) => candidate.id === candidateId)) {
      throw new BadRequestException("Le candidat choisi ne participe pas à ce duel.");
    }
    const pronostic = await this.repository.transaction(async (tx) => {
      const saved = await this.repository.recordPronosticInTransaction(tx, {
        duelId,
        userId: identity.userId,
        candidateId,
        now,
      });
      await this.challenges.recordDailyQuestActionInTransaction(tx, {
        userId: identity.userId,
        activityDay: beninActivityDay(saved.createdAt),
        kind: "prediction",
        sourceType: "duel_prediction",
        sourceId: duelId,
      });
      return saved;
    });
    return { duelId, candidateId: pronostic.candidateId, recorded: true };
  }

  seasonVoterIdsInTransaction(tx: DatabaseTransaction, duelId: string): Promise<string[]> {
    return this.repository.seasonVoterIdsInTransaction(tx, duelId);
  }

  dueVerdictIds(now: Date): Promise<string[]> {
    return this.repository.dueVerdictDuelIds(now);
  }

  verdictParticipantsForDay(activityDay: string): Promise<string[]> {
    return this.repository.verdictParticipantsForDay(activityDay);
  }

  officialSnapshotInTransaction(
    tx: DatabaseTransaction,
    duelId: string,
    now: Date,
  ): Promise<OfficialDuelSnapshot> {
    return this.repository.officialSnapshotInTransaction(tx, duelId, now);
  }

  markCompletedInTransaction(tx: DatabaseTransaction, duelId: string): Promise<void> {
    return this.repository.markDuelCompletedInTransaction(tx, duelId);
  }

  seasonParticipantsInTransaction(
    tx: DatabaseTransaction,
    duelId: string,
  ): Promise<{ creatorAId: string; creatorBId: string } | null> {
    return this.repository.seasonParticipantsInTransaction(tx, duelId);
  }

  async sponsorCampaigns(): Promise<SponsorCampaignRecord[]> {
    return this.repository.listSponsorCampaigns();
  }

  async createSponsorCampaign(createdBy: string, input: CreateSponsorCampaignInput) {
    const brandName = input.brandName.trim();
    const startsAt = new Date(input.startsAt);
    const endsAt = new Date(input.endsAt);
    const now = this.clock.now();
    if (!validSponsorCampaign(brandName, startsAt, endsAt, "planned", now)) {
      throw new BadRequestException("La marque et la période de diffusion de la campagne sont invalides.");
    }
    return this.repository.createSponsorCampaign({
      id: randomUUID(),
      brandName,
      duelId: input.duelId,
      startsAt,
      endsAt,
      createdBy,
    });
  }

  async updateSponsorCampaign(input: UpdateSponsorCampaignInput) {
    if (
      input.brandName === undefined &&
      input.startsAt === undefined &&
      input.endsAt === undefined &&
      input.status === undefined
    ) {
      throw new BadRequestException("Indique au moins un champ à modifier.");
    }
    const current = await this.repository.sponsorCampaign(input.id);
    if (!current) throw new NotFoundException("Cette campagne est introuvable.");

    const brandName = input.brandName?.trim() ?? current.brandName;
    const startsAt = input.startsAt ? new Date(input.startsAt) : current.startsAt;
    const endsAt = input.endsAt ? new Date(input.endsAt) : current.endsAt;
    const status = input.status ?? current.status;
    const now = this.clock.now();
    if (!validSponsorCampaign(brandName, startsAt, endsAt, status, now)) {
      throw new BadRequestException("Les informations ou l’état de la campagne sont incompatibles avec sa période.");
    }
    return this.repository.updateSponsorCampaign({
      id: input.id,
      brandName,
      startsAt,
      endsAt,
      status,
    });
  }

  private async toResponse(duel: DuelRecord, viewerId: string | null) {
    const avatarMediaIds = [...new Set(
      duel.candidates
        .map((candidate) => candidate.avatarMediaId)
        .filter((id): id is string => typeof id === "string"),
    )];
    const [media, avatars] = await Promise.all([
      this.media.approvedVariants(duel.candidates.map((candidate) => candidate.mediaId)),
      avatarMediaIds.length ? this.media.displayVariants(avatarMediaIds) : [],
    ]);
    const mediaById = new Map(media.map((item) => [item.mediaId, item]));
    const avatarById = new Map<string, string>();
    for (const item of avatars) {
      if (item?.variants.image) avatarById.set(item.mediaId, item.variants.image);
    }
    const now = this.clock.now();
    const state = now < duel.opensAt ? "scheduled" : now < duel.closesAt ? "open" : "closed";
    const hasVoted = duel.voteCandidateId !== null;
    const total = duel.votesA + duel.votesB;
    return {
      id: duel.id,
      createdAt: duel.createdAt,
      question: duel.question,
      category: duel.category,
      state,
      opensAt: duel.opensAt,
      votingClosesAt: duel.closesAt,
      verdictAt: duel.verdictAt,
      launchedBy: await this.repository.launchedBy(duel.id),
      voterCount: duel.voterCount,
      selectedCandidateId: hasVoted ? duel.voteCandidateId : null,
      trend: viewerId && hasVoted && total > 0
        ? {
            campAPercentage: Math.round(duel.votesA * 100 / total),
            campBPercentage: Math.round(duel.votesB * 100 / total),
          }
        : null,
      pronosticCandidateId: viewerId ? duel.pronosticCandidateId : null,
      sponsored: duel.sponsorBrandName !== null,
      sponsorBrandName: duel.sponsorBrandName,
      ...(duel.feedRank === undefined ? {} : { feedRank: duel.feedRank }),
      ...(duel.rankingScore === undefined ? {} : { rankingScore: duel.rankingScore }),
      candidates: duel.candidates.map((candidate) => ({
        id: candidate.id,
        name: candidate.name,
        camp: candidate.side,
        campName: candidate.campName,
        campColorId: candidate.campColorId,
        profilePictureUrl: candidate.avatarMediaId
          ? avatarById.get(candidate.avatarMediaId) ?? null
          : null,
        media: mediaById.get(candidate.mediaId),
      })),
    };
  }

  private async toVerdictResponse(duel: DuelRecord) {
    const avatarMediaIds = [...new Set(
      duel.candidates
        .map((candidate) => candidate.avatarMediaId)
        .filter((id): id is string => typeof id === "string"),
    )];
    const [media, avatars] = await Promise.all([
      this.media.approvedVariants(duel.candidates.map((candidate) => candidate.mediaId)),
      avatarMediaIds.length ? this.media.displayVariants(avatarMediaIds) : [],
    ]);
    const mediaById = new Map(media.map((item) => [item.mediaId, item]));
    const avatarById = new Map<string, string>();
    for (const item of avatars) {
      if (item?.variants.image) avatarById.set(item.mediaId, item.variants.image);
    }
    const response = {
      id: duel.id,
      question: duel.question,
      category: duel.category,
      votingClosesAt: duel.closesAt,
      verdictAt: duel.verdictAt,
      candidates: duel.candidates.map((candidate) => ({
        id: candidate.id,
        name: candidate.name,
        camp: candidate.side,
        campName: candidate.campName,
        campColorId: candidate.campColorId,
        profilePictureUrl: candidate.avatarMediaId
          ? avatarById.get(candidate.avatarMediaId) ?? null
          : null,
        media: mediaById.get(candidate.mediaId) ?? null,
      })),
    };
    Object.defineProperty(response, VERDICT_VOTE_CANDIDATE_ID, {
      value: duel.voteCandidateId,
      enumerable: false,
    });
    return response;
  }
}
