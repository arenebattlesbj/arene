import type { CampColor, GiftTier, Moment, OfficialEvent, Side } from "@arene/contracts";
import { Body, Controller, Get, HttpCode, NotFoundException, Param, ParseIntPipe, Post, Query, DefaultValuePipe, UseGuards } from "@nestjs/common";
import { ApiBearerAuth, ApiCreatedResponse, ApiExtraModels, ApiOkResponse, ApiProperty, ApiPropertyOptional, ApiResponse, ApiTags } from "@nestjs/swagger";
import { ArrayMaxSize, ArrayMinSize, IsArray, IsBoolean, IsDateString, IsIn, IsInt, IsOptional, IsString, Length, Max, Min, ValidateIf } from "class-validator";
import { AuthGuard, CurrentIdentity, OptionalAuth, RegieAccess } from "../auth/auth.guards.ts";
import type { AuthenticatedIdentity } from "../auth/auth.service.ts";
import type { BattleVideoToken } from "./agora-video-provider.ts";
import { BattleVideoService } from "./battle-video.service.ts";
import { BattlesGateway } from "./battles.gateway.ts";
import { BattlesService } from "./battles.service.ts";

const SIDES: Side[] = ["A", "B"];
const MOMENTS: Moment[] = ["CREATORS_ENTRANCE", "FINAL_COUNTDOWN"];
const GIFT_TIERS: GiftTier[] = ["STANDARD", "RARE", "LEGENDARY"];

class CreateBattleDto {
  @ApiProperty({ minLength: 1, maxLength: 64 }) @IsString() @Length(1, 64) creatorA!: string;
  @ApiProperty({ minLength: 1, maxLength: 64 }) @IsString() @Length(1, 64) creatorB!: string;
  @ApiPropertyOptional({
    type: [String],
    minItems: 2,
    maxItems: 3,
    description: "Facultatif ; une liste vide est utilisée si la propriété est absente.",
  })
  @IsOptional()
  @IsArray()
  @ArrayMaxSize(3)
  @ValidateIf((body: CreateBattleDto) => !Array.isArray(body.jurors) || body.jurors.length > 0)
  @ArrayMinSize(2)
  @IsString({ each: true })
  jurors: string[] = [];
  @ApiPropertyOptional({ description: "À true uniquement pour un événement spécial avec jury, poids public/jury annoncé à 50/50. Une liste de jurés fournie sans ce champ déclare aussi un événement spécial." })
  @IsOptional()
  @IsBoolean()
  specialEvent?: boolean;
  @ApiProperty({ minimum: 1 }) @IsInt() @Min(1) finalTierMinSupporters!: number;
  @ApiPropertyOptional({ format: "date-time", description: "Heure de début prévue, pour l’annonce et le rappel." })
  @IsOptional()
  @IsDateString()
  scheduledAt?: string;
}

class BattleReminderResponse {
  @ApiProperty() reminded!: boolean;
}

class SideDto {
  @ApiProperty({ enum: SIDES }) @IsIn(SIDES) side!: Side;
}

class JuryScoreDto {
  @ApiProperty() @IsString() jurorId!: string;
  @ApiProperty({ minimum: 0, maximum: 10 }) @IsInt() @Min(0) @Max(10) scoreA!: number;
  @ApiProperty({ minimum: 0, maximum: 10 }) @IsInt() @Min(0) @Max(10) scoreB!: number;
}

class PauseDto {
  @ApiProperty({ minLength: 1, maxLength: 200 }) @IsString() @Length(1, 200) reason!: string;
}

class MomentDto {
  @ApiProperty({ enum: MOMENTS }) @IsIn(MOMENTS) moment!: Moment;
}

class GiftDto {
  @ApiProperty() @IsString() giftId!: string;
  @ApiProperty({ enum: SIDES }) @IsIn(SIDES) side!: Side;
  @ApiProperty() @IsString() donorId!: string;
  @ApiProperty() @IsString() donorName!: string;
  @ApiProperty() @IsString() itemCode!: string;
  @ApiProperty({ enum: GIFT_TIERS }) @IsIn(GIFT_TIERS) giftTier!: GiftTier;
  @ApiProperty({ minimum: 0 }) @IsInt() @Min(0) energyGain!: number;
}

class GiftSendDto {
  @ApiProperty({ minLength: 1, maxLength: 64 }) @IsString() @Length(1, 64) giftId!: string;
  @ApiProperty({ enum: SIDES }) @IsIn(SIDES) side!: Side;
  @ApiProperty({ minLength: 8, maxLength: 128 }) @IsString() @Length(8, 128) idempotencyKey!: string;
}

class CreateBattleResponse {
  @ApiProperty() id!: string;
}

class RoundResultResponse {
  @ApiProperty({ enum: [...SIDES], nullable: true }) winner!: Side | null;
  @ApiProperty({ type: "integer", minimum: 0, maximum: 10000 }) publicShareA!: number;
  @ApiProperty({ type: "integer", minimum: 0, maximum: 10000 }) juryShareA!: number;
  @ApiProperty({ type: "integer", minimum: 0, maximum: 10000 }) scoreA!: number;
  @ApiProperty({ type: "integer", minimum: 0, maximum: 10000 }) scoreB!: number;
}

class BattleVideoTokenResponse {
  @ApiProperty() appId!: string;
  @ApiProperty() channelName!: string;
  @ApiProperty() userAccount!: string;
  @ApiProperty() token!: string;
  @ApiProperty({ enum: ["publisher", "subscriber"] }) role!: BattleVideoToken["role"];
  @ApiProperty({ format: "date-time" }) expiresAt!: string;
}

class GiftSendLedgerResponse {
  @ApiProperty() id!: string;
  @ApiProperty() receiptNumber!: string;
  @ApiProperty({ enum: ["gift_send"] }) operation!: "gift_send";
  @ApiProperty() creditDelta!: number;
  @ApiProperty() amountFcfa!: number;
  @ApiProperty() description!: string;
  @ApiProperty({ nullable: true }) giftId!: string | null;
  @ApiProperty({ format: "date-time" }) createdAt!: Date;
}

class GiftSendResponse {
  @ApiProperty({ type: GiftSendLedgerResponse }) transaction!: GiftSendLedgerResponse;
  @ApiProperty() replay!: boolean;
  @ApiProperty({ minimum: 1 }) energyGain!: number;
  @ApiProperty({ minimum: 1 }) eventSeq!: number;
}

class PublicLiveCampResponse {
  @ApiProperty() creatorId!: string;
  @ApiProperty() creatorName!: string;
  @ApiProperty({ type: String, nullable: true }) avatarUrl!: string | null;
  @ApiProperty() campName!: string;
  @ApiProperty({ enum: ["lagoon", "electric_blue", "jade", "violet", "rose", "coral", "turquoise", "citron"] }) campColorId!: CampColor;
}

class PublicLiveBattleResponse {
  @ApiProperty() id!: string;
  @ApiProperty({ enum: ["LIVE"] }) status!: "LIVE";
  @ApiProperty({ type: String, format: "date-time", nullable: true }) startedAt!: string | null;
  @ApiProperty({ type: PublicLiveCampResponse }) campA!: PublicLiveCampResponse;
  @ApiProperty({ type: PublicLiveCampResponse }) campB!: PublicLiveCampResponse;
  @ApiProperty() specialEvent!: boolean;
  @ApiProperty({ minimum: 0 }) viewers!: number;
}

class PublicUpcomingBattleResponse {
  @ApiProperty() id!: string;
  @ApiProperty({ enum: ["SCHEDULED"] }) status!: "SCHEDULED";
  @ApiProperty({ format: "date-time" }) scheduledAt!: string;
  @ApiProperty({ type: PublicLiveCampResponse }) campA!: PublicLiveCampResponse;
  @ApiProperty({ type: PublicLiveCampResponse }) campB!: PublicLiveCampResponse;
  @ApiProperty() specialEvent!: boolean;
  @ApiProperty({ minimum: 0 }) viewers!: number;
  @ApiProperty() reminded!: boolean;
}

/**
 * Commandes de la régie, une route par décision. Le moteur vérifie le règlement (409 sinon) ; la
 * réponse arrive aussi à tous les écrans sous forme d'événements officiels.
 */
@Controller("battles")
@ApiTags("Batailles")
@ApiBearerAuth()
@ApiExtraModels(CreateBattleResponse, RoundResultResponse, GiftSendResponse, BattleReminderResponse, PublicLiveCampResponse, PublicLiveBattleResponse, PublicUpcomingBattleResponse)
export class BattlesController {
  private readonly battles: BattlesService;
  private readonly video: BattleVideoService;
  private readonly gateway: BattlesGateway;

  constructor(battles: BattlesService, video: BattleVideoService, gateway: BattlesGateway) {
    this.battles = battles;
    this.video = video;
    this.gateway = gateway;
  }

  @Post()
  @RegieAccess()
  @ApiCreatedResponse({ type: CreateBattleResponse })
  async create(@Body() body: CreateBattleDto): Promise<{ id: string }> {
    const id = await this.battles.create({
      creators: { A: body.creatorA, B: body.creatorB },
      jurors: body.jurors ?? [],
      specialEvent: body.specialEvent ?? (body.jurors?.length ?? 0) > 0,
      finalTierMinSupporters: body.finalTierMinSupporters,
      scheduledAt: body.scheduledAt ? new Date(body.scheduledAt) : null,
    });
    return { id };
  }

  @Post(":id/reminder")
  @UseGuards(AuthGuard)
  @ApiCreatedResponse({ type: BattleReminderResponse, description: "Enregistre une demande de rappel pour un direct programmé." })
  @ApiResponse({ status: 409, description: "Ce direct n’est pas programmé ou a déjà commencé." })
  async addReminder(
    @Param("id") id: string,
    @CurrentIdentity() identity: AuthenticatedIdentity,
  ): Promise<BattleReminderResponse> {
    return { reminded: await this.battles.addReminder(id, identity.userId) };
  }

  @Get("live")
  @UseGuards(AuthGuard)
  @OptionalAuth()
  @ApiOkResponse({ type: PublicLiveBattleResponse, isArray: true, description: "Grands directs actifs confirmés par le serveur." })
  async listLive(@CurrentIdentity() identity: AuthenticatedIdentity | undefined): Promise<PublicLiveBattleResponse[]> {
    const battles = await this.battles.listLive(identity?.userId);
    return Promise.all(battles.map(async (battle) => ({
      id: battle.id,
      status: "LIVE",
      startedAt: battle.startedAt ? new Date(battle.startedAt).toISOString() : null,
      campA: {
        creatorId: battle.creatorAId,
        creatorName: battle.creatorAName,
        avatarUrl: battle.creatorAAvatarUrl ?? null,
        campName: battle.creatorACampName,
        campColorId: battle.creatorACampColorId as CampColor,
      },
      campB: {
        creatorId: battle.creatorBId,
        creatorName: battle.creatorBName,
        avatarUrl: battle.creatorBAvatarUrl ?? null,
        campName: battle.creatorBCampName,
        campColorId: battle.creatorBCampColorId as CampColor,
      },
      specialEvent: battle.specialEvent,
      viewers: await this.gateway.viewerCount(battle.id),
    })));
  }

  @Get("upcoming")
  @UseGuards(AuthGuard)
  @OptionalAuth()
  @ApiOkResponse({ type: PublicUpcomingBattleResponse, isArray: true, description: "Grands directs programmés, sans donnée de vote." })
  async listUpcoming(
    @CurrentIdentity() identity: AuthenticatedIdentity | undefined,
  ): Promise<PublicUpcomingBattleResponse[]> {
    const battles = await this.battles.listUpcoming(identity?.userId);
    return battles.map((battle) => ({
      id: battle.id,
      status: "SCHEDULED",
      startedAt: null,
      scheduledAt: new Date(battle.scheduledAt).toISOString(),
      campA: {
        creatorId: battle.creatorAId,
        creatorName: battle.creatorAName,
        avatarUrl: battle.creatorAAvatarUrl,
        campName: battle.creatorACampName,
        campColorId: battle.creatorACampColorId as CampColor,
      },
      campB: {
        creatorId: battle.creatorBId,
        creatorName: battle.creatorBName,
        avatarUrl: battle.creatorBAvatarUrl,
        campName: battle.creatorBCampName,
        campColorId: battle.creatorBCampColorId as CampColor,
      },
      specialEvent: battle.specialEvent,
      viewers: 0,
      reminded: battle.reminded,
    }));
  }

  @Get()
  @RegieAccess()
  @ApiOkResponse({ description: "Batailles et état opérationnel, sans compte de votes." })
  listForRegie() {
    return this.battles.listForRegie();
  }

  @Post(":id/preparation") @HttpCode(204) @RegieAccess()
  openPreparation(@Param("id") id: string) {
    return this.battles.openPreparation(id);
  }

  @Post(":id/start") @HttpCode(204) @RegieAccess()
  start(@Param("id") id: string) {
    return this.battles.start(id);
  }

  @Post(":id/rounds") @HttpCode(204) @RegieAccess()
  startRound(@Param("id") id: string) {
    return this.battles.startRound(id);
  }

  @Post(":id/performances") @HttpCode(204) @RegieAccess()
  startPerformance(@Param("id") id: string, @Body() body: SideDto) {
    return this.battles.startPerformance(id, body.side);
  }

  @Post(":id/vote/open") @HttpCode(204) @RegieAccess()
  openVote(@Param("id") id: string) {
    return this.battles.openVote(id);
  }

  /** En attendant les comptes des jurés, la régie saisit leurs notes. */
  @Post(":id/jury") @HttpCode(204) @RegieAccess()
  submitJuryScore(@Param("id") id: string, @Body() body: JuryScoreDto) {
    return this.battles.submitJuryScore(id, body.jurorId, body.scoreA, body.scoreB);
  }

  @Post(":id/reveal") @RegieAccess()
  @ApiCreatedResponse({ type: RoundResultResponse })
  reveal(@Param("id") id: string) {
    return this.battles.reveal(id);
  }

  @Post(":id/pause") @HttpCode(204) @RegieAccess()
  pause(@Param("id") id: string, @Body() body: PauseDto) {
    return this.battles.pause(id, body.reason);
  }

  @Post(":id/resume") @HttpCode(204) @RegieAccess()
  resume(@Param("id") id: string) {
    return this.battles.resume(id);
  }

  @Post(":id/replay") @HttpCode(204) @RegieAccess()
  replay(@Param("id") id: string) {
    return this.battles.replay(id);
  }

  @Post(":id/moments") @HttpCode(204) @RegieAccess()
  triggerMoment(@Param("id") id: string, @Body() body: MomentDto) {
    return this.battles.triggerMoment(id, body.moment);
  }

  @Post(":id/end") @HttpCode(204) @RegieAccess()
  end(@Param("id") id: string) {
    return this.battles.end(id);
  }

  @Post(":id/video-token")
  @UseGuards(AuthGuard)
  @ApiCreatedResponse({ type: BattleVideoTokenResponse })
  @ApiResponse({ status: 403, description: "Compte non vérifié ou accès créateur insuffisant." })
  @ApiResponse({ status: 404, description: "Bataille introuvable." })
  @ApiResponse({ status: 409, description: "Le direct n’est pas actif." })
  @ApiResponse({ status: 503, description: "Le fournisseur vidéo n’est pas configuré pour cet accès." })
  issueVideoToken(@Param("id") id: string, @CurrentIdentity() identity: AuthenticatedIdentity) {
    return this.video.issueAccess(id, identity);
  }

  @Post(":id/gifts/send")
  @UseGuards(AuthGuard)
  @ApiCreatedResponse({
    type: GiftSendResponse,
    description: "Cadeau envoyé depuis l’inventaire, avec énergie enregistrée atomiquement.",
  })
  @ApiResponse({ status: 400, description: "Cadeau ou clé d’idempotence invalide." })
  @ApiResponse({ status: 403, description: "Un compte vérifié et actif est nécessaire." })
  @ApiResponse({ status: 404, description: "Bataille introuvable." })
  @ApiResponse({ status: 409, description: "Bataille inactive, inventaire insuffisant ou clé réutilisée." })
  @ApiResponse({ status: 503, description: "Le cadeau n’a pas pu être enregistré." })
  sendGiftFromInventory(
    @Param("id") id: string,
    @Body() body: GiftSendDto,
    @CurrentIdentity() identity: AuthenticatedIdentity,
  ) {
    return this.battles.sendGiftFromInventory(id, {
      userId: identity.userId,
      accountVerified: identity.accountVerified,
      idempotencyKey: body.idempotencyKey,
      giftId: body.giftId,
      side: body.side,
    });
  }

  /** Outil de développement : simule un cadeau déjà payé, en attendant la boutique (sprint 4). */
  @Post(":id/gifts") @RegieAccess()
  confirmGift(@Param("id") id: string, @Body() body: GiftDto) {
    return this.battles.confirmGift(id, { ...body });
  }

  /** Journal officiel après `after` : resynchronisation d'un écran qui a raté des numéros. */
  @Get(":id/events")
  @ApiOkResponse({ description: "Événements officiels, par ordre croissant de numéro." , schema: { type: "array", items: { type: "object", additionalProperties: true } } })
  @UseGuards(AuthGuard)
  @OptionalAuth()
  async events(
    @CurrentIdentity() identity: AuthenticatedIdentity | undefined,
    @Param("id") id: string,
    @Query("after", new DefaultValuePipe(0), ParseIntPipe) after: number,
  ): Promise<OfficialEvent[]> {
    if (identity && await this.battles.isBlockedFromBattle(identity.userId, id)) {
      throw new NotFoundException(`Bataille inconnue : ${id}`);
    }
    const events = await this.battles.eventsAfter(id, after);
    if (!events) throw new NotFoundException(`Bataille inconnue : ${id}`);
    return events;
  }
}
