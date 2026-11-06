import {
  Body,
  Controller,
  DefaultValuePipe,
  Delete,
  Get,
  HttpCode,
  Param,
  ParseIntPipe,
  ParseUUIDPipe,
  Patch,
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
import { Transform } from "class-transformer";
import { IsBoolean, IsIn, IsOptional, IsString, IsUUID, MaxLength } from "class-validator";
import { AuthGuard, CurrentIdentity, RegieAccess } from "../auth/auth.guards.ts";
import type { AuthenticatedIdentity } from "../auth/auth.service.ts";
import { ProfileRateLimitGuard } from "./profile-rate-limit.guard.ts";
import { ProfilesService } from "./profiles.service.ts";
import { CREATOR_CAMP_COLOR_IDS } from "./profiles.ts";

class UpdateProfileDto {
  @ApiPropertyOptional({ nullable: true, maxLength: 80 })
  @Transform(({ value }) => (typeof value === "string" ? value.trim() : value))
  @IsOptional()
  @IsString()
  @MaxLength(80)
  category?: string | null;

  @ApiPropertyOptional({ nullable: true, maxLength: 500 })
  @Transform(({ value }) => (typeof value === "string" ? value.trim() : value))
  @IsOptional()
  @IsString()
  @MaxLength(500)
  presentation?: string | null;

  @ApiPropertyOptional({ nullable: true, maxLength: 30 })
  @Transform(({ value }) => (typeof value === "string" ? value.trim() : value))
  @IsOptional()
  @IsString()
  @MaxLength(30)
  campName?: string | null;

  @ApiPropertyOptional({ nullable: true, enum: CREATOR_CAMP_COLOR_IDS })
  @IsOptional()
  @IsString()
  @IsIn(CREATOR_CAMP_COLOR_IDS)
  campColorId?: string | null;

  @ApiPropertyOptional({ nullable: true, format: "uuid" })
  @IsOptional()
  @IsUUID()
  avatarMediaId?: string | null;

  @ApiPropertyOptional({ nullable: true, format: "uuid" })
  @IsOptional()
  @IsUUID()
  coverMediaId?: string | null;
}

class UpdateAccountPreferencesDto {
  @ApiPropertyOptional()
  @IsOptional()
  @IsBoolean()
  privateAccount?: boolean;

  @ApiPropertyOptional()
  @IsOptional()
  @IsBoolean()
  allowDuels?: boolean;

  @ApiPropertyOptional()
  @IsOptional()
  @IsBoolean()
  allowComments?: boolean;

  @ApiPropertyOptional()
  @IsOptional()
  @IsBoolean()
  showSeasonCredits?: boolean;

  @ApiPropertyOptional()
  @IsOptional()
  @IsBoolean()
  dataSaver?: boolean;
}

class ProfileResponse {
  @ApiProperty({ format: "uuid" }) id!: string;
  @ApiProperty() name!: string;
  @ApiProperty({ format: "date-time" }) createdAt!: Date;
  @ApiProperty({ type: "string", nullable: true }) category!: string | null;
  @ApiProperty({ type: "string", nullable: true }) presentation!: string | null;
  @ApiProperty({ type: "string", nullable: true }) campName!: string | null;
  @ApiProperty({ type: "string", nullable: true, enum: CREATOR_CAMP_COLOR_IDS })
  campColorId!: string | null;
  @ApiProperty() verified!: boolean;
  @ApiProperty({ type: "integer", minimum: 0 }) followers!: number;
  @ApiProperty({ type: "integer", minimum: 0 }) following!: number;
  @ApiProperty({ type: "integer", minimum: 0 }) publicationCount!: number;
  @ApiProperty({ type: "integer", minimum: 0 }) duelCount!: number;
  @ApiProperty({ type: "string", nullable: true }) avatarUrl!: string | null;
  @ApiProperty({ type: "string", nullable: true }) coverUrl!: string | null;
  @ApiProperty() isFollowing!: boolean;
  @ApiProperty({
    type: "object",
    nullable: true,
    properties: {
      name: { type: "string" },
      memberCount: { type: "integer", minimum: 0 },
      isMember: { type: "boolean" },
    },
  })
  tribe!: { name: string; memberCount: number; isMember: boolean } | null;
}

class ProfileConnectionResponse {
  @ApiProperty({ format: "uuid" }) id!: string;
  @ApiProperty() name!: string;
  @ApiProperty() verified!: boolean;
  @ApiProperty({ type: "string", nullable: true }) avatarUrl!: string | null;
  @ApiProperty({ type: "integer", minimum: 0 }) followers!: number;
  @ApiProperty() isFollowing!: boolean;
  @ApiProperty({ format: "date-time" }) createdAt!: Date;
}

class ProfileConnectionsPageResponse {
  @ApiProperty({ type: [ProfileConnectionResponse] }) items!: ProfileConnectionResponse[];
  @ApiProperty({ type: "string", nullable: true }) nextCursor!: string | null;
}

@Controller("profiles")
@ApiTags("Profils")
@ApiBearerAuth()
@ApiExtraModels(ProfileResponse, ProfileConnectionResponse, ProfileConnectionsPageResponse)
@UseGuards(AuthGuard)
export class ProfilesController {
  private readonly profiles: ProfilesService;

  constructor(profiles: ProfilesService) {
    this.profiles = profiles;
  }

  @Get("me")
  @ApiOkResponse({ type: ProfileResponse })
  async me(@CurrentIdentity() identity: AuthenticatedIdentity) {
    return this.profiles.getProfile(identity.userId, identity.userId);
  }

  @Get("communities")
  @ApiOkResponse({ description: "Tribus rejointes et tribus vérifiées à découvrir." })
  async communities(@CurrentIdentity() identity: AuthenticatedIdentity) {
    return this.profiles.communities(identity.userId);
  }

  @Patch("me")
  @ApiOkResponse({ type: ProfileResponse })
  async update(@CurrentIdentity() identity: AuthenticatedIdentity, @Body() body: UpdateProfileDto) {
    return this.profiles.updateProfile(identity.userId, body);
  }

  @Get("me/preferences")
  accountPreferences(@CurrentIdentity() identity: AuthenticatedIdentity) {
    return this.profiles.accountPreferences(identity.userId);
  }

  @Patch("me/preferences")
  updateAccountPreferences(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Body() body: UpdateAccountPreferencesDto,
  ) {
    return this.profiles.updateAccountPreferences(identity.userId, body);
  }

  @Get(":id")
  @ApiOkResponse({ type: ProfileResponse })
  async byId(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Param("id", ParseUUIDPipe) userId: string,
  ) {
    return this.profiles.getProfile(userId, identity.userId);
  }

  @Get(":id/tribe")
  @ApiOkResponse({ description: "Profil du créateur et activité récente de sa tribu." })
  async tribe(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Param("id", ParseUUIDPipe) userId: string,
  ) {
    return this.profiles.creatorTribePage(identity.userId, userId);
  }

  @Get(":id/followers")
  @ApiOkResponse({ type: ProfileConnectionsPageResponse })
  async followers(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Param("id", ParseUUIDPipe) userId: string,
    @Query("cursor") cursor: string | undefined,
    @Query("limit", new DefaultValuePipe(20), ParseIntPipe) limit: number,
  ) {
    return this.profiles.connections(userId, identity.userId, "followers", cursor, limit);
  }

  @Get(":id/following")
  @ApiOkResponse({ type: ProfileConnectionsPageResponse })
  async following(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Param("id", ParseUUIDPipe) userId: string,
    @Query("cursor") cursor: string | undefined,
    @Query("limit", new DefaultValuePipe(20), ParseIntPipe) limit: number,
  ) {
    return this.profiles.connections(userId, identity.userId, "following", cursor, limit);
  }

  @Post(":id/follow")
  @HttpCode(200)
  @UseGuards(ProfileRateLimitGuard)
  @ApiOkResponse({ type: ProfileResponse })
  async follow(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Param("id", ParseUUIDPipe) userId: string,
  ) {
    return this.profiles.follow(identity.userId, userId);
  }

  @Delete(":id/follow")
  @HttpCode(200)
  @UseGuards(ProfileRateLimitGuard)
  @ApiOkResponse({ type: ProfileResponse })
  async unfollow(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Param("id", ParseUUIDPipe) userId: string,
  ) {
    return this.profiles.unfollow(identity.userId, userId);
  }

  @Post(":id/tribe-membership")
  @HttpCode(200)
  @UseGuards(ProfileRateLimitGuard)
  @ApiOkResponse({ description: "Adhésion à la tribu du créateur." })
  async joinTribe(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Param("id", ParseUUIDPipe) creatorId: string,
  ) {
    return this.profiles.joinCreatorTribe(identity.userId, creatorId);
  }

  @Delete(":id/tribe-membership")
  @HttpCode(200)
  @UseGuards(ProfileRateLimitGuard)
  @ApiOkResponse({ description: "Désinscription de la tribu du créateur." })
  async leaveTribe(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Param("id", ParseUUIDPipe) creatorId: string,
  ) {
    return this.profiles.leaveCreatorTribe(identity.userId, creatorId);
  }
}

@Controller("regie/createurs")
@ApiTags("Régie - créateurs")
@ApiBearerAuth()
@RegieAccess()
export class RegieCreatorsController {
  private readonly profiles: ProfilesService;

  constructor(profiles: ProfilesService) {
    this.profiles = profiles;
  }

  @Get()
  @ApiOkResponse({ description: "Créateurs vérifiés et actifs." })
  list(
    @Query("q") q: string | undefined,
    @Query("cursor") cursor: string | undefined,
    @Query("limit", new DefaultValuePipe(20), ParseIntPipe) limit: number,
  ) {
    return this.profiles.regieCreators(q, cursor, limit);
  }
}
