import {
  BadRequestException,
  Body,
  Controller,
  DefaultValuePipe,
  Get,
  Headers,
  HttpCode,
  Param,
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
  ApiTags,
} from "@nestjs/swagger";
import { IsBoolean, IsIn, IsOptional, IsString, IsUUID, MaxLength, MinLength } from "class-validator";
import { AuthGuard, CurrentIdentity, RegieAccess } from "../auth/auth.guards.ts";
import type { AuthenticatedIdentity } from "../auth/auth.service.ts";
import { CreatorApplicationsService } from "./creator-applications.service.ts";

class SubmitCreatorApplicationDto {
  @ApiProperty({ minLength: 1, maxLength: 40 })
  @IsString()
  @MinLength(1)
  @MaxLength(40)
  creatorName!: string;

  @ApiProperty({ minLength: 1, maxLength: 80 })
  @IsString()
  @MinLength(1)
  @MaxLength(80)
  category!: string;

  @ApiProperty({ format: "uuid" })
  @IsUUID()
  mediaId!: string;

  @ApiProperty()
  @IsBoolean()
  rulesAccepted!: boolean;
}

class CreatorApplicationDecisionDto {
  @ApiProperty({ enum: ["accept", "reject"] })
  @IsIn(["accept", "reject"])
  decision!: "accept" | "reject";

  @ApiPropertyOptional({ maxLength: 500 })
  @IsOptional()
  @IsString()
  @MaxLength(500)
  reason?: string;
}

class CreatorApplicationResponse {
  @ApiProperty({ format: "uuid" }) id!: string;
  @ApiProperty({ maxLength: 40 }) creatorName!: string;
  @ApiProperty({ maxLength: 80 }) category!: string;
  @ApiProperty({ format: "uuid" }) mediaId!: string;
  @ApiProperty({ enum: ["pending", "accepted", "rejected"] }) status!: string;
  @ApiProperty({ type: "string", nullable: true }) reason!: string | null;
  @ApiProperty({ format: "date-time" }) createdAt!: Date;
}

@Controller("profiles/me/creator-application")
@ApiTags("Profils")
@ApiBearerAuth()
@UseGuards(AuthGuard)
export class CreatorApplicationController {
  private readonly applications: CreatorApplicationsService;

  constructor(applications: CreatorApplicationsService) {
    this.applications = applications;
  }

  @Get()
  @ApiOkResponse({ description: "État de la demande du compte connecté." })
  mine(@CurrentIdentity() identity: AuthenticatedIdentity) {
    return this.applications.mine(identity.userId);
  }

  @Post()
  @HttpCode(201)
  @ApiHeader({ name: "idempotency-key", required: true })
  @ApiCreatedResponse({ type: CreatorApplicationResponse })
  submit(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Headers("idempotency-key") idempotencyKey: string | undefined,
    @Body() body: SubmitCreatorApplicationDto,
  ) {
    return this.applications.submit(identity.userId, body, idempotencyKey);
  }
}

@Controller("regie/createurs/demandes")
@ApiTags("Régie - créateurs")
@ApiBearerAuth()
@RegieAccess()
export class RegieCreatorApplicationsController {
  private readonly applications: CreatorApplicationsService;

  constructor(applications: CreatorApplicationsService) {
    this.applications = applications;
  }

  @Get()
  @ApiOkResponse({ description: "Demandes de créateur en attente, avec leur média." })
  pending(@Query("limit", new DefaultValuePipe(20), ParseIntPipe) limit: number) {
    return this.applications.pending(limit);
  }

  @Post(":id/decision")
  @HttpCode(200)
  @ApiHeader({ name: "idempotency-key", required: true })
  @ApiOkResponse({ type: CreatorApplicationResponse })
  decide(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Param("id", ParseUUIDPipe) id: string,
    @Headers("idempotency-key") key: string | undefined,
    @Body() body: CreatorApplicationDecisionDto,
  ) {
    if (!key || key.trim().length < 16 || key.length > 128) {
      throw new BadRequestException("Une clé d’envoi valide est requise.");
    }
    return this.applications.decide(identity.userId, id, body.decision, body.reason, key);
  }
}
