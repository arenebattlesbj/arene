import {
  Controller,
  BadRequestException,
  Body,
  DefaultValuePipe,
  Get,
  Headers,
  ParseIntPipe,
  Post,
  Query,
  UseGuards,
} from "@nestjs/common";
import {
  ApiHeader,
  ApiOkResponse,
  ApiProperty,
  ApiPropertyOptional,
  ApiQuery,
  ApiTags,
  ApiUnauthorizedResponse,
} from "@nestjs/swagger";
import { ArrayMaxSize, IsArray, IsUUID } from "class-validator";
import { AuthGuard, CurrentIdentity, OptionalAuth } from "../auth/auth.guards.ts";
import type { AuthenticatedIdentity } from "../auth/auth.service.ts";
import { FeedService } from "./feed.service.ts";

class FeedViewsDto {
  @IsArray()
  @ArrayMaxSize(50)
  @IsUUID("all", { each: true })
  postIds!: string[];
}

class FeedItemResponse {
  @ApiProperty({ type: "string" }) id!: string;
  @ApiProperty({ enum: ["duel", "publication", "live", "ceremony"] }) type!: string;
  @ApiProperty({ format: "date-time" }) createdAt!: Date;
  @ApiProperty({ type: "object", additionalProperties: true }) content!: Record<string, unknown>;
  @ApiProperty() sponsored!: boolean;
  @ApiPropertyOptional({ type: "string", nullable: true }) sponsorBrandName!: string | null;
}

class FeedPageResponse {
  @ApiProperty({ type: [FeedItemResponse] }) items!: FeedItemResponse[];
  @ApiPropertyOptional({ type: "string", nullable: true }) nextCursor!: string | null;
  @ApiPropertyOptional({ type: "integer", minimum: 0 }) remainingDuelsToVote?: number;
  @ApiPropertyOptional({ type: "boolean" }) verdictsAvailable?: boolean;
  @ApiPropertyOptional({ type: "array", items: { type: "object" } }) trendingCreators?: Array<Record<string, unknown>>;
  @ApiPropertyOptional({ type: "array", items: { type: "object" } }) trendingHashtags?: Array<Record<string, unknown>>;
  @ApiPropertyOptional({ type: "array", items: { type: "object" } }) suggestedCreators?: Array<Record<string, unknown>>;
}

const FEED_MODES = ["pour_toi", "tendances", "suivis"] as const;
type FeedMode = (typeof FEED_MODES)[number];

@Controller("feed")
@ApiTags("Fil Pour toi")
@UseGuards(AuthGuard)
export class FeedController {
  private readonly feed: FeedService;

  constructor(feed: FeedService) {
    this.feed = feed;
  }

  @Get()
  @OptionalAuth()
  @ApiQuery({ name: "cursor", required: false, type: String })
  @ApiQuery({ name: "mode", required: false, enum: FEED_MODES })
  @ApiOkResponse({ type: FeedPageResponse })
  @ApiUnauthorizedResponse({ description: "Le jeton fourni est invalide." })
  page(
    @CurrentIdentity() identity: AuthenticatedIdentity | undefined,
    @Query("cursor") cursor: string | undefined,
    @Query("limit", new DefaultValuePipe(10), ParseIntPipe) limit: number,
    @Query("mode") modeInput: string | undefined,
  ) {
    if (modeInput !== undefined && !FEED_MODES.includes(modeInput as FeedMode)) {
      throw new BadRequestException("Le mode du fil est invalide.");
    }
    return this.feed.page(identity?.userId ?? null, cursor, limit, (modeInput ?? "pour_toi") as FeedMode);
  }

  @Post("views")
  @ApiHeader({ name: "idempotency-key", required: true })
  @ApiOkResponse({ schema: { type: "object", properties: { recorded: { type: "integer", minimum: 0 } } } })
  recordViews(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Headers("idempotency-key") idempotencyKey: string | undefined,
    @Body() body: FeedViewsDto,
  ) {
    if (!idempotencyKey || idempotencyKey.length < 8 || idempotencyKey.length > 128) {
      throw new BadRequestException("La clé d’idempotence est invalide.");
    }
    return this.feed.recordViewed(identity.userId, body.postIds);
  }
}
