import {
  Body,
  Controller,
  DefaultValuePipe,
  Get,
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
  ApiExtraModels,
  ApiOkResponse,
  ApiProperty,
  ApiPropertyOptional,
  ApiTags,
} from "@nestjs/swagger";
import { IsIn, IsOptional, IsString, IsUUID, MaxLength, MinLength } from "class-validator";
import { AuthGuard, CurrentIdentity, RegieAccess } from "../auth/auth.guards.ts";
import type { AuthenticatedIdentity } from "../auth/auth.service.ts";
import { BlocksService } from "./blocks.service.ts";
import { REPORT_CATEGORIES } from "./moderation.ts";
import { ModerationService } from "./moderation.service.ts";

const TARGET_TYPES = ["account", "post", "story", "comment", "duel", "challenge"] as const;
const DECISIONS = ["dismiss", "hide", "restore", "suspend_7_days"] as const;

class CreateReportDto {
  @ApiProperty({ enum: TARGET_TYPES }) @IsIn(TARGET_TYPES) targetType!: (typeof TARGET_TYPES)[number];
  @ApiProperty({ format: "uuid" }) @IsUUID("4") targetId!: string;
  @ApiProperty({ enum: REPORT_CATEGORIES }) @IsIn(REPORT_CATEGORIES) category!: (typeof REPORT_CATEGORIES)[number];
  @ApiPropertyOptional({ maxLength: 500 }) @IsOptional() @IsString() @MaxLength(500) comment?: string;
}

class ModerationDecisionDto {
  @ApiProperty({ enum: DECISIONS }) @IsIn(DECISIONS) decision!: (typeof DECISIONS)[number];
  @ApiProperty({ minLength: 1, maxLength: 500 }) @IsString() @MinLength(1) @MaxLength(500) reason!: string;
}

class BlockResponse {
  @ApiProperty({ format: "uuid" }) userId!: string;
  @ApiProperty() name!: string;
  @ApiProperty({ format: "date-time" }) createdAt!: Date;
}

@Controller("moderation")
@ApiTags("Modération")
@ApiBearerAuth()
@ApiExtraModels(BlockResponse)
export class ModerationController {
  private readonly moderation: ModerationService;
  private readonly blocks: BlocksService;

  constructor(moderation: ModerationService, blocks: BlocksService) {
    this.moderation = moderation;
    this.blocks = blocks;
  }

  @Post("reports")
  @UseGuards(AuthGuard)
  @HttpCode(201)
  @ApiOkResponse({ description: "Signalement enregistré sans sanction automatique." })
  report(@CurrentIdentity() identity: AuthenticatedIdentity, @Body() body: CreateReportDto) {
    return this.moderation.report(identity.userId, body);
  }

  @Get("reports")
  @RegieAccess()
  @ApiOkResponse({ description: "File des signalements ouverts, réservée à la régie et aux admins." })
  reports(
    @Query("cursor") cursor: string | undefined,
    @Query("limit", new DefaultValuePipe(20), ParseIntPipe) limit: number,
  ) {
    return this.moderation.reportQueue(cursor, limit);
  }

  @Post("reports/:id/decision")
  @RegieAccess()
  @ApiOkResponse({ description: "Décision tracée, appliquée une seule fois." })
  decide(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Param("id", ParseUUIDPipe) reportId: string,
    @Body() body: ModerationDecisionDto,
  ) {
    return this.moderation.decide(identity.userId, reportId, body.decision, body.reason);
  }

  @Get("blocks")
  @UseGuards(AuthGuard)
  @ApiOkResponse({ type: [BlockResponse] })
  listBlocks(@CurrentIdentity() identity: AuthenticatedIdentity) {
    return this.blocks.list(identity.userId);
  }

  @Post("blocks/:userId")
  @UseGuards(AuthGuard)
  @HttpCode(204)
  @ApiOkResponse({ description: "Le compte est masqué dans les deux sens." })
  async block(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Param("userId", ParseUUIDPipe) userId: string,
  ) {
    await this.blocks.block(identity.userId, userId);
  }

  @Post("blocks/:userId/unblock")
  @UseGuards(AuthGuard)
  @HttpCode(204)
  @ApiOkResponse({ description: "Le blocage est retiré." })
  async unblock(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Param("userId", ParseUUIDPipe) userId: string,
  ) {
    await this.blocks.unblock(identity.userId, userId);
  }
}
