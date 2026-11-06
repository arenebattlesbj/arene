import { Body, Controller, Get, Param, ParseUUIDPipe, Post, UseGuards } from "@nestjs/common";
import { ApiBearerAuth, ApiProperty, ApiPropertyOptional, ApiTags } from "@nestjs/swagger";
import { IsOptional, IsString, IsUUID, MaxLength, MinLength } from "class-validator";
import { AuthGuard, CurrentIdentity, RegieAccess } from "../auth/auth.guards.ts";
import type { AuthenticatedIdentity } from "../auth/auth.service.ts";
import { SupportService } from "./support.service.ts";

class SupportMessageDto {
  @ApiProperty({ maxLength: 120 })
  @IsString()
  @MinLength(1)
  @MaxLength(120)
  subject!: string;

  @ApiProperty({ maxLength: 4000 })
  @IsString()
  @MinLength(1)
  @MaxLength(4000)
  message!: string;

  @ApiPropertyOptional({ format: "uuid" })
  @IsOptional()
  @IsUUID()
  attachmentMediaId?: string;
}

class SupportReplyDto {
  @ApiProperty({ maxLength: 4000 })
  @IsString()
  @MinLength(1)
  @MaxLength(4000)
  message!: string;
}

@Controller("support")
@ApiTags("Aide")
@ApiBearerAuth()
@UseGuards(AuthGuard)
export class SupportController {
  private readonly support: SupportService;

  constructor(support: SupportService) {
    this.support = support;
  }

  @Post("messages")
  create(@CurrentIdentity() identity: AuthenticatedIdentity, @Body() body: SupportMessageDto) {
    return this.support.create(identity.userId, body);
  }

  @Get("messages")
  messages(@CurrentIdentity() identity: AuthenticatedIdentity) {
    return this.support.messages(identity.userId);
  }
}

@Controller("regie/support/messages")
@ApiTags("Régie — aide")
@ApiBearerAuth()
@RegieAccess()
export class SupportRegieController {
  private readonly support: SupportService;

  constructor(support: SupportService) {
    this.support = support;
  }

  @Get()
  inbox() {
    return this.support.inbox();
  }

  @Post(":id/reply")
  reply(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Param("id", ParseUUIDPipe) messageId: string,
    @Body() body: SupportReplyDto,
  ) {
    return this.support.reply(identity.userId, messageId, body);
  }
}
