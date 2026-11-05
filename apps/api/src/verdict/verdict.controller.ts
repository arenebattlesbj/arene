import {
  Controller,
  DefaultValuePipe,
  Get,
  HttpCode,
  Param,
  ParseEnumPipe,
  ParseIntPipe,
  ParseUUIDPipe,
  Post,
  Query,
  UseGuards,
} from "@nestjs/common";
import {
  ApiBadRequestResponse,
  ApiBearerAuth,
  ApiConflictResponse,
  ApiExtraModels,
  ApiNotFoundResponse,
  ApiOkResponse,
  ApiParam,
  ApiProperty,
  ApiPropertyOptional,
  ApiQuery,
  ApiTags,
  ApiUnauthorizedResponse,
  getSchemaPath,
} from "@nestjs/swagger";
import { AuthGuard, CurrentIdentity, RegieAccess } from "../auth/auth.guards.ts";
import type { AuthenticatedIdentity } from "../auth/auth.service.ts";
import { VerdictService } from "./verdict.service.ts";

const VERDICT_SOURCE_TYPES = { duel: "duel", battle: "battle" } as const;
type VerdictSourceType = (typeof VERDICT_SOURCE_TYPES)[keyof typeof VERDICT_SOURCE_TYPES];

class SealedPayloadResponse {
  @ApiProperty() nonce!: string;
  @ApiProperty() ciphertext!: string;
  @ApiProperty() authTag!: string;
}

class DuelCandidateResponse {
  @ApiProperty() id!: string;
  @ApiProperty() name!: string;
  @ApiProperty({ enum: ["A", "B"] }) camp!: "A" | "B";
  @ApiProperty() campName!: string;
  @ApiProperty() campColorId!: string;
  @ApiProperty({ type: String, nullable: true }) profilePictureUrl!: string | null;
  @ApiProperty({ type: "object", nullable: true, additionalProperties: true }) media!: Record<string, unknown> | null;
}

class DuelVerdictDetailsResponse {
  @ApiProperty() id!: string;
  @ApiProperty() question!: string;
  @ApiProperty() category!: string;
  @ApiProperty() votingClosesAt!: string;
  @ApiProperty() verdictAt!: string;
  @ApiProperty({ type: DuelCandidateResponse, isArray: true }) candidates!: DuelCandidateResponse[];
}

class DuelResultResponse {
  @ApiProperty({ enum: ["duel"] }) sourceType!: "duel";
  @ApiProperty() sourceId!: string;
  @ApiProperty() decidedAt!: string;
  @ApiProperty() candidateAId!: string;
  @ApiProperty() candidateBId!: string;
  @ApiProperty({ type: String, nullable: true }) winnerId!: string | null;
  @ApiProperty() votesA!: number;
  @ApiProperty() votesB!: number;
  @ApiProperty() voteMargin!: number;
}

class EarnedVerdictBadgeResponse {
  @ApiProperty() code!: string;
  @ApiProperty() family!: string;
  @ApiProperty() name!: string;
}

class BattleResultResponse {
  @ApiProperty({ enum: ["battle"] }) sourceType!: "battle";
  @ApiProperty() sourceId!: string;
  @ApiProperty() decidedAt!: string;
  @ApiProperty() winnerId!: string;
  @ApiProperty({ enum: ["A", "B"] }) winnerSide!: "A" | "B";
  @ApiProperty() pointsA!: number;
  @ApiProperty() pointsB!: number;
  @ApiProperty() votesA!: number;
  @ApiProperty() votesB!: number;
  @ApiProperty() specialEvent!: boolean;
}

class SealedVerdictResponse {
  @ApiProperty() id!: string;
  @ApiProperty({ enum: Object.values(VERDICT_SOURCE_TYPES) }) sourceType!: VerdictSourceType;
  @ApiProperty() sourceId!: string;
  @ApiProperty({ enum: ["sealed"] }) status!: "sealed";
  @ApiProperty() revealAt!: string;
  @ApiProperty({ type: SealedPayloadResponse }) sealed!: SealedPayloadResponse;
  @ApiPropertyOptional({ type: DuelVerdictDetailsResponse }) duel?: DuelVerdictDetailsResponse;
  @ApiPropertyOptional({ type: String, nullable: true }) myVoteCandidateId?: string | null;
  @ApiPropertyOptional() isDecisiveVoter?: boolean;
}

class RevealedVerdictResponse {
  @ApiProperty() id!: string;
  @ApiProperty({ enum: Object.values(VERDICT_SOURCE_TYPES) }) sourceType!: VerdictSourceType;
  @ApiProperty() sourceId!: string;
  @ApiProperty({ enum: ["revealed"] }) status!: "revealed";
  @ApiProperty() revealAt!: string;
  @ApiProperty() revealedAt!: string;
  @ApiProperty() key!: string;
  @ApiProperty({
    oneOf: [
      { $ref: getSchemaPath(DuelResultResponse) },
      { $ref: getSchemaPath(BattleResultResponse) },
    ],
  })
  result!: DuelResultResponse | BattleResultResponse;
  @ApiPropertyOptional({ type: DuelVerdictDetailsResponse }) duel?: DuelVerdictDetailsResponse;
  @ApiPropertyOptional({ type: String, nullable: true }) myVoteCandidateId?: string | null;
  @ApiPropertyOptional() isDecisiveVoter?: boolean;
  @ApiPropertyOptional({ type: Boolean, nullable: true }) predictionCorrect?: boolean | null;
  @ApiPropertyOptional() flairEarned?: number;
  @ApiPropertyOptional({ type: EarnedVerdictBadgeResponse, isArray: true }) badgesEarned?: EarnedVerdictBadgeResponse[];
}

class TodayVerdictItemResponse {
  @ApiProperty({ type: String, nullable: true }) id!: string | null;
  @ApiProperty({ enum: ["duel"] }) sourceType!: "duel";
  @ApiProperty() sourceId!: string;
  @ApiProperty({ enum: ["pending", "sealed", "revealed"] }) status!: "pending" | "sealed" | "revealed";
  @ApiProperty() revealAt!: string;
  @ApiProperty({ type: DuelVerdictDetailsResponse }) duel!: DuelVerdictDetailsResponse;
  @ApiPropertyOptional({ type: SealedPayloadResponse }) sealed?: SealedPayloadResponse;
  @ApiPropertyOptional() revealedAt?: string;
  @ApiPropertyOptional() key?: string;
  @ApiPropertyOptional({
    oneOf: [
      { $ref: getSchemaPath(DuelResultResponse) },
      { $ref: getSchemaPath(BattleResultResponse) },
    ],
  })
  result?: DuelResultResponse | BattleResultResponse;
  @ApiProperty({ type: String, nullable: true }) myVoteCandidateId!: string | null;
  @ApiProperty() isDecisiveVoter!: boolean;
  @ApiPropertyOptional({ type: Boolean, nullable: true }) predictionCorrect?: boolean | null;
  @ApiPropertyOptional() flairEarned?: number;
  @ApiPropertyOptional({ type: EarnedVerdictBadgeResponse, isArray: true }) badgesEarned?: EarnedVerdictBadgeResponse[];
}

class TodayVerdictSummaryResponse {
  @ApiProperty() correctPredictions!: number;
  @ApiProperty() totalPredictions!: number;
  @ApiProperty() flairEarned!: number;
  @ApiProperty() text!: string;
}

class TodayVerdictsResponse {
  @ApiProperty({ type: TodayVerdictItemResponse, isArray: true }) items!: TodayVerdictItemResponse[];
  @ApiProperty({ type: String, nullable: true }) nextCursor!: string | null;
  @ApiProperty({ type: TodayVerdictSummaryResponse }) summary!: TodayVerdictSummaryResponse;
}

class BattleTruthResponse {
  @ApiProperty() verdictId!: string;
}

@ApiTags("Verdicts")
@ApiBearerAuth()
@UseGuards(AuthGuard)
@ApiExtraModels(
  SealedPayloadResponse,
  DuelCandidateResponse,
  DuelVerdictDetailsResponse,
  DuelResultResponse,
  EarnedVerdictBadgeResponse,
  BattleResultResponse,
  SealedVerdictResponse,
  RevealedVerdictResponse,
  TodayVerdictItemResponse,
  TodayVerdictSummaryResponse,
  TodayVerdictsResponse,
  BattleTruthResponse,
)
@Controller("verdicts")
export class VerdictController {
  private readonly verdicts: VerdictService;

  constructor(verdicts: VerdictService) {
    this.verdicts = verdicts;
  }

  @Get("source/:sourceType/:sourceId")
  @ApiParam({ name: "sourceType", enum: Object.values(VERDICT_SOURCE_TYPES) })
  @ApiParam({ name: "sourceId", description: "Identifiant UUID du duel ou du Grand direct." })
  @ApiOkResponse({
    schema: {
      oneOf: [
        { $ref: getSchemaPath(SealedVerdictResponse) },
        { $ref: getSchemaPath(RevealedVerdictResponse) },
      ],
    },
  })
  @ApiBadRequestResponse({ description: "Type de source ou identifiant invalide." })
  @ApiUnauthorizedResponse({ description: "Authentification requise." })
  @ApiNotFoundResponse({ description: "Aucun verdict n’est encore disponible pour cette source." })
  getBySource(
    @Param("sourceType", new ParseEnumPipe(VERDICT_SOURCE_TYPES)) sourceType: VerdictSourceType,
    @Param("sourceId", ParseUUIDPipe) sourceId: string,
    @CurrentIdentity() identity: AuthenticatedIdentity,
  ) {
    return this.verdicts.getVerdictBySource(sourceType, sourceId, identity.userId);
  }

  @Get("today")
  @ApiQuery({ name: "cursor", required: false, description: "Curseur opaque de la page précédente." })
  @ApiQuery({ name: "limit", required: false, type: Number, description: "Taille de page (1 à 50)." })
  @ApiOkResponse({ type: TodayVerdictsResponse, description: "Verdicts des duels du jour béninois, y compris ceux en attente." })
  @ApiBadRequestResponse({ description: "Curseur ou taille de page invalide." })
  @ApiUnauthorizedResponse({ description: "Authentification requise." })
  getToday(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Query("cursor") cursor?: string,
    @Query("limit", new DefaultValuePipe(20), ParseIntPipe) limit = 20,
  ) {
    return this.verdicts.getToday(identity.userId, cursor, limit);
  }

  @Post("battles/:battleId/truth")
  @HttpCode(200)
  @RegieAccess()
  @ApiOkResponse({ type: BattleTruthResponse, description: "Déclenche le moment officiel seulement si le dernier vote clos décide la bataille." })
  @ApiBadRequestResponse({ description: "Identifiant de bataille invalide." })
  @ApiUnauthorizedResponse({ description: "Authentification requise." })
  @ApiConflictResponse({ description: "La bataille n’est pas encore décidée ou le verdict ne peut pas être traité." })
  triggerBattleTruth(@Param("battleId", ParseUUIDPipe) battleId: string) {
    return this.verdicts.triggerBattleTruth(battleId);
  }

  @Get(":id")
  @ApiOkResponse({
    schema: {
      oneOf: [
        { $ref: getSchemaPath(SealedVerdictResponse) },
        { $ref: getSchemaPath(RevealedVerdictResponse) },
      ],
    },
    description: "Paquet chiffré avant l’Heure du Verdict ; résultat et clé seulement après.",
  })
  @ApiBadRequestResponse({ description: "Identifiant de verdict invalide." })
  @ApiUnauthorizedResponse({ description: "Authentification requise." })
  @ApiNotFoundResponse({ description: "Verdict introuvable." })
  get(@Param("id", ParseUUIDPipe) id: string, @CurrentIdentity() identity: AuthenticatedIdentity) {
    return this.verdicts.getVerdict(id, identity.userId);
  }
}
