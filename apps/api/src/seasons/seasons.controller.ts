import {
  Body,
  Controller,
  DefaultValuePipe,
  Get,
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
  ArrayUnique,
  IsArray,
  IsISO8601,
  IsString,
  IsUUID,
  Length,
} from "class-validator";
import { AuthGuard, CurrentIdentity, RegieAccess } from "../auth/auth.guards.ts";
import type { AuthenticatedIdentity } from "../auth/auth.service.ts";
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
  @ArrayUnique()
  @IsUUID("4", { each: true })
  participantIds!: string[];

  @IsArray()
  @ArrayMinSize(1)
  @IsISO8601({}, { each: true })
  roundSchedule!: string[];
}

@ApiTags("Saisons")
@ApiBearerAuth()
@UseGuards(AuthGuard)
@Controller("seasons")
export class SeasonsController {
  private readonly seasons: SeasonsService;

  constructor(seasons: SeasonsService) {
    this.seasons = seasons;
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
  tribes(@Param("id", ParseUUIDPipe) id: string) {
    return this.seasons.tribeRanking(id);
  }

  @Get(":id/credits")
  @ApiOkResponse({ description: "Page du générique des personnes ayant voté pendant la saison, sans bulletin individuel." })
  credits(
    @Param("id", ParseUUIDPipe) id: string,
    @Query("cursor") cursor: string | undefined,
    @Query("limit", new DefaultValuePipe(20), ParseIntPipe) limit: number,
  ) {
    return this.seasons.voterCreditsPage(id, cursor, limit);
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
}
