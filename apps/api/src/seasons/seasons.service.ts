import {
  BadRequestException,
  ConflictException,
  Inject,
  Injectable,
  NotFoundException,
  ServiceUnavailableException,
} from "@nestjs/common";
import { randomUUID } from "node:crypto";
import { CLOCK, type Clock } from "../clock.ts";
import type { DatabaseTransaction } from "../db/database.ts";
import { BattlesService } from "../battle/battles.service.ts";
import { DuelsService } from "../duels/duels.service.ts";
import { ProfilesService } from "../profiles/profiles.service.ts";
import {
  compareTribeStanding,
  createSeasonBracket,
  decodeSeasonMatchCursor,
  decodeSeasonVoterCursor,
  encodeSeasonMatchCursor,
  encodeSeasonVoterCursor,
} from "./seasons.ts";
import { SeasonsRepository } from "./seasons.repository.ts";

const MAX_MATCH_PAGE_SIZE = 50;

@Injectable()
export class SeasonsService {
  private readonly repository: SeasonsRepository;
  private readonly profiles: ProfilesService;
  private readonly battles: BattlesService;
  private readonly duels: DuelsService;
  private readonly clock: Clock;

  constructor(
    repository: SeasonsRepository,
    profiles: ProfilesService,
    battles: BattlesService,
    duels: DuelsService,
    @Inject(CLOCK) clock: Clock,
  ) {
    this.repository = repository;
    this.profiles = profiles;
    this.battles = battles;
    this.duels = duels;
    this.clock = clock;
  }

  async createSeason(input: {
    name: string;
    startsAt: string;
    endsAt: string;
    participantIds: string[];
    roundSchedule: string[];
    createdBy: string;
  }) {
    const name = input.name.trim();
    const startsAt = new Date(input.startsAt);
    const endsAt = new Date(input.endsAt);
    const schedule = input.roundSchedule.map((value) => new Date(value));
    if (
      name.length < 1 ||
      name.length > 120 ||
      !Number.isFinite(startsAt.getTime()) ||
      !Number.isFinite(endsAt.getTime()) ||
      startsAt <= this.clock.now() ||
      startsAt >= endsAt ||
      schedule.some((date) => !Number.isFinite(date.getTime()) || date < startsAt || date > endsAt)
    ) {
      throw new BadRequestException("Les informations ou le calendrier de la saison sont invalides.");
    }
    let bracket: ReturnType<typeof createSeasonBracket>;
    try {
      bracket = createSeasonBracket(input.participantIds, schedule);
    } catch (error) {
      if (error instanceof RangeError) throw new BadRequestException(error.message);
      throw error;
    }
    await this.profiles.ensureCreatorTribes(input.participantIds);
    return this.repository.createSeason({
      id: randomUUID(),
      name,
      startsAt,
      endsAt,
      createdBy: input.createdBy,
      participantIds: input.participantIds,
      matches: bracket.map((match) => ({ ...match, id: randomUUID() })),
    });
  }

  async getSeason(id: string) {
    const season = await this.repository.season(id);
    if (!season) throw new NotFoundException("Cette saison est introuvable.");
    return season;
  }

  async matchesPage(
    seasonId: string,
    viewerId: string,
    cursorInput: string | undefined,
    limitInput: number,
  ) {
    await this.getSeason(seasonId);
    if (!Number.isSafeInteger(limitInput) || limitInput < 1) {
      throw new BadRequestException("La taille de page doit être un entier positif.");
    }
    const cursor = decodeSeasonMatchCursor(cursorInput);
    if (cursorInput && !cursor) throw new BadRequestException("Le curseur des matches est invalide.");
    const limit = Math.min(limitInput, MAX_MATCH_PAGE_SIZE);
    const page = await this.repository.matchesPage(seasonId, cursor, limit);
    const creatorIds = [
      ...new Set(
        page.items.flatMap((match) =>
          [match.creatorAId, match.creatorBId, match.winnerId].filter((id): id is string => id !== null),
        ),
      ),
    ];
    const profiles = await Promise.all(
      creatorIds.map(async (creatorId) => [creatorId, await this.profiles.getProfile(creatorId, viewerId)] as const),
    );
    const names = new Map(profiles.map(([creatorId, profile]) => [creatorId, profile.name]));
    const last = page.items.at(-1);
    return {
      items: page.items.map((match) => ({
        ...match,
        creatorA: match.creatorAId ? { id: match.creatorAId, name: names.get(match.creatorAId) } : null,
        creatorB: match.creatorBId ? { id: match.creatorBId, name: names.get(match.creatorBId) } : null,
        winner: match.winnerId ? { id: match.winnerId, name: names.get(match.winnerId) } : null,
      })),
      nextCursor:
        page.hasMore && last
          ? encodeSeasonMatchCursor({ round: last.round, position: last.position })
          : null,
    };
  }

  async tribeRanking(seasonId: string) {
    const season = await this.getSeason(seasonId);
    const participants = await this.repository.seasonParticipants(seasonId);
    const tribes = await this.profiles.creatorTribes(participants);
    const battleIds = await this.repository.battleIdsForSeason(seasonId);
    const metrics = await this.battles.seasonActivityMetrics(battleIds);
    const byCreator = new Map(metrics.map((metric) => {
      const energy = Number(metric.energy);
      if (!Number.isSafeInteger(energy) || energy < 0) {
        throw new ServiceUnavailableException("Le total d’énergie de la saison dépasse la plage prise en charge.");
      }
      return [metric.creatorId, { activeSupporters: metric.activeSupporters, energy }] as const;
    }));
    const byTribe = new Map(tribes.map((tribe) => [tribe.creatorId, tribe]));
    const entries = participants.map((creatorId) => ({
      creatorId,
      tribeName: byTribe.get(creatorId)!.name,
      activeSupporters: byCreator.get(creatorId)?.activeSupporters ?? 0,
      energy: byCreator.get(creatorId)?.energy ?? 0,
    }));
    entries.sort((left, right) => compareTribeStanding(left, right) || left.creatorId.localeCompare(right.creatorId));
    let rank = 0;
    let previous: typeof entries[number] | null = null;
    const ranked = entries.map((entry, index) => {
      if (
        previous === null ||
        previous.activeSupporters !== entry.activeSupporters ||
        previous.energy !== entry.energy
      ) {
        rank = index + 1;
      }
      previous = entry;
      return { rank, ...entry };
    });
    return { seasonId: season.id, items: ranked };
  }

  async voterCreditsPage(seasonId: string, cursorInput: string | undefined, limitInput: number) {
    await this.getSeason(seasonId);
    if (!Number.isSafeInteger(limitInput) || limitInput < 1) {
      throw new BadRequestException("La taille de page doit être un entier positif.");
    }
    const cursor = decodeSeasonVoterCursor(cursorInput);
    if (cursorInput && !cursor) throw new BadRequestException("Le curseur du générique est invalide.");
    const limit = Math.min(limitInput, MAX_MATCH_PAGE_SIZE);
    const page = await this.repository.voterCreditsPage(seasonId, cursor, limit);
    const last = page.items.at(-1);
    return {
      items: page.items.map(({ displayName, creditedAt }) => ({ displayName, creditedAt })),
      nextCursor: page.hasMore && last ? encodeSeasonVoterCursor(last.userId) : null,
    };
  }

  attachBattleInTransaction(tx: DatabaseTransaction, matchId: string, battleId: string): Promise<boolean> {
    return this.attachEventInTransaction(tx, matchId, battleId, "battle");
  }

  attachDuelInTransaction(tx: DatabaseTransaction, matchId: string, duelId: string): Promise<boolean> {
    return this.attachEventInTransaction(tx, matchId, duelId, "duel");
  }

  startMatchInTransaction(tx: DatabaseTransaction, matchId: string): Promise<boolean> {
    return this.repository.startMatchInTransaction(tx, matchId, this.clock.now());
  }

  applySeasonOutcomeInTransaction(
    tx: DatabaseTransaction,
    input: {
      seasonId: string;
      matchId: string;
      sourceType: "battle" | "duel";
      sourceId: string;
      winnerId: string;
    },
  ): Promise<boolean> {
    return this.applyOutcomeWithCredits(tx, { ...input, abandonedCreatorId: null });
  }

  async applyOutcomeForEventInTransaction(
    tx: DatabaseTransaction,
    input: {
      sourceType: "battle" | "duel";
      sourceId: string;
      winnerId: string;
    },
  ): Promise<boolean> {
    const match = await this.repository.matchForEventInTransaction(tx, input.sourceType, input.sourceId);
    if (!match) return false;
    return this.applyOutcomeWithCredits(tx, {
      ...match,
      ...input,
      abandonedCreatorId: null,
    });
  }

  private async applyOutcomeWithCredits(
    tx: DatabaseTransaction,
    input: {
      seasonId: string;
      matchId: string;
      sourceType: "battle" | "duel" | "abandonment";
      sourceId: string;
      winnerId: string | null;
      abandonedCreatorId: string | null;
    },
  ): Promise<boolean> {
    const voterIds =
      input.sourceType === "battle"
        ? await this.battles.seasonVoterIdsInTransaction(tx, input.sourceId)
        : input.sourceType === "duel"
          ? await this.duels.seasonVoterIdsInTransaction(tx, input.sourceId)
          : [];
    const voterCredits = await this.profiles.displayNamesInTransaction(tx, voterIds);
    return this.repository.applyOutcomeInTransaction(tx, {
      ...input,
      voterCredits,
    });
  }

  applyConfirmedAbandonmentInTransaction(
    tx: DatabaseTransaction,
    input: {
      seasonId: string;
      matchId: string;
      sourceId: string;
      abandonedCreatorId: string;
    },
  ): Promise<boolean> {
    return this.applyOutcomeWithCredits(tx, {
      ...input,
      sourceType: "abandonment",
      winnerId: null,
      abandonedCreatorId: input.abandonedCreatorId,
    });
  }

  private async attachEventInTransaction(
    tx: DatabaseTransaction,
    matchId: string,
    eventId: string,
    eventType: "battle" | "duel",
  ): Promise<boolean> {
    const match = await this.repository.matchParticipantsInTransaction(tx, matchId);
    const event =
      eventType === "battle"
        ? await this.battles.seasonParticipantsInTransaction(tx, eventId)
        : await this.duels.seasonParticipantsInTransaction(tx, eventId);
    if (
      !match ||
      !event ||
      event.creatorAId !== match.creatorAId ||
      event.creatorBId !== match.creatorBId
    ) {
      throw new ConflictException("Les créateurs de l’événement ne correspondent pas au match de saison.");
    }
    return eventType === "battle"
      ? this.repository.attachBattleInTransaction(tx, matchId, eventId)
      : this.repository.attachDuelInTransaction(tx, matchId, eventId);
  }
}
