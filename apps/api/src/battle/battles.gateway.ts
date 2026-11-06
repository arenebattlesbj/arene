import type { EphemeralEvent, OfficialEvent, Side } from "@arene/contracts";
import { HttpException, Inject, UnauthorizedException } from "@nestjs/common";
import {
  ConnectedSocket,
  MessageBody,
  SubscribeMessage,
  WebSocketGateway,
  WebSocketServer,
  type OnGatewayConnection,
  type OnGatewayDisconnect,
  type OnGatewayInit,
} from "@nestjs/websockets";
import type { Server, Socket } from "socket.io";
import { CLOCK, type Clock } from "../clock.ts";
import { CONFIG, type AppConfig } from "../config.ts";
import { AuthService } from "../auth/auth.service.ts";
import type { Voter } from "./battle.ts";
import { RuleViolation } from "./errors.ts";
import { BattlesService, type VoteAck } from "./battles.service.ts";

/** Actions spectateur acceptées par connexion et par seconde (anti-robots). */
const SPECTATOR_ACTIONS_PER_SECOND = 10;

type JoinAck = { ok: true; events: OfficialEvent[] } | { ok: false; reason: "BAD_REQUEST" | "UNKNOWN_BATTLE" };
type ActionAck = { ok: true } | { ok: false; reason: string };
const reactions = ["FIRE", "HEART_EYES", "CLAP", "DRUM", "WOW"] as const;
type Reaction = (typeof reactions)[number];
/** Réponse au vote : celle du service, ou un refus avant même le moteur (connexion, requête). */
type VoteReply = VoteAck | { accepted: false; reason: string };

interface RateWindow {
  startedAt: number;
  count: number;
}

interface SocketState {
  voter: Voter | null;
  battles: Set<string>;
  drumWindow: RateWindow;
  reactionWindow: RateWindow;
}

const room = (battleId: string) => `battle:${battleId}`;
const isSide = (value: unknown): value is Side => value === "A" || value === "B";
const isId = (value: unknown): value is string => typeof value === "string" && value.length > 0 && value.length <= 64;
const isReaction = (value: unknown): value is Reaction =>
  typeof value === "string" && reactions.some((reaction) => reaction === value);

/**
 * Temps réel des spectateurs (application et arène Unity), sur Socket.IO.
 *
 * Le client rejoint une bataille avec son dernier numéro vu (`battle:join`) et reçoit en réponse les
 * événements manqués, puis le flux `event` : officiels (avec seq) et éphémères. Il ignore un seq déjà
 * vu ; s'il voit un trou, il rejoint de nouveau avec son dernier seq.
 */
@WebSocketGateway()
export class BattlesGateway implements OnGatewayInit, OnGatewayConnection, OnGatewayDisconnect {
  @WebSocketServer() server!: Server;

  private readonly battles: BattlesService;
  private readonly config: AppConfig;
  private readonly auth: AuthService;
  private readonly clock: Clock;
  private readonly audienceRevisions = new Map<string, number>();

  constructor(
    battles: BattlesService,
    @Inject(CONFIG) config: AppConfig,
    auth: AuthService,
    @Inject(CLOCK) clock: Clock,
  ) {
    this.battles = battles;
    this.config = config;
    this.auth = auth;
    this.clock = clock;
  }

  async viewerCount(battleId: string): Promise<number> {
    if (!this.server) return 0;
    return (await this.server.in(room(battleId)).allSockets()).size;
  }

  afterInit(): void {
    this.battles.broadcasts.subscribe(({ battleId, event }) => {
      this.server.to(room(battleId)).emit("event", event);
      if (event.type === "BATTLE_STATUS_CHANGED" || event.type === "GIFT_CONFIRMED") {
        this.notifyAudienceChange(battleId);
      }
    });
  }

  async handleConnection(socket: Socket): Promise<void> {
    const emptyWindow = (): RateWindow => ({ startedAt: 0, count: 0 });
    const state: SocketState = {
      voter: null,
      battles: new Set(),
      drumWindow: emptyWindow(),
      reactionWindow: emptyWindow(),
    };
    socket.data = state;
    const auth = socket.handshake.auth as Record<string, unknown>;
    if (typeof auth.token === "string") {
      try {
        const identity = await this.auth.verifyAccessToken(auth.token);
        state.voter = {
          userId: identity.userId,
          deviceId: identity.deviceId,
          accountVerified: identity.accountVerified,
          accountCreatedAt: identity.accountCreatedAt,
        };
        return;
      } catch (error) {
        if (!(error instanceof UnauthorizedException)) throw error;
      }
    }
    state.voter = this.identifyForTests(socket);
  }

  handleDisconnect(socket: Socket): void {
    for (const battleId of this.state(socket).battles) this.notifyAudienceChange(battleId);
  }

  @SubscribeMessage("battle:join")
  async join(@ConnectedSocket() socket: Socket, @MessageBody() body: { battleId?: unknown; lastSeq?: unknown }): Promise<JoinAck> {
    const lastSeq = body?.lastSeq ?? 0;
    if (!isId(body?.battleId) || typeof lastSeq !== "number" || !Number.isInteger(lastSeq) || lastSeq < 0) {
      return { ok: false, reason: "BAD_REQUEST" };
    }
    const voter = this.state(socket).voter;
    if (voter && await this.battles.isBlockedFromBattle(voter.userId, body.battleId)) {
      return { ok: false, reason: "UNKNOWN_BATTLE" };
    }
    // La salle d'abord, le journal ensuite : rien ne passe entre les deux (au pire un doublon, ignoré par seq).
    await socket.join(room(body.battleId));
    const events = await this.battles.eventsAfter(body.battleId, lastSeq);
    if (!events) {
      await socket.leave(room(body.battleId));
      return { ok: false, reason: "UNKNOWN_BATTLE" };
    }
    this.state(socket).battles.add(body.battleId);
    this.notifyAudienceChange(body.battleId);
    return { ok: true, events };
  }

  @SubscribeMessage("battle:leave")
  async leave(@ConnectedSocket() socket: Socket, @MessageBody() body: { battleId?: unknown }): Promise<ActionAck> {
    if (!isId(body?.battleId)) return { ok: false, reason: "BAD_REQUEST" };
    const state = this.state(socket);
    if (!state.battles.has(body.battleId)) return { ok: false, reason: "NOT_JOINED" };
    await socket.leave(room(body.battleId));
    state.battles.delete(body.battleId);
    this.notifyAudienceChange(body.battleId);
    return { ok: true };
  }

  /** Le spectateur regarde le passage en cours : condition pour que son vote compte (D-011). */
  @SubscribeMessage("battle:watching")
  async watching(
    @ConnectedSocket() socket: Socket,
    @MessageBody() body: { battleId?: unknown; side?: unknown },
  ): Promise<ActionAck> {
    const checked = this.check(socket, body);
    if ("reason" in checked) return { ok: false, reason: checked.reason };
    try {
      return await this.battles.markWatching(checked.battleId, checked.voter, checked.side)
        ? { ok: true }
        : { ok: false, reason: "NOT_PERFORMING" };
    } catch (error) {
      return { ok: false, reason: reasonOf(error) };
    }
  }

  @SubscribeMessage("battle:vote")
  async vote(@ConnectedSocket() socket: Socket, @MessageBody() body: { battleId?: unknown; side?: unknown }): Promise<VoteReply> {
    const checked = this.check(socket, body);
    if ("reason" in checked) return { accepted: false, reason: checked.reason };
    try {
      return await this.battles.submitVote(checked.battleId, checked.voter, checked.side);
    } catch (error) {
      return { accepted: false, reason: reasonOf(error) };
    }
  }

  /** Tambour : sans réponse, pour rester léger. Au-delà de la limite, les coups sont ignorés. */
  @SubscribeMessage("battle:drum")
  drum(@ConnectedSocket() socket: Socket, @MessageBody() body: { battleId?: unknown; side?: unknown }): void {
    if (!this.withinRateLimit(this.state(socket).drumWindow)) return;
    const checked = this.check(socket, body);
    if ("reason" in checked) return;
    void this.battles.drum(checked.battleId, checked.voter.userId, checked.side)
      .then(() => this.notifyAudienceChange(checked.battleId))
      .catch((error: unknown) => { reasonOf(error); });
  }

  @SubscribeMessage("battle:reaction")
  reaction(
    @ConnectedSocket() socket: Socket,
    @MessageBody() body: { battleId?: unknown; reaction?: unknown },
  ): ActionAck {
    if (!this.withinRateLimit(this.state(socket).reactionWindow)) {
      return { ok: false, reason: "RATE_LIMITED" };
    }
    const checked = this.checkSpectator(socket, body?.battleId);
    if ("reason" in checked) return { ok: false, reason: checked.reason };
    if (!isReaction(body?.reaction)) return { ok: false, reason: "BAD_REQUEST" };
    const event: EphemeralEvent = {
      type: "REACTION",
      battleId: checked.battleId,
      at: this.clock.now().toISOString(),
      reaction: body.reaction,
    };
    this.server.to(room(checked.battleId)).emit("event", event);
    return { ok: true };
  }

  private check(
    socket: Socket,
    body: { battleId?: unknown; side?: unknown },
  ): { battleId: string; voter: Voter; side: Side } | { reason: string } {
    const checked = this.checkSpectator(socket, body?.battleId);
    if ("reason" in checked) return checked;
    if (!isSide(body?.side)) return { reason: "BAD_REQUEST" };
    return { ...checked, side: body.side };
  }

  private checkSpectator(
    socket: Socket,
    battleId: unknown,
  ): { battleId: string; voter: Voter } | { reason: string } {
    const { voter, battles } = this.state(socket);
    if (!voter) return { reason: "NOT_AUTHENTICATED" };
    if (!isId(battleId)) return { reason: "BAD_REQUEST" };
    if (!battles.has(battleId)) return { reason: "NOT_JOINED" };
    return { battleId, voter };
  }

  private withinRateLimit(window: RateWindow): boolean {
    const now = Date.now();
    if (now - window.startedAt >= 1000) Object.assign(window, { startedAt: now, count: 0 });
    return ++window.count <= SPECTATOR_ACTIONS_PER_SECOND;
  }

  private notifyAudienceChange(battleId: string): void {
    const revision = (this.audienceRevisions.get(battleId) ?? 0) + 1;
    this.audienceRevisions.set(battleId, revision);
    void this.publishAudienceCount(battleId, revision).catch((error: unknown) => {
      if (this.audienceRevisions.get(battleId) === revision) this.audienceRevisions.delete(battleId);
      console.error(`Audience du direct impossible à actualiser (${battleId})`, error);
    });
  }

  private async publishAudienceCount(battleId: string, revision: number): Promise<void> {
    const viewers = await this.server.in(room(battleId)).allSockets();
    if (this.audienceRevisions.get(battleId) !== revision) return;
    const supporters = this.battles.audienceSupporterCounts(battleId);
    if (!supporters) {
      this.audienceRevisions.delete(battleId);
      return;
    }
    const event: EphemeralEvent = {
      type: "AUDIENCE_COUNT",
      battleId,
      at: this.clock.now().toISOString(),
      viewers: viewers.size,
      supportersA: supporters.A,
      supportersB: supporters.B,
    };
    this.server.to(room(battleId)).emit("event", event);
  }

  /**
   * Compatibilité des seuls tests de bataille historiques : l'application en production doit fournir un JWT.
   */
  private identifyForTests(socket: Socket): Voter | null {
    if (!this.config.devIdentity || this.config.nodeEnv !== "test") return null;
    const auth = socket.handshake.auth as Record<string, unknown>;
    if (!isId(auth.userId) || !isId(auth.deviceId)) return null;
    const createdAt = typeof auth.accountCreatedAt === "string" ? new Date(auth.accountCreatedAt) : new Date(0);
    return {
      userId: auth.userId,
      deviceId: auth.deviceId,
      accountVerified: auth.accountVerified !== false,
      accountCreatedAt: Number.isNaN(createdAt.getTime()) ? new Date(0) : createdAt,
    };
  }

  private state(socket: Socket): SocketState {
    return socket.data as SocketState;
  }
}

function reasonOf(error: unknown): string {
  if (error instanceof RuleViolation) return error.code;
  if (error instanceof HttpException) return error.getStatus() === 404 ? "UNKNOWN_BATTLE" : "RETRY";
  console.error("Action spectateur en échec", error);
  return "RETRY";
}
