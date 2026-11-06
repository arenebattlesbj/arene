import {
  Body,
  Controller,
  Get,
  Param,
  ParseUUIDPipe,
  Post,
  UseGuards,
} from "@nestjs/common";
import { ApiBearerAuth, ApiCreatedResponse, ApiOkResponse, ApiTags } from "@nestjs/swagger";
import {
  ArrayMaxSize,
  ArrayMinSize,
  IsArray,
  IsIn,
  IsISO8601,
  IsOptional,
  IsString,
  IsUUID,
  Length,
  Matches,
  MaxLength,
} from "class-validator";
import { AuthGuard, CurrentIdentity, RegieAccess } from "../auth/auth.guards.ts";
import type { AuthenticatedIdentity } from "../auth/auth.service.ts";
import { ChallengesService } from "./challenges.service.ts";

class SubmitChallengeDto {
  @IsOptional()
  @IsString()
  @MaxLength(500)
  body?: string;

  @IsArray()
  @ArrayMinSize(1)
  @ArrayMaxSize(10)
  @IsUUID("4", { each: true })
  mediaIds!: string[];
}

class VoteChallengeDto {
  @IsUUID("4")
  submissionId!: string;
}

class OpenShareDto {
  @IsString()
  @Length(32, 128)
  token!: string;
}

class JoinWeeklyCampDto {
  @IsIn(["A", "B"])
  side!: "A" | "B";
}

class CreateWeeklyCampDto {
  @IsString()
  @Matches(/^\d{4}-\d{2}-\d{2}$/u)
  weekStart!: string;

  @IsISO8601()
  startsAt!: string;

  @IsISO8601()
  endsAt!: string;

  @IsString()
  @Length(1, 80)
  nameA!: string;

  @IsString()
  @Length(1, 80)
  nameB!: string;
}

class CreateCommunityChallengeDto {
  @IsIn(["flash", "sunday_photo"])
  kind!: "flash" | "sunday_photo";

  @IsString()
  @Length(1, 120)
  title!: string;

  @IsString()
  @Length(1, 200)
  theme!: string;

  @IsISO8601()
  startsAt!: string;

  @IsISO8601()
  endsAt!: string;
}

@ApiTags("Défis et quêtes")
@ApiBearerAuth()
@UseGuards(AuthGuard)
@Controller("challenges")
export class ChallengesController {
  private readonly challenges: ChallengesService;

  constructor(challenges: ChallengesService) {
    this.challenges = challenges;
  }

  @Get("daily")
  @ApiOkResponse({ description: "Progression des quêtes quotidiennes selon l’horloge du serveur." })
  daily(@CurrentIdentity() identity: AuthenticatedIdentity) {
    return this.challenges.dailyQuests(identity.userId);
  }

  @Get("active")
  @ApiOkResponse({ description: "Défis actuellement ouverts à la participation." })
  active() {
    return this.challenges.activeChallenges();
  }

  @Post("shares")
  @ApiCreatedResponse({ description: "Lien Arène de partage créé." })
  createShare(@CurrentIdentity() identity: AuthenticatedIdentity) {
    return this.challenges.createShareLink(identity.userId);
  }

  @Post("shares/open")
  @ApiOkResponse({ description: "Indique si l’ouverture du lien par un autre membre a été comptabilisée." })
  openShare(@CurrentIdentity() identity: AuthenticatedIdentity, @Body() body: OpenShareDto) {
    return this.challenges.openShareLink(body.token, identity.userId);
  }

  @Get("camps/current")
  @ApiOkResponse({ description: "Camp de la semaine courante au Bénin, selon l’horloge serveur." })
  currentCamp(@CurrentIdentity() identity: AuthenticatedIdentity) {
    return this.challenges.currentWeeklyCamp(identity.userId);
  }

  @Get("camps/:weekStart")
  @ApiOkResponse({ description: "Deux camps de la semaine, compteurs calculés côté serveur et choix du membre." })
  camp(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Param("weekStart") weekStart: string,
  ) {
    return this.challenges.weeklyCamp(weekStart, identity.userId);
  }

  @Post("camps/:weekStart/join")
  @ApiOkResponse({ description: "Camp hebdomadaire choisi." })
  joinCamp(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Param("weekStart") weekStart: string,
    @Body() body: JoinWeeklyCampDto,
  ) {
    return this.challenges.joinWeeklyCamp(weekStart, identity.userId, body.side);
  }

  @Post(":id/submissions")
  @ApiCreatedResponse({ description: "Réponse envoyée à la modération avant toute diffusion." })
  submit(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Param("id", ParseUUIDPipe) challengeId: string,
    @Body() body: SubmitChallengeDto,
  ) {
    return this.challenges.submitChallenge(challengeId, identity.userId, {
      body: body.body ?? null,
      mediaIds: body.mediaIds,
    });
  }

  @Post(":id/votes")
  @ApiOkResponse({ description: "Vote public enregistré une fois pour ce défi." })
  vote(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Param("id", ParseUUIDPipe) challengeId: string,
    @Body() body: VoteChallengeDto,
  ) {
    return this.challenges.voteChallengeEntry(
      challengeId,
      body.submissionId,
      identity.userId,
      identity.accountVerified,
    );
  }

  @Get(":id/entries")
  @ApiOkResponse({ description: "Réponses approuvées proposées au vote public du défi." })
  entries(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Param("id", ParseUUIDPipe) challengeId: string,
  ) {
    return this.challenges.challengeEntries(challengeId, identity.userId);
  }

  @Get(":id/winners")
  @ApiOkResponse({ description: "Trois réponses les mieux classées après la clôture du vote public." })
  winners(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Param("id", ParseUUIDPipe) challengeId: string,
  ) {
    return this.challenges.challengeWinners(challengeId, identity.userId);
  }
}

@ApiTags("Régie des défis")
@Controller("regie/challenges")
@RegieAccess()
export class ChallengesRegieController {
  private readonly challenges: ChallengesService;

  constructor(challenges: ChallengesService) {
    this.challenges = challenges;
  }

  @Post()
  @ApiBearerAuth()
  @ApiCreatedResponse({ description: "Défi planifié." })
  createChallenge(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Body() body: CreateCommunityChallengeDto,
  ) {
    return this.challenges.createCommunityChallenge({ ...body, createdBy: identity.userId });
  }

  @Post("weekly-camps")
  @ApiBearerAuth()
  @ApiCreatedResponse({ description: "Camps de la semaine planifiés." })
  createWeeklyCamp(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Body() body: CreateWeeklyCampDto,
  ) {
    return this.challenges.createWeeklyCamp({ ...body, createdBy: identity.userId });
  }
}
