import {
  Controller,
  DefaultValuePipe,
  Get,
  ParseIntPipe,
  Query,
  UseGuards,
} from "@nestjs/common";
import { ApiOkResponse, ApiQuery, ApiTags } from "@nestjs/swagger";
import { AuthGuard, CurrentIdentity, OptionalAuth } from "../auth/auth.guards.ts";
import type { AuthenticatedIdentity } from "../auth/auth.service.ts";
import { SearchService } from "./search.service.ts";

@Controller("search")
@ApiTags("Recherche")
@UseGuards(AuthGuard)
export class SearchController {
  private readonly searchService: SearchService;

  constructor(searchService: SearchService) {
    this.searchService = searchService;
  }

  @Get()
  @OptionalAuth()
  @ApiQuery({ name: "q", required: true, type: String, minLength: 2, maxLength: 80 })
  @ApiQuery({ name: "type", required: false, enum: ["all", "creators", "posts", "communities"] })
  @ApiQuery({ name: "cursor", required: false, type: String })
  @ApiQuery({ name: "limit", required: false, type: Number })
  @ApiOkResponse({ schema: { type: "object", properties: {
    items: { type: "array", items: { type: "object", additionalProperties: true } },
    nextCursor: { type: "string", nullable: true },
  } } })
  page(
    @CurrentIdentity() identity: AuthenticatedIdentity | undefined,
    @Query("q") query: string | undefined,
    @Query("type") type: string | undefined,
    @Query("cursor") cursor: string | undefined,
    @Query("limit", new DefaultValuePipe(20), ParseIntPipe) limit: number,
  ) {
    return this.searchService.search(query, type, identity?.userId ?? null, cursor, limit);
  }
}
