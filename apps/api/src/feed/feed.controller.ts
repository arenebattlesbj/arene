import {
  Controller,
  DefaultValuePipe,
  Get,
  ParseIntPipe,
  Query,
  UseGuards,
} from "@nestjs/common";
import {
  ApiBearerAuth,
  ApiOkResponse,
  ApiProperty,
  ApiPropertyOptional,
  ApiTags,
} from "@nestjs/swagger";
import { AuthGuard, CurrentIdentity } from "../auth/auth.guards.ts";
import type { AuthenticatedIdentity } from "../auth/auth.service.ts";
import { FeedService } from "./feed.service.ts";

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
}

@Controller("feed")
@ApiTags("Fil Pour toi")
@ApiBearerAuth()
@UseGuards(AuthGuard)
export class FeedController {
  private readonly feed: FeedService;

  constructor(feed: FeedService) {
    this.feed = feed;
  }

  @Get()
  @ApiOkResponse({ type: FeedPageResponse })
  page(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Query("cursor") cursor: string | undefined,
    @Query("limit", new DefaultValuePipe(10), ParseIntPipe) limit: number,
  ) {
    return this.feed.page(identity.userId, cursor, limit);
  }
}
