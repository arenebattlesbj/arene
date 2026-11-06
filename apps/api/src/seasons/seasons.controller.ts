import {
  Body,
  BadRequestException,
  Controller,
  DefaultValuePipe,
  Get,
  Inject,
  Param,
  ParseIntPipe,
  ParseUUIDPipe,
  Post,
  Query,
  UseGuards,
} from "@nestjs/common";
import { ApiBearerAuth, ApiCreatedResponse, ApiOkResponse, ApiTags } from "@nestjs/swagger";
import {
  ArrayMinSize,
  ArrayMaxSize,
  ArrayUnique,
  IsArray,
  IsISO8601,
  IsString,
  IsUUID,
  Length,
} from "class-validator";
import { AuthGuard, CurrentIdentity, RegieAccess } from "../auth/auth.guards.ts";
import type { AuthenticatedIdentity } from "../auth/auth.service.ts";
import { CONFIG, type AppConfig } from "../config.ts";
import { SeasonsService } from "./seasons.service.ts";

class CreateSeasonDto {
  @IsString()
  @Length(1, 120)
  name!: string;

  @IsISO8601()
  startsAt!: string;

  @IsISO8601()
  endsAt!: string;

  @IsArray()
  @ArrayMinSize(2)
  @ArrayMaxSize(16)
  @ArrayUnique()
  @IsUUID("4", { each: true })
  participantIds!: string[];

  @IsArray()
  @ArrayMinSize(1)
  @IsISO8601({}, { each: true })
  roundSchedule!: string[];
}

class AttachSeasonDuelDto {
  @IsUUID("4")
  duelId!: string;
}

function parseRankingPeriod(value: string): "week" | "season" {
  if (value !== "week" && value !== "season") {
    throw new BadRequestException("La période doit être « week » ou « season ».");
  }
  return value;
}

@ApiTags("Saisons")
@ApiBearerAuth()
@UseGuards(AuthGuard)
@Controller("seasons")
export class SeasonsController {
  private readonly seasons: SeasonsService;
  private readonly config: AppConfig;

  constructor(seasons: SeasonsService, @Inject(CONFIG) config: AppConfig) {
    this.seasons = seasons;
    this.config = config;
  }

  @Get("current")
  @ApiOkResponse({ description: "Saison active ou prochaine saison programmée." })
  current() {
    return this.seasons.currentSeason();
  }

  @Get(":id")
  @ApiOkResponse({ description: "État et calendrier général d’une saison." })
  get(@Param("id", ParseUUIDPipe) id: string) {
    return this.seasons.getSeason(id);
  }

  @Get(":id/matches")
  @ApiOkResponse({ description: "Page du tableau d’élimination directe." })
  matches(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Param("id", ParseUUIDPipe) id: string,
    @Query("cursor") cursor: string | undefined,
    @Query("limit", new DefaultValuePipe(20), ParseIntPipe) limit: number,
  ) {
    return this.seasons.matchesPage(id, identity.userId, cursor, limit);
  }

  @Get(":id/tribes")
  @ApiOkResponse({ description: "Classement des tribus : supporters actifs, puis énergie totale." })
  tribes(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Param("id", ParseUUIDPipe) id: string,
    @Query("period", new DefaultValuePipe("season")) period: string,
  ) {
    return this.seasons.tribeRanking(id, identity.userId, parseRankingPeriod(period));
  }

  @Get(":id/creators")
  @ApiOkResponse({ description: "Classement des créateurs de la saison." })
  creators(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Param("id", ParseUUIDPipe) id: string,
    @Query("period", new DefaultValuePipe("season")) period: string,
  ) {
    return this.seasons.creatorRanking(id, identity.userId, parseRankingPeriod(period));
  }

  @Get(":id/voters")
  @ApiOkResponse({ description: "Classement de flair des votants." })
  voters(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Param("id", ParseUUIDPipe) id: string,
    @Query("period", new DefaultValuePipe("week")) period: string,
  ) {
    return this.seasons.voterRanking(id, identity.userId, parseRankingPeriod(period));
  }

  @Get(":id/credits")
  @ApiOkResponse({ description: "Page du générique des personnes ayant voté pendant la saison, sans bulletin individuel." })
  async credits(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Param("id", ParseUUIDPipe) id: string,
    @Query("cursor") cursor: string | undefined,
    @Query("limit", new DefaultValuePipe(20), ParseIntPipe) limit: number,
  ) {
    const page = await this.seasons.voterCreditsPage(
      id,
      identity.userId,
      cursor,
      limit,
    );
    return {
      ...page,
      shareUrl: this.config.publicBaseUrl
        ? new URL(`/generique/${id}`, this.config.publicBaseUrl).toString()
        : null,
    };
  }

}

@ApiTags("Régie des saisons")
@Controller("regie/seasons")
@RegieAccess()
export class SeasonsRegieController {
  private readonly seasons: SeasonsService;

  constructor(seasons: SeasonsService) {
    this.seasons = seasons;
  }

  @Post()
  @ApiBearerAuth()
  @ApiCreatedResponse({ description: "Saison créée avec son tableau et son calendrier configurables." })
  create(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Body() body: CreateSeasonDto,
  ) {
    return this.seasons.createSeason({ ...body, createdBy: identity.userId });
  }

  @Post(":seasonId/matches/:matchId/duel")
  @ApiBearerAuth()
  @ApiOkResponse({ description: "Associe au match un duel opposant les deux créateurs prévus." })
  attachDuel(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Param("seasonId", ParseUUIDPipe) seasonId: string,
    @Param("matchId", ParseUUIDPipe) matchId: string,
    @Body() body: AttachSeasonDuelDto,
  ) {
    return this.seasons.attachDuelToMatch(
      seasonId,
      matchId,
      body.duelId,
      identity.userId,
    );
  }
}
