import type { ArenaEvent, Moment, OfficialEvent, Side } from "@arene/contracts";
import {
  ConflictException,
  HttpException,
  Inject,
  Injectable,
  NotFoundException,
  ServiceUnavailableException,
  type OnModuleDestroy,
  type OnModuleInit,
} from "@nestjs/common";
import { randomUUID } from "node:crypto";
import { Subject } from "rxjs";
import { CLOCK, type Clock } from "../clock.ts";
import { CONFIG, type AppConfig } from "../config.ts";
import { isUniqueViolation } from "../db/database.ts";
import type { DatabaseTransaction } from "../db/database.ts";
import { WalletService } from "../wallet/wallet.service.ts";
import { BlocksService } from "../moderation/blocks.service.ts";
import { ProfilesService } from "../profiles/profiles.service.ts";
import { NotificationsService } from "../notifications/push-sender.ts";
import { isValidCampColorId } from "../profiles/profiles.ts";
import {
  Battle,
  type BattleCampIdentity,
  type BattleTruthPreview,
  type ConfirmedGift,
  type GiftMutationSnapshot,
  type VoteRefusal,
  type Voter,
} from "./battle.ts";
import {
  BattleRepository,
  type PublicUpcomingBattle,
  type SeasonActivityMetric,
} from "./battle.repository.ts";
import { RuleViolation } from "./errors.ts";
import type { RoundResult } from "./scoring.ts";

export interface CreateBattle {
  creators: Record<Side, string>;
  jurors: string[];
  specialEvent: boolean;
  finalTierMinSupporters: number;
  scheduledAt?: Date | null;
}

/** Réponse à un vote. RETRY : la base n'a pas pu l'enregistrer, le vote n'existe pas. */
export type VoteAck = { accepted: true } | { accepted: false; reason: VoteRefusal | "RETRY" };

export interface BattleBroadcast {
  battleId: string;
  event: ArenaEvent;
}

interface LiveBattle {
  battle: Battle;
  energySupporters: Record<Side, Set<string>>;
  /** Dernier numéro enregistré en base, donc diffusé. */
  persistedSeq: number;
  /** Écritures en chaîne : les événements partent en base dans l'ordre, une fois chacun. */
  flushing: Promise<void>;
  /** Votes acceptés par le moteur, en cours d'écriture en base. */
  pendingVotes: Set<Promise<unknown>>;
  /** Présences acceptées par le moteur, en cours d'écriture en base. */
  pendingWatches: Map<string, { userId: string; write: Promise<void> }>;
  /** Sérialise les écritures officielles du direct. */
  battleOperation: Promise<void> | null;
}

/**
 * Relie le moteur de bataille (en mémoire) à PostgreSQL et au temps réel.
 *
 * Règle d'or : un événement officiel n'est diffusé qu'après avoir été enregistré, et un vote n'est
 * confirmé au spectateur qu'une fois écrit (contraintes d'unicité en base). Si la base est
 * indisponible, les événements restent en attente et le minuteur réessaie, dans l'ordre.
 *
 * Une bataille en cours est explicitement interrompue au redémarrage ; elle n'est jamais réouverte ni
 * reprise à partir d'un état incomplet.
 */
@Injectable()
export class BattlesService implements OnModuleInit, OnModuleDestroy {
  /** Événements prêts à diffuser : officiels (enregistrés) et éphémères (ticks d'énergie). */
  readonly broadcasts = new Subject<BattleBroadcast>();

  private readonly live = new Map<string, LiveBattle>();
  private readonly repository: BattleRepository;
  private readonly wallet: WalletService;
  private readonly blocks: BlocksService;
  private readonly profiles: ProfilesService;
  private readonly notifications: NotificationsService;
  private readonly clock: Clock;
  private readonly config: AppConfig;
  private timer: NodeJS.Timeout | undefined;
  private ticking = false;

  constructor(
    repository: BattleRepository,
    wallet: WalletService,
    blocks: BlocksService,
    profiles: ProfilesService,
    notifications: NotificationsService,
    @Inject(CLOCK) clock: Clock,
    @Inject(CONFIG) config: AppConfig,
  ) {
    this.repository = repository;
    this.wallet = wallet;
    this.blocks = blocks;
    this.profiles = profiles;
    this.notifications = notifications;
    this.clock = clock;
    this.config = config;
  }

  async onModuleInit(): Promise<void> {
    if (this.config.nodeEnv !== "test") await this.recoverInterruptedBattles();
    if (this.config.tickMs > 0) this.timer = setInterval(() => void this.tick(), this.config.tickMs);
  }

  recoverInterruptedBattles(): Promise<string[]> {
    return this.repository.interruptInFlightBattles(this.clock.now());
  }

  onModuleDestroy(): void {
    clearInterval(this.timer);
  }

  async create(input: CreateBattle): Promise<string> {
    if (input.scheduledAt && input.scheduledAt <= this.clock.now()) {
      throw new ConflictException("L’heure du direct doit être dans le futur.");
    }
    const id = randomUUID();
    const ids = [...new Set(Object.values(input.creators).filter(isUuid))];
    const profiles = await this.profiles.campIdentities(ids);
    const profileById = new Map(profiles.map((profile) => [profile.creatorId, profile]));
    const campIdentities = {
      A: this.resolveCampIdentity(input.creators.A, "A", profileById.get(input.creators.A)),
      B: this.resolveCampIdentity(input.creators.B, "B", profileById.get(input.creators.B)),
    } satisfies Record<Side, BattleCampIdentity>;
    const battle = new Battle({
      battleId: id,
      ...input,
      campIdentities,
      now: () => this.clock.now(),
    });
    await this.repository.createBattle({
      id,
      ...input,
      scheduledAt: input.scheduledAt ?? null,
      status: battle.currentStatus,
    });
    this.live.set(id, {
      battle,
      energySupporters: { A: new Set(), B: new Set() },
      persistedSeq: 0,
      flushing: Promise.resolve(),
      pendingVotes: new Set(),
      pendingWatches: new Map(),
      battleOperation: null,
    });
    return id;
  }

  private resolveCampIdentity(
    creatorId: string,
    side: Side,
    profile: {
      creatorName: string;
      campName: string | null;
      campColorId: string | null;
    } | undefined,
  ): BattleCampIdentity {
    const creatorName = profile?.creatorName ?? creatorId;
    const colorId = profile?.campColorId ?? (side === "A" ? "lagoon" : "electric_blue");
    if (!isValidCampColorId(colorId)) {
      throw new ConflictException("La couleur enregistrée pour ce camp est invalide.");
    }
    return {
      creatorName,
      campName: profile?.campName ?? `Camp ${creatorName}`,
      campColorId: colorId,
    };
  }

  dueVerdictIds(): Promise<string[]> {
    return this.repository.dueVerdictBattleIds();
  }

  officialSnapshotInTransaction(tx: DatabaseTransaction, battleId: string) {
    return this.repository.officialSnapshotInTransaction(tx, battleId);
  }

  voteCountsInTransaction(tx: DatabaseTransaction, battleId: string) {
    return this.repository.voteCountsInTransaction(tx, battleId);
  }

  verdictContextInTransaction(tx: DatabaseTransaction, battleId: string) {
    return this.repository.verdictContextInTransaction(tx, battleId);
  }

  previewTruth(id: string): BattleTruthPreview {
    return this.get(id).battle.previewTruth();
  }

  // ---------------------------------------------------------------- commandes de la régie

  openPreparation(id: string) {
    return this.command(id, (b) => b.openPreparation());
  }
  async start(id: string): Promise<void> {
    const live = this.live.get(id);
    if (live?.battle.currentStatus !== "LIVE") await this.command(id, (battle) => battle.start());
    const context = await this.repository.findVideoContext(id);
    if (!context) throw new NotFoundException("Cette bataille est introuvable.");
    const creators = [...new Set([context.creatorAId, context.creatorBId])];
    const identities = await this.profiles.campIdentities(creators.filter(isUuid));
    const creatorNames = new Map(identities.map((identity) => [identity.creatorId, identity.creatorName]));
    const names = creators.map((creatorId) => creatorNames.get(creatorId) ?? creatorId);
    const body = `${names.join(" contre ")} : c’est parti, en direct.`;
    const recipients = new Map<string, string | undefined>();
    for (const creatorId of creators) {
      if (!isUuid(creatorId)) continue;
      for (const followerId of await this.profiles.followerIds(creatorId)) {
        recipients.set(followerId, creatorId);
      }
    }
    for (const recipientId of await this.repository.reminderRecipientIds(id, creators)) {
      recipients.set(recipientId, creators.find(isUuid));
    }
    for (const [recipientId, sourceUserId] of recipients) {
      await this.notifications.notify({
        recipientId,
        ...(sourceUserId ? { sourceUserId } : {}),
        eventKey: `live:${id}:${recipientId}`,
        category: "live",
        title: "Le direct est lancé",
        body,
        routeType: "battle",
        routeId: id,
      });
    }
  }

  async addReminder(battleId: string, userId: string): Promise<boolean> {
    return this.repository.addReminder(battleId, userId);
  }
  startRound(id: string) {
    return this.command(id, (b) => b.startRound());
  }
  startPerformance(id: string, side: Side) {
    return this.command(id, (b) => b.startPerformance(side));
  }
  openVote(id: string) {
    return this.command(id, (b) => b.openVote());
  }
  reveal(id: string): Promise<RoundResult> {
    return this.command(id, (b) => b.reveal());
  }
  pause(id: string, reason: string) {
    return this.command(id, (b) => b.pause(reason));
  }
  resume(id: string) {
    return this.command(id, (b) => b.resume());
  }
  replay(id: string) {
    return this.command(id, (b) => b.replay());
  }
  triggerMoment(id: string, moment: Moment) {
    return this.command(id, (b) => b.triggerMoment(moment));
  }
  /** Fin de la bataille : elle quitte la mémoire, son journal reste lisible en base. */
  async end(id: string): Promise<void> {
    await this.command(id, (b) => b.end());
    this.live.delete(id);
  }
  /** Cadeau dont le paiement est déjà vérifié (en attendant la boutique : outil de développement). */
  confirmGift(id: string, gift: ConfirmedGift) {
    const live = this.get(id);
    return this.command(id, (battle) => {
      const result = battle.confirmGift(gift);
      live.energySupporters[gift.side].add(gift.donorId);
      return result;
    });
  }

  async sendGiftFromInventory(
    battleId: string,
    input: {
      userId: string;
      accountVerified: boolean;
      idempotencyKey: string;
      giftId: string;
      side: Side;
    },
  ) {
    const live = this.live.get(battleId);
    if (!live) {
      try {
        const send = await this.wallet.sendGiftFromInventory(
          { ...input, battleId, eventSeq: 1 },
          async () => {
            throw new NotFoundException(`Bataille inconnue ou terminée : ${battleId}`);
          },
        );
        return {
          transaction: send.entry,
          replay: send.replay,
          energyGain: send.energyGain,
          eventSeq: send.eventSeq,
        };
      } catch (error) {
        if (error instanceof HttpException || error instanceof RuleViolation) throw error;
        console.error(`Rejeu du cadeau impossible (bataille ${battleId})`, error);
        throw new ServiceUnavailableException("Le reçu du cadeau ne peut pas être vérifié pour le moment.");
      }
    }

    const context = await this.repository.findVideoContext(battleId);
    if (!context) throw new NotFoundException(`Bataille inconnue ou terminée : ${battleId}`);
    const creatorIds = [context.creatorAId, context.creatorBId].filter(isUuid);
    const release = await this.lockBattle(live);

    let mutation: GiftMutationSnapshot | null = null;
    let supporterAlreadyCounted = false;
    let committedEvents: readonly OfficialEvent[] = [];
    try {
      await this.waitForVotes(live);
      await this.flush(battleId, live);
      const send = await this.wallet.sendGiftFromInventory(
        { ...input, battleId, eventSeq: live.battle.lastSeq + 1 },
        async (tx, gift, receipt) => {
          for (const creatorId of creatorIds) {
            if (await this.blocks.areBlockedInTransaction(tx, input.userId, creatorId)) {
              throw new NotFoundException("Cette bataille est inaccessible.");
            }
          }
          await this.repository.assertLiveInTransaction(tx, battleId);
          if (live.battle.currentStatus !== "LIVE") {
            throw new ConflictException("Cette bataille n’est pas active.");
          }
          const donorName = await this.repository.donorNameInTransaction(tx, input.userId);

          mutation = live.battle.captureGiftMutation(input.side);
          supporterAlreadyCounted = live.energySupporters[input.side].has(input.userId);
          live.battle.confirmGift({
            giftId: gift.id,
            side: input.side,
            donorId: input.userId,
            donorName,
            itemCode: gift.id,
            giftTier: "STANDARD",
            energyGain: receipt.energyGain,
          });
          live.energySupporters[input.side].add(input.userId);
          committedEvents = live.battle.eventsAfter(live.persistedSeq);
          if (committedEvents[0]?.seq !== receipt.eventSeq) {
            throw new ConflictException("La séquence des événements de la bataille a changé.");
          }
          const supporters = {
            A: [...live.energySupporters.A],
            B: [...live.energySupporters.B],
          };
          await this.repository.appendEventsInTransaction(
            tx,
            battleId,
            committedEvents,
            live.battle.energyTotals,
            supporters,
          );
          await this.repository.persistEnergyInTransaction(
            tx,
            battleId,
            live.battle.energyTotals,
            supporters,
          );
        },
      );

      if (!send.replay && committedEvents.length > 0) {
        live.persistedSeq = committedEvents.at(-1)?.seq ?? live.persistedSeq;
        for (const event of committedEvents) this.broadcasts.next({ battleId, event });
      }
      return {
        transaction: send.entry,
        replay: send.replay,
        energyGain: send.energyGain,
        eventSeq: send.eventSeq,
      };
    } catch (error) {
      if (mutation) {
        live.battle.restoreGiftMutation(input.side, mutation);
        if (!supporterAlreadyCounted) live.energySupporters[input.side].delete(input.userId);
      }
      if (error instanceof HttpException || error instanceof RuleViolation) throw error;
      console.error(`Cadeau non enregistré (bataille ${battleId})`, error);
      throw new ServiceUnavailableException("Le cadeau n’a pas été enregistré : réessaie.");
    } finally {
      release();
    }
  }

  /** Nombre de personnes distinctes ayant contribué à l'énergie, jamais calculé à partir des votes. */
  audienceSupporterCounts(id: string): { A: number; B: number } | null {
    const live = this.live.get(id);
    if (!live || live.battle.currentStatus !== "LIVE") return null;
    return { A: live.energySupporters.A.size, B: live.energySupporters.B.size };
  }

  /** Note d'un juré : validée par le moteur, puis enregistrée (un juré peut corriger jusqu'au résultat). */
  async submitJuryScore(id: string, jurorId: string, scoreA: number, scoreB: number): Promise<void> {
    const live = this.get(id);
    live.battle.submitJuryScore(jurorId, scoreA, scoreB);
    try {
      await this.repository.saveJuryScore(id, live.battle.currentRound, jurorId, scoreA, scoreB, this.clock.now());
    } catch (error) {
      console.error(`Note du juré ${jurorId} non enregistrée (bataille ${id})`, error);
      throw new ServiceUnavailableException("Note non enregistrée : la base ne répond pas, renvoyer la note.");
    }
  }

  // ---------------------------------------------------------------- actions des spectateurs

  async markWatching(id: string, voter: Voter, side: Side): Promise<boolean> {
    if (await this.isBlockedFromBattle(voter.userId, id)) throw new NotFoundException("Cette bataille est introuvable.");
    const live = this.get(id);
    const { battle } = live;
    const round = battle.currentRound;
    const key = `${round}:${voter.userId}:${side}`;
    const pending = live.pendingWatches.get(key);
    if (pending) {
      await pending.write;
      return true;
    }

    const alreadyWatching = battle.isWatching(voter.userId, side);
    if (!battle.markWatching(voter.userId, side)) return false;
    if (alreadyWatching) return true;

    const write = this.repository.recordSpectatorWatch(id, round, voter, side, this.clock.now());
    live.pendingWatches.set(key, { userId: voter.userId, write });
    try {
      await write;
      return true;
    } catch (error) {
      battle.unmarkWatching(voter.userId, side);
      console.error(`Présence non enregistrée (bataille ${id})`, error);
      throw new ServiceUnavailableException("Présence non enregistrée : réessaie.");
    } finally {
      live.pendingWatches.delete(key);
    }
  }

  async eligiblePeopleJurySpectators(id: string): Promise<string[]> {
    if (!this.live.has(id) && !(await this.repository.battleExists(id))) {
      throw new NotFoundException("Cette bataille est introuvable.");
    }
    return this.repository.eligiblePeopleJurySpectators(id);
  }

  /**
   * Le moteur décide (règles et doublons en mémoire, sans attente), puis la base confirme : ses
   * contraintes d'unicité sont le dernier mot. Si l'écriture échoue, le vote est retiré du moteur.
   */
  async submitVote(id: string, voter: Voter, side: Side): Promise<VoteAck> {
    if (await this.isBlockedFromBattle(voter.userId, id)) throw new NotFoundException("Cette bataille est introuvable.");
    const live = this.get(id);
    while (true) {
      const pendingWatches = [...live.pendingWatches.values()]
        .filter((pending) => pending.userId === voter.userId)
        .map((pending) => pending.write);
      if (pendingWatches.length === 0) break;
      try {
        await Promise.all(pendingWatches);
      } catch {
        return { accepted: false, reason: "RETRY" };
      }
    }
    const result = live.battle.submitVote(voter, side);
    if (!result.accepted) return result;
    const write = this.repository.insertVote(id, live.battle.currentRound, voter, side, this.clock.now());
    live.pendingVotes.add(write);
    try {
      await write;
      return { accepted: true };
    } catch (error) {
      live.battle.withdrawVote(voter);
      if (isUniqueViolation(error)) {
        const constraint = (error as { constraint?: string }).constraint;
        return { accepted: false, reason: constraint === "votes_one_per_device" ? "DEVICE_ALREADY_VOTED" : "ALREADY_VOTED" };
      }
      console.error(`Vote non enregistré (bataille ${id})`, error);
      return { accepted: false, reason: "RETRY" };
    } finally {
      live.pendingVotes.delete(write);
    }
  }

  /** Coup de tambour : énergie seulement. Il peut ouvrir un palier de l'arène (événement officiel). */
  async drum(id: string, userId: string, side: Side): Promise<void> {
    if (await this.isBlockedFromBattle(userId, id)) throw new NotFoundException("Cette bataille est introuvable.");
    const live = this.get(id);
    if (live.battleOperation) throw new ConflictException("Une opération du direct est en cours ; réessaie.");
    live.battle.drum(userId, side);
    live.energySupporters[side].add(userId);
    void this.flush(id, live).catch(() => undefined);
  }

  // ---------------------------------------------------------------- lecture

  async eventsAfter(id: string, seq: number): Promise<OfficialEvent[] | null> {
    if (!this.live.has(id) && !(await this.repository.battleExists(id))) return null;
    return this.repository.eventsAfter(id, seq);
  }

  async isBlockedFromBattle(userId: string, battleId: string): Promise<boolean> {
    const context = await this.repository.findVideoContext(battleId);
    if (!context) return false;
    const creatorIds = [context.creatorAId, context.creatorBId].filter(isUuid);
    for (const creatorId of creatorIds) {
      if (await this.blocks.areBlocked(userId, creatorId)) return true;
    }
    return false;
  }

  async seasonActivityMetrics(battleIds: readonly string[]): Promise<SeasonActivityMetric[]> {
    return this.repository.seasonActivityMetrics([...new Set(battleIds)]);
  }

  listForRegie() {
    return this.repository.listForRegie();
  }

  async listLive(viewerId?: string) {
    const battles = await this.repository.listLive(viewerId);
    return Promise.all(battles.map(async (battle) => {
      const [profileA, profileB] = await Promise.all([
        isUuid(battle.creatorAId)
          ? this.profiles.getProfile(battle.creatorAId, viewerId ?? battle.creatorAId)
          : null,
        isUuid(battle.creatorBId)
          ? this.profiles.getProfile(battle.creatorBId, viewerId ?? battle.creatorBId)
          : null,
      ]);
      return {
        ...battle,
        creatorAAvatarUrl: profileA?.avatarUrl ?? null,
        creatorBAvatarUrl: profileB?.avatarUrl ?? null,
      };
    }));
  }

  async listUpcoming(viewerId?: string): Promise<Array<PublicUpcomingBattle & {
    creatorAAvatarUrl: string | null;
    creatorBAvatarUrl: string | null;
  }>> {
    const battles = await this.repository.listUpcoming(viewerId);
    return Promise.all(battles.map(async (battle) => {
      const [profileA, profileB] = await Promise.all([
        isUuid(battle.creatorAId)
          ? this.profiles.getProfile(battle.creatorAId, viewerId ?? battle.creatorAId)
          : null,
        isUuid(battle.creatorBId)
          ? this.profiles.getProfile(battle.creatorBId, viewerId ?? battle.creatorBId)
          : null,
      ]);
      return {
        ...battle,
        creatorAAvatarUrl: profileA?.avatarUrl ?? null,
        creatorBAvatarUrl: profileB?.avatarUrl ?? null,
      };
    }));
  }

  seasonVoterIdsInTransaction(tx: DatabaseTransaction, battleId: string): Promise<string[]> {
    return this.repository.seasonVoterIdsInTransaction(tx, battleId);
  }

  seasonParticipantsInTransaction(
    tx: DatabaseTransaction,
    battleId: string,
  ): Promise<{ creatorAId: string; creatorBId: string } | null> {
    return this.repository.seasonParticipantsInTransaction(tx, battleId);
  }

  // ---------------------------------------------------------------- minuteur

  /** Ferme les votes arrivés à échéance, réessaie les écritures en attente, diffuse l'énergie. */
  async tick(): Promise<void> {
    if (this.ticking) return;
    this.ticking = true;
    try {
      await this.dispatchScheduledReminders();
      for (const [id, live] of this.live) {
        const release = await this.lockBattle(live);
        try {
          const { battle } = live;
          if (battle.currentStatus !== "LIVE") continue;
          battle.closeVoteIfDue();
          try {
            await this.flush(id, live);
          } catch {
            continue; // déjà journalisé ; nouvel essai au prochain passage
          }
          this.broadcasts.next({ battleId: id, event: battle.energyTick() });
        } finally {
          release();
        }
      }

    } finally {
      this.ticking = false;
    }
  }

  private async dispatchScheduledReminders(): Promise<void> {
    let due: Awaited<ReturnType<BattleRepository["dueScheduledBattles"]>>;
    try {
      due = await this.repository.dueScheduledBattles(this.clock.now());
    } catch (error) {
      console.error("Les rappels de directs programmés ne peuvent pas être chargés.", error);
      return;
    }
    for (const battle of due) {
      try {
        const creators = [battle.creatorAId, battle.creatorBId];
        const [identities, recipients] = await Promise.all([
          this.profiles.campIdentities(creators),
          this.repository.reminderRecipientIds(battle.id, creators),
        ]);
        // Always side A then side B, whatever order the database returns.
        const names = creators
          .map((id) => identities.find((identity) => identity.creatorId === id)?.creatorName)
          .filter((name): name is string => Boolean(name));
        const body = `Dans 15 minutes, ${names.join(" contre ")} seront en direct.`;
        for (const recipientId of recipients) {
          await this.notifications.notify({
            recipientId,
            sourceUserId: creators[0]!,
            eventKey: `live-reminder:${battle.id}:${recipientId}`,
            category: "live",
            title: "Le direct commence bientôt",
            body,
            routeType: "battle",
            routeId: battle.id,
          });
        }
        await this.repository.markScheduledReminderSent(battle.id, this.clock.now());
      } catch (error) {
        console.error(`Rappel du direct ${battle.id} non envoyé.`, error);
      }
    }
  }

  // ---------------------------------------------------------------- outils

  /**
   * Exécute une commande du moteur puis enregistre et diffuse ses événements. Les votes encore en
   * cours d'écriture sont attendus d'abord : un résultat ou un rejeu de manche les voit tous.
   */
  private async command<T>(id: string, run: (battle: Battle) => T): Promise<T> {
    const live = this.get(id);
    const release = await this.lockBattle(live);
    try {
      await this.waitForVotes(live);
      const result = run(live.battle);
      try {
        await this.flush(id, live);
      } catch {
        throw new ServiceUnavailableException("Commande appliquée mais pas encore enregistrée : la base ne répond pas, nouvel essai automatique.");
      }
      return result;
    } finally {
      release();
    }
  }

  private async waitForVotes(live: LiveBattle): Promise<void> {
    while (live.pendingVotes.size > 0) await Promise.allSettled([...live.pendingVotes]);
  }

  private async lockBattle(live: LiveBattle): Promise<() => void> {
    while (live.battleOperation) await live.battleOperation;
    let unlock!: () => void;
    const operation = new Promise<void>((resolve) => {
      unlock = resolve;
    });
    live.battleOperation = operation;
    return () => {
      if (live.battleOperation === operation) live.battleOperation = null;
      unlock();
    };
  }

  private flush(id: string, live: LiveBattle): Promise<void> {
    const next = live.flushing.then(async () => {
      const pending = live.battle.eventsAfter(live.persistedSeq);
      if (pending.length === 0) return;
      try {
        await this.repository.appendEvents(
          id,
          pending,
          live.battle.energyTotals,
          {
            A: [...live.energySupporters.A],
            B: [...live.energySupporters.B],
          },
        );
      } catch (error) {
        console.error(`Événements ${pending[0]?.seq}..${pending.at(-1)?.seq} non enregistrés (bataille ${id})`, error);
        throw error;
      }
      live.persistedSeq = pending.at(-1)?.seq ?? live.persistedSeq;
      for (const event of pending) this.broadcasts.next({ battleId: id, event });
    });
    live.flushing = next.catch(() => undefined);
    return next;
  }

  private get(id: string): LiveBattle {
    const live = this.live.get(id);
    if (!live) throw new NotFoundException(`Bataille inconnue ou terminée : ${id}`);
    return live;
  }
}

function isUuid(value: string): boolean {
  return /^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/iu.test(value);
}
