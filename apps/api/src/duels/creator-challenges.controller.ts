import {
  Body,
  Controller,
  Get,
  Headers,
  HttpCode,
  Param,
  ParseUUIDPipe,
  Post,
  UseGuards,
} from "@nestjs/common";
import {
  ApiBearerAuth,
  ApiHeader,
  ApiOkResponse,
  ApiProperty,
  ApiPropertyOptional,
  ApiTags,
} from "@nestjs/swagger";
import { IsDateString, IsIn, IsOptional, IsString, IsUUID, Length } from "class-validator";
import { AuthGuard, CurrentIdentity, RegieAccess } from "../auth/auth.guards.ts";
import type { AuthenticatedIdentity } from "../auth/auth.service.ts";
import { CreatorChallengesService } from "./creator-challenges.service.ts";

class CreateCreatorChallengeDto {
  @ApiProperty({ minLength: 1, maxLength: 200 })
  @IsString()
  @Length(1, 200)
  question!: string;

  @ApiProperty({ format: "uuid" })
  @IsUUID()
  mediaId!: string;
}

class RespondCreatorChallengeDto {
  @ApiProperty({ enum: ["accept", "reject"] })
  @IsIn(["accept", "reject"])
  decision!: "accept" | "reject";

  @ApiPropertyOptional({ format: "uuid" })
  @IsOptional()
  @IsUUID()
  mediaId?: string;
}

class ScheduleCreatorChallengeDto {
  @ApiProperty({ format: "date-time" })
  @IsDateString()
  opensAt!: string;

  @ApiProperty({ format: "date-time" })
  @IsDateString()
  votingClosesAt!: string;
}

@Controller("creator-challenges")
@ApiTags("Défis entre créateurs")
@ApiBearerAuth()
@UseGuards(AuthGuard)
export class CreatorChallengesController {
  private readonly challenges: CreatorChallengesService;

  constructor(challenges: CreatorChallengesService) {
    this.challenges = challenges;
  }

  @Get()
  @ApiOkResponse({ description: "Défis envoyés et reçus par le compte connecté." })
  mine(@CurrentIdentity() identity: AuthenticatedIdentity) {
    return this.challenges.mine(identity.userId);
  }

  @Post(":targetId")
  @HttpCode(201)
  @ApiHeader({ name: "idempotency-key", required: true })
  @ApiOkResponse({ description: "Défi envoyé à un créateur vérifié." })
  create(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Param("targetId", ParseUUIDPipe) targetId: string,
    @Headers("idempotency-key") idempotencyKey: string | undefined,
    @Body() body: CreateCreatorChallengeDto,
  ) {
    return this.challenges.create(
      identity.userId,
      targetId,
      body.question,
      body.mediaId,
      idempotencyKey,
    );
  }

  @Post(":id/response")
  @HttpCode(200)
  @ApiOkResponse({ description: "Réponse du créateur défié." })
  respond(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Param("id", ParseUUIDPipe) id: string,
    @Body() body: RespondCreatorChallengeDto,
  ) {
    return this.challenges.respond(identity.userId, id, body.decision, body.mediaId);
  }
}

@Controller("regie/creator-challenges")
@ApiTags("Régie - défis créateurs")
@ApiBearerAuth()
@RegieAccess()
export class RegieCreatorChallengesController {
  private readonly challenges: CreatorChallengesService;

  constructor(challenges: CreatorChallengesService) {
    this.challenges = challenges;
  }

  @Get()
  @ApiOkResponse({ description: "Défis acceptés à programmer en duel." })
  queue() {
    return this.challenges.regieQueue();
  }

  @Post(":id/schedule")
  @HttpCode(200)
  @ApiOkResponse({ description: "Duel créé à partir du défi accepté." })
  schedule(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Param("id", ParseUUIDPipe) id: string,
    @Body() body: ScheduleCreatorChallengeDto,
  ) {
    return this.challenges.schedule(identity.userId, id, body.opensAt, body.votingClosesAt);
  }
}
