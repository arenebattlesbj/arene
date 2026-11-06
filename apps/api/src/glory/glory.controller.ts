import {
  Body,
  Controller,
  Get,
  HttpCode,
  Param,
  ParseUUIDPipe,
  Patch,
  Post,
  UseGuards,
} from "@nestjs/common";
import {
  ApiBearerAuth,
  ApiOkResponse,
  ApiProperty,
  ApiResponse,
  ApiTags,
} from "@nestjs/swagger";
import { IsIn, IsString, Matches } from "class-validator";
import { AuthGuard, CurrentIdentity, RegieAccess } from "../auth/auth.guards.ts";
import type { AuthenticatedIdentity } from "../auth/auth.service.ts";
import { GloryService } from "./glory.service.ts";

class SelectTitleDto {
  @ApiProperty({ minLength: 1, maxLength: 80 })
  @IsString()
  @Matches(/^[a-z0-9-]+$/u)
  titleCode!: string;
}

class JuryResponseDto {
  @ApiProperty({ enum: ["accept", "decline"] })
  @IsString()
  @IsIn(["accept", "decline"])
  response!: "accept" | "decline";
}

class GloryAwardResponse {
  @ApiProperty() code!: string;
  @ApiProperty({ enum: ["badge", "trophy", "title"] }) kind!: string;
  @ApiProperty({ enum: ["creator", "voter", "tribe"] }) family!: string;
  @ApiProperty() name!: string;
  @ApiProperty() condition!: string;
  @ApiProperty({ format: "date-time" }) awardedAt!: Date;
  @ApiProperty() seasonKey!: string;
}

class GloryBadgeResponse {
  @ApiProperty() code!: string;
  @ApiProperty({ enum: ["creator", "voter", "tribe"] }) family!: string;
  @ApiProperty() name!: string;
  @ApiProperty() condition!: string;
  @ApiProperty() earned!: boolean;
  @ApiProperty({ type: "number", nullable: true, description: "Part des détenteurs, arrondie à un chiffre." })
  rarityPercent!: number | null;
}

class GloryStreakResponse {
  @ApiProperty({ type: "string", nullable: true, format: "date" }) lastActivityDay!: string | null;
  @ApiProperty({ minimum: 0 }) voteStreakDays!: number;
  @ApiProperty({ minimum: 0 }) predictionStreak!: number;
}

class JuryInvitationResponse {
  @ApiProperty({ format: "uuid" }) invitationId!: string;
  @ApiProperty({ format: "uuid" }) battleId!: string;
  @ApiProperty({ format: "date-time" }) invitedAt!: Date;
}

class GloryProfileResponse {
  @ApiProperty({ minimum: 0 }) flair!: number;
  @ApiProperty({ minimum: 0 }) decisiveVotes!: number;
  @ApiProperty({ type: GloryStreakResponse }) streak!: GloryStreakResponse;
  @ApiProperty({ minimum: 0, maximum: 2 }) freezes!: number;
  @ApiProperty({ type: [GloryAwardResponse] }) awards!: GloryAwardResponse[];
  @ApiProperty({ type: [GloryBadgeResponse] }) badges!: GloryBadgeResponse[];
  @ApiProperty({ type: "string", nullable: true }) selectedTitle!: string | null;
  @ApiProperty({ type: [JuryInvitationResponse] }) pendingJuryInvitations!: JuryInvitationResponse[];
}

class TitleCatalogItemResponse {
  @ApiProperty() code!: string;
  @ApiProperty() name!: string;
  @ApiProperty({ enum: ["creator", "voter", "tribe"] }) family!: string;
  @ApiProperty() selected!: boolean;
}

class TitleCatalogResponse {
  @ApiProperty({ type: [TitleCatalogItemResponse] }) items!: TitleCatalogItemResponse[];
}

class JuryInvitationResultResponse {
  @ApiProperty({ enum: ["accepted", "declined"] }) status!: string;
}

@Controller("glory")
@ApiTags("Gloire et flair")
@ApiBearerAuth()
@ApiResponse({ status: 401, description: "Connexion requise." })
@UseGuards(AuthGuard)
export class GloryController {
  private readonly glory: GloryService;

  constructor(glory: GloryService) {
    this.glory = glory;
  }

  @Get("profile")
  @ApiOkResponse({ type: GloryProfileResponse })
  profile(@CurrentIdentity() identity: AuthenticatedIdentity) {
    return this.glory.getProfile(identity.userId);
  }

  @Get("titles")
  @ApiOkResponse({ type: TitleCatalogResponse })
  async titles(@CurrentIdentity() identity: AuthenticatedIdentity) {
    return { items: await this.glory.getTitleCatalog(identity.userId) };
  }

  @Patch("title")
  @ApiOkResponse({ description: "Le titre actif a été changé." })
  @ApiResponse({ status: 400, description: "Le code du titre est invalide." })
  @ApiResponse({ status: 404, description: "Ce titre n’a pas été gagné ou n’existe pas." })
  selectTitle(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Body() input: SelectTitleDto,
  ) {
    return this.glory.selectTitle(identity.userId, input.titleCode);
  }

  @Post("jury/invitations/:invitationId")
  @HttpCode(200)
  @ApiOkResponse({ type: JuryInvitationResultResponse })
  @ApiResponse({ status: 400, description: "La réponse à l’invitation est invalide." })
  @ApiResponse({ status: 404, description: "Invitation introuvable." })
  @ApiResponse({ status: 409, description: "L’invitation n’est plus ouverte." })
  respondToJuryInvitation(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Param("invitationId", new ParseUUIDPipe({ version: "4" })) invitationId: string,
    @Body() input: JuryResponseDto,
  ) {
    return this.glory.respondToJuryInvitation(
      invitationId,
      identity.userId,
      input.response === "accept",
    );
  }

  @Get("jury/battles/:battleId")
  @ApiOkResponse({ description: "Candidats du duel et, après le verdict, choix du Jury et preuve du tirage." })
  peopleJury(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Param("battleId") battleId: string,
  ) {
    return this.glory.peopleJuryPanel(battleId, identity.userId);
  }
}

@Controller("regie/glory")
@ApiTags("Régie de la gloire")
@RegieAccess()
export class GloryRegieController {
  private readonly glory: GloryService;

  constructor(glory: GloryService) {
    this.glory = glory;
  }

  @Post("jury/battles/:battleId/draw")
  @ApiBearerAuth()
  @ApiOkResponse({ description: "Tirage scellé du Jury du Peuple." })
  drawPeopleJury(@Param("battleId") battleId: string) {
    return this.glory.drawPeopleJury(battleId);
  }
}
