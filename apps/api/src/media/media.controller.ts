import {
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
import { IsBoolean, IsIn, IsInt, IsOptional, IsString, Max, MaxLength, Min } from "class-validator";
import { AuthGuard, CurrentIdentity, RegieAccess } from "../auth/auth.guards.ts";
import type { AuthenticatedIdentity } from "../auth/auth.service.ts";
import { MAX_IMAGE_BYTES, MAX_IMAGE_DIMENSION, MAX_VIDEO_BYTES } from "./media.ts";
import { MediaService } from "./media.service.ts";

class CreateMediaDto {
  @ApiProperty({
    enum: ["image", "video"],
    description: `Images : ${MAX_IMAGE_DIMENSION} px maximum par côté.`,
  })
  @IsIn(["image", "video"])
  mediaType!: "image" | "video";

  @ApiProperty({ enum: ["image/jpeg", "image/png", "image/webp", "video/mp4", "video/quicktime"] })
  @IsString()
  @MaxLength(100)
  contentType!: string;

  @ApiProperty({ minimum: 1, maximum: MAX_VIDEO_BYTES, description: "Images : 10 Mo maximum ; vidéos : 100 Mo maximum." })
  @IsInt()
  @Min(1)
  @Max(MAX_VIDEO_BYTES)
  sizeBytes!: number;
}

class UploadUrlResponse {
  @ApiProperty({ format: "uuid" }) mediaId!: string;
  @ApiProperty({ enum: ["uploading"] }) status!: string;
  @ApiProperty({ format: "uri" }) uploadUrl!: string;
  @ApiProperty({ type: "object", additionalProperties: { type: "string" } }) headers!: Record<string, string>;
  @ApiProperty() expiresInSeconds!: number;
}

class MediaStatusResponse {
  @ApiProperty({ format: "uuid" }) mediaId!: string;
  @ApiProperty({ enum: ["uploading", "queued", "processing", "pending_moderation", "ready", "rejected", "failed", "expired"] })
  status!: string;
  @ApiProperty({ enum: ["image", "video"] }) mediaType!: string;
  @ApiProperty({ type: "integer", nullable: true }) width!: number | null;
  @ApiProperty({ type: "integer", nullable: true }) height!: number | null;
  @ApiProperty({ type: "number", nullable: true }) durationSeconds!: number | null;
  @ApiProperty({ type: "string", nullable: true }) rejectionReason!: string | null;
  @ApiPropertyOptional({ type: "object", additionalProperties: { type: "string" } }) variants?: Record<string, string>;
}

class CompleteUploadResponse {
  @ApiProperty({ format: "uuid" }) mediaId!: string;
  @ApiProperty({ enum: ["queued", "processing", "pending_moderation", "ready", "rejected", "failed", "expired"] })
  status!: string;
}

class ModerationQueueItemResponse {
  @ApiProperty({ format: "uuid" }) id!: string;
  @ApiProperty({ enum: ["image", "video"] }) mediaType!: "image" | "video";
  @ApiProperty({ type: "number", nullable: true }) durationSeconds!: number | null;
  @ApiProperty({ type: "integer", nullable: true }) width!: number | null;
  @ApiProperty({ type: "integer", nullable: true }) height!: number | null;
  @ApiProperty({ format: "date-time" }) createdAt!: Date;
  @ApiProperty() authorPseudo!: string;
  @ApiProperty() authorVerified!: boolean;
}

class ModerationQueueResponse {
  @ApiProperty({ type: [ModerationQueueItemResponse] }) items!: ModerationQueueItemResponse[];
  @ApiPropertyOptional({ type: "string", nullable: true }) nextCursor!: string | null;
}

class ModerationPreviewResponse {
  @ApiProperty({ format: "uuid" }) mediaId!: string;
  @ApiProperty({ enum: ["image", "video"] }) mediaType!: string;
  @ApiProperty({ format: "uri" }) previewUrl!: string;
}

class ModerateMediaDto {
  @ApiProperty() @IsBoolean() approved!: boolean;
  @ApiPropertyOptional({ maxLength: 500 }) @IsOptional() @IsString() @MaxLength(500) reason?: string;
}

@Controller("media")
@ApiTags("Médias")
@ApiBearerAuth()
export class MediaController {
  private readonly media: MediaService;

  constructor(media: MediaService) {
    this.media = media;
  }

  @Post("uploads")
  @UseGuards(AuthGuard)
  @ApiHeader({ name: "idempotency-key", required: true })
  @ApiCreatedResponse({ type: UploadUrlResponse })
  async createUpload(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Headers("idempotency-key") idempotencyKey: string | undefined,
    @Body() body: CreateMediaDto,
  ) {
    return this.media.createUpload({
      ownerId: identity.userId,
      idempotencyKey: idempotencyKey ?? "",
      mediaType: body.mediaType,
      contentType: body.contentType,
      sizeBytes: body.sizeBytes,
    });
  }

  @Post(":id/complete")
  @HttpCode(200)
  @UseGuards(AuthGuard)
  @ApiOkResponse({ type: CompleteUploadResponse })
  async complete(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Param("id", ParseUUIDPipe) id: string,
  ) {
    return this.media.completeUpload(identity.userId, id);
  }

  @Get("moderation-queue")
  @RegieAccess()
  @ApiOkResponse({ type: ModerationQueueResponse })
  moderationQueue(
    @Query("cursor") cursor: string | undefined,
    @Query("limit", new DefaultValuePipe(20), ParseIntPipe) limit: number,
  ) {
    return this.media.moderationQueue(cursor, limit);
  }

  @Get(":id")
  @UseGuards(AuthGuard)
  @ApiOkResponse({ type: MediaStatusResponse })
  async status(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Param("id", ParseUUIDPipe) id: string,
  ) {
    return this.media.status(identity.userId, id);
  }

  @Get(":id/moderation-preview")
  @RegieAccess()
  @ApiOkResponse({ type: ModerationPreviewResponse })
  async moderationPreview(@Param("id", ParseUUIDPipe) id: string) {
    return this.media.moderationPreview(id);
  }

  @Post(":id/moderation")
  @HttpCode(200)
  @RegieAccess()
  @ApiOkResponse({ type: MediaStatusResponse })
  async moderate(
    @Param("id", ParseUUIDPipe) id: string,
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Body() body: ModerateMediaDto,
  ) {
    return this.media.moderate(id, body.approved, body.reason, identity.userId);
  }
}

@Controller("regie/createurs/:id/medias")
@ApiTags("Régie - médias des créateurs")
@ApiBearerAuth()
@RegieAccess()
export class RegieCreatorMediaController {
  private readonly media: MediaService;

  constructor(media: MediaService) {
    this.media = media;
  }

  @Get()
  @ApiOkResponse({ description: "Médias approuvés du créateur." })
  list(
    @Param("id", ParseUUIDPipe) creatorId: string,
    @Query("cursor") cursor: string | undefined,
    @Query("limit", new DefaultValuePipe(20), ParseIntPipe) limit: number,
  ) {
    return this.media.approvedCreatorMedia(creatorId, cursor, limit);
  }
}
