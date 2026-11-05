import {
  Body,
  BadRequestException,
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
  ApiTags,
} from "@nestjs/swagger";
import { IsBoolean, IsIn, IsString, Length } from "class-validator";
import { AuthGuard, CurrentIdentity } from "../auth/auth.guards.ts";
import type { AuthenticatedIdentity } from "../auth/auth.service.ts";
import {
  NOTIFICATION_CATEGORIES,
  NOTIFICATION_FILTERS,
  type NotificationCategory,
  type NotificationFilter,
} from "./notifications.ts";
import { NotificationsService } from "./push-sender.ts";

class RegisterPushTokenDto {
  @ApiProperty({ minLength: 32, maxLength: 4096 })
  @IsString()
  @Length(32, 4096)
  token!: string;
}

class NotificationPreferenceDto {
  @ApiProperty({ enum: NOTIFICATION_CATEGORIES })
  @IsIn(NOTIFICATION_CATEGORIES)
  category!: NotificationCategory;

  @ApiProperty()
  @IsBoolean()
  pushEnabled!: boolean;
}

class NotificationResponse {
  @ApiProperty({ format: "uuid" }) id!: string;
  @ApiProperty({ enum: NOTIFICATION_CATEGORIES }) category!: NotificationCategory;
  @ApiProperty({ maxLength: 120 }) title!: string;
  @ApiProperty({ maxLength: 240 }) body!: string;
  @ApiProperty() routeType!: string;
  @ApiProperty() routeId!: string;
  @ApiProperty({ format: "date-time" }) createdAt!: Date;
  @ApiProperty({ type: "string", format: "date-time", nullable: true }) readAt!: Date | null;
  @ApiProperty({ type: "string", nullable: true }) sourceUserName!: string | null;
  @ApiProperty({ type: "string", nullable: true }) sourceAvatarUrl!: string | null;
}

class NotificationPageResponse {
  @ApiProperty({ type: [NotificationResponse] }) items!: NotificationResponse[];
  @ApiProperty({ type: "string", nullable: true }) nextCursor!: string | null;
}

class NotificationPreferenceResponse {
  @ApiProperty({ enum: NOTIFICATION_CATEGORIES }) category!: NotificationCategory;
  @ApiProperty() pushEnabled!: boolean;
}

class NotificationPreferencesResponse {
  @ApiProperty({ type: [NotificationPreferenceResponse] }) items!: NotificationPreferenceResponse[];
}

@Controller("notifications")
@ApiTags("Notifications")
@ApiBearerAuth()
@ApiExtraModels(NotificationResponse, NotificationPageResponse, NotificationPreferencesResponse)
@UseGuards(AuthGuard)
export class NotificationsController {
  private readonly notifications: NotificationsService;

  constructor(notifications: NotificationsService) {
    this.notifications = notifications;
  }

  @Get()
  @ApiOkResponse({ type: NotificationPageResponse })
  inbox(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Query("cursor") cursor: string | undefined,
    @Query("limit", new DefaultValuePipe(20), ParseIntPipe) limit: number,
    @Query("filter") filterInput: string | undefined,
  ) {
    if (filterInput !== undefined && !NOTIFICATION_FILTERS.includes(filterInput as NotificationFilter)) {
      throw new BadRequestException("Le filtre des notifications est invalide.");
    }
    return this.notifications.inbox(identity.userId, cursor, limit, (filterInput ?? "all") as NotificationFilter);
  }

  @Get("unread-count")
  @ApiOkResponse({ schema: { type: "object", properties: { count: { type: "integer", minimum: 0 } } } })
  unreadCount(@CurrentIdentity() identity: AuthenticatedIdentity) {
    return this.notifications.unreadCount(identity.userId);
  }

  @Post("tokens")
  @HttpCode(204)
  @ApiOkResponse({ description: "Jeton enregistré et chiffré, sans le renvoyer." })
  async registerToken(@CurrentIdentity() identity: AuthenticatedIdentity, @Body() body: RegisterPushTokenDto) {
    await this.notifications.registerToken(identity.userId, identity.deviceId, body.token);
  }

  @Delete("tokens")
  @HttpCode(204)
  @ApiOkResponse({ description: "Jeton de l’appareil courant révoqué." })
  async unregisterToken(@CurrentIdentity() identity: AuthenticatedIdentity) {
    await this.notifications.unregisterDevice(identity.userId, identity.deviceId);
  }

  @Post(":id/read")
  @HttpCode(200)
  @ApiOkResponse({ schema: { type: "object", properties: { read: { type: "boolean" } } } })
  async markRead(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Param("id", ParseUUIDPipe) notificationId: string,
  ) {
    const read = await this.notifications.markRead(identity.userId, notificationId);
    return { read };
  }

  @Post("read-all")
  @HttpCode(200)
  @ApiOkResponse({ schema: { type: "object", properties: { updated: { type: "integer" } } } })
  async markAllRead(@CurrentIdentity() identity: AuthenticatedIdentity) {
    return { updated: await this.notifications.markAllRead(identity.userId) };
  }

  @Get("preferences")
  @ApiOkResponse({ type: NotificationPreferencesResponse })
  async preferences(@CurrentIdentity() identity: AuthenticatedIdentity) {
    return { items: await this.notifications.preferences(identity.userId) };
  }

  @Patch("preferences")
  @HttpCode(204)
  @ApiOkResponse({ description: "Préférence push mise à jour." })
  async setPreference(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Body() body: NotificationPreferenceDto,
  ) {
    await this.notifications.setPreference(identity.userId, body.category, body.pushEnabled);
  }
}
