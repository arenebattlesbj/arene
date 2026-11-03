import {
  Body,
  Controller,
  DefaultValuePipe,
  Get,
  Headers,
  Param,
  Patch,
  ParseIntPipe,
  ParseUUIDPipe,
  Post,
  Query,
  UseGuards,
} from "@nestjs/common";
import {
  ApiBearerAuth,
  ApiCreatedResponse,
  ApiHeader,
  ApiOkResponse,
  ApiProperty,
  ApiPropertyOptional,
  ApiQuery,
  ApiResponse,
  ApiTags,
  ApiUnauthorizedResponse,
} from "@nestjs/swagger";
import { IsDateString, IsIn, IsString, IsUUID, Length, ValidateIf } from "class-validator";
import { AuthGuard, CurrentIdentity, OptionalAuth, RegieAccess } from "../auth/auth.guards.ts";
import type { AuthenticatedIdentity } from "../auth/auth.service.ts";
import { DuelsService } from "./duels.service.ts";

function httpErrorResponse(status: number, description: string) {
  return ApiResponse({
    status,
    description,
    schema: { $ref: "#/components/schemas/HttpError" },
  });
}

class CreateDuelDto {
  @ApiProperty({ maxLength: 200 })
  @IsString()
  @Length(1, 200)
  question!: string;

  @ApiProperty({ maxLength: 80 })
  @IsString()
  @Length(1, 80)
  category!: string;

  @ApiProperty({ format: "uuid" })
  @IsUUID()
  creatorAId!: string;

  @ApiProperty({ format: "uuid" })
  @IsUUID()
  mediaAId!: string;

  @ApiProperty({ format: "uuid" })
  @IsUUID()
  creatorBId!: string;

  @ApiProperty({ format: "uuid" })
  @IsUUID()
  mediaBId!: string;

  @ApiProperty({ format: "date-time", description: "Heure du Bénin, encodée avec son décalage UTC." })
  @IsDateString()
  opensAt!: string;

  @ApiProperty({ format: "date-time", description: "Fermeture au plus tard à 20 h 55, heure du Bénin." })
  @IsDateString()
  votingClosesAt!: string;
}

class VoteDto {
  @ApiProperty({ format: "uuid" })
  @IsUUID()
  candidateId!: string;
}

class PronosticDto {
  @ApiProperty({ format: "uuid" })
  @IsUUID()
  candidateId!: string;
}

class CreateSponsorCampaignDto {
  @ApiProperty({ minLength: 1, maxLength: 100 })
  @IsString()
  @Length(1, 100)
  brandName!: string;

  @ApiProperty({ format: "uuid" })
  @IsUUID()
  duelId!: string;

  @ApiProperty({ format: "date-time" })
  @IsDateString()
  startsAt!: string;

  @ApiProperty({ format: "date-time" })
  @IsDateString()
  endsAt!: string;
}

class UpdateSponsorCampaignDto {
  @ApiProperty({ format: "uuid" })
  @IsUUID()
  id!: string;

  @ApiPropertyOptional({ minLength: 1, maxLength: 100 })
  @ValidateIf((_object, value) => value !== undefined)
  @IsString()
  @Length(1, 100)
  brandName?: string;

  @ApiPropertyOptional({ format: "date-time" })
  @ValidateIf((_object, value) => value !== undefined)
  @IsDateString()
  startsAt?: string;

  @ApiPropertyOptional({ format: "date-time" })
  @ValidateIf((_object, value) => value !== undefined)
  @IsDateString()
  endsAt?: string;

  @ApiPropertyOptional({ enum: ["planned", "active", "paused", "ended"] })
  @ValidateIf((_object, value) => value !== undefined)
  @IsIn(["planned", "active", "paused", "ended"])
  status?: "planned" | "active" | "paused" | "ended";
}

class SponsorCampaignResponse {
  @ApiProperty({ format: "uuid" }) id!: string;
  @ApiProperty({ maxLength: 100 }) brandName!: string;
  @ApiProperty({ format: "uuid" }) duelId!: string;
  @ApiProperty({ format: "date-time" }) startsAt!: Date;
  @ApiProperty({ format: "date-time" }) endsAt!: Date;
  @ApiProperty({ enum: ["planned", "active", "paused", "ended"] }) status!: string;
  @ApiProperty({ format: "date-time" }) createdAt!: Date;
  @ApiProperty({ format: "date-time" }) updatedAt!: Date;
}

class SponsorCampaignPageResponse {
  @ApiProperty({ type: [SponsorCampaignResponse] })
  items!: SponsorCampaignResponse[];
}

class DuelPageResponse {
  @ApiProperty({ type: "array", items: { type: "object", additionalProperties: true } })
  items!: unknown[];

  @ApiPropertyOptional({ type: "string", nullable: true })
  nextCursor!: string | null;
}

class VoteResponse {
  @ApiProperty({ format: "uuid" })
  duelId!: string;

  @ApiProperty({ format: "uuid" })
  selectedCandidateId!: string;

  @ApiProperty({ type: "object", additionalProperties: true })
  receipt!: Record<string, unknown>;

  @ApiProperty({ minimum: 0 })
  voterCount!: number;

  @ApiProperty({ type: "object", nullable: true, additionalProperties: true })
  trend!: Record<string, number> | null;
}

@Controller("duels")
@ApiTags("Duels quotidiens")
@UseGuards(AuthGuard)
export class DuelsController {
  private readonly duels: DuelsService;

  constructor(duels: DuelsService) {
    this.duels = duels;
  }

  @Get()
  @OptionalAuth()
  @ApiQuery({ name: "cursor", required: false, type: String })
  @ApiOkResponse({ type: DuelPageResponse })
  @ApiUnauthorizedResponse({ description: "Le jeton fourni est invalide." })
  page(
    @CurrentIdentity() identity: AuthenticatedIdentity | undefined,
    @Query("cursor") cursor: string | undefined,
    @Query("limit", new DefaultValuePipe(10), ParseIntPipe) limit: number,
  ) {
    return this.duels.page(identity?.userId ?? null, cursor, limit);
  }

  @Get(":id")
  @OptionalAuth()
  @ApiOkResponse({ type: Object })
  @ApiUnauthorizedResponse({ description: "Le jeton fourni est invalide." })
  get(@CurrentIdentity() identity: AuthenticatedIdentity | undefined, @Param("id", ParseUUIDPipe) id: string) {
    return this.duels.get(id, identity?.userId ?? null);
  }

  @Post(":id/votes")
  @ApiBearerAuth()
  @ApiHeader({ name: "idempotency-key", required: true })
  @ApiCreatedResponse({ type: VoteResponse })
  @httpErrorResponse(403, "Le créateur ne peut pas participer à son propre duel.")
  @httpErrorResponse(409, "La période de vote est fermée ou la voix est déjà enregistrée.")
  vote(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Param("id", ParseUUIDPipe) id: string,
    @Headers("idempotency-key") key: string | undefined,
    @Body() body: VoteDto,
  ) {
    return this.duels.vote(identity, id, body.candidateId, key);
  }

  @Post(":id/pronostics")
  @ApiBearerAuth()
  @ApiCreatedResponse({
    schema: {
      type: "object",
      properties: {
        duelId: { type: "string", format: "uuid" },
        candidateId: { type: "string", format: "uuid" },
        recorded: { type: "boolean" },
      },
      required: ["duelId", "candidateId", "recorded"],
    },
  })
  @httpErrorResponse(403, "Le créateur ne peut pas pronostiquer sur son propre duel.")
  @httpErrorResponse(409, "Le pronostic est fermé, déjà enregistré ou le duel est indisponible.")
  pronostic(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Param("id", ParseUUIDPipe) id: string,
    @Body() body: PronosticDto,
  ) {
    return this.duels.pronostic(identity, id, body.candidateId);
  }
}

@Controller("duels")
@ApiTags("Administration des duels")
@ApiBearerAuth()
export class DuelsRegieController {
  private readonly duels: DuelsService;

  constructor(duels: DuelsService) {
    this.duels = duels;
  }

  @Post()
  @RegieAccess()
  @ApiCreatedResponse({ description: "Duel créé pour deux créateurs vérifiés et des médias approuvés." })
  create(@CurrentIdentity() identity: AuthenticatedIdentity, @Body() body: CreateDuelDto) {
    return this.duels.create(identity.userId, body);
  }
}

@Controller("regie/duels")
@ApiTags("Régie - duels")
@ApiBearerAuth()
export class DuelsRegieListController {
  private readonly duels: DuelsService;

  constructor(duels: DuelsService) {
    this.duels = duels;
  }

  @Get()
  @RegieAccess()
  @ApiOkResponse({ description: "Duels du jour béninois et des sept jours suivants, sans tendance par camp." })
  list() {
    return this.duels.regieList();
  }
}

@Controller("regie/campagnes")
@ApiTags("Campagnes sponsorisées")
@ApiBearerAuth()
@RegieAccess()
export class SponsorCampaignsRegieController {
  private readonly duels: DuelsService;

  constructor(duels: DuelsService) {
    this.duels = duels;
  }

  @Get()
  @ApiOkResponse({ type: SponsorCampaignPageResponse })
  async list() {
    return { items: await this.duels.sponsorCampaigns() };
  }

  @Post()
  @ApiCreatedResponse({ type: SponsorCampaignResponse })
  create(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Body() body: CreateSponsorCampaignDto,
  ) {
    return this.duels.createSponsorCampaign(identity.userId, body);
  }

  @Patch()
  @ApiOkResponse({ type: SponsorCampaignResponse })
  update(@Body() body: UpdateSponsorCampaignDto) {
    return this.duels.updateSponsorCampaign(body);
  }
}
