import { Controller, Get, HttpCode, Param, ParseEnumPipe, ParseUUIDPipe, Post, UseGuards } from "@nestjs/common";
import {
  ApiBadRequestResponse,
  ApiBearerAuth,
  ApiConflictResponse,
  ApiExtraModels,
  ApiNotFoundResponse,
  ApiOkResponse,
  ApiParam,
  ApiTags,
  ApiUnauthorizedResponse,
  ApiProperty,
  getSchemaPath,
} from "@nestjs/swagger";
import { AuthGuard, RegieAccess } from "../auth/auth.guards.ts";
import { VerdictService } from "./verdict.service.ts";

const VERDICT_SOURCE_TYPES = { duel: "duel", battle: "battle" } as const;
type VerdictSourceType = (typeof VERDICT_SOURCE_TYPES)[keyof typeof VERDICT_SOURCE_TYPES];

class SealedPayloadResponse {
  @ApiProperty() nonce!: string;
  @ApiProperty() ciphertext!: string;
  @ApiProperty() authTag!: string;
}

class SealedVerdictResponse {
  @ApiProperty() id!: string;
  @ApiProperty({ enum: Object.values(VERDICT_SOURCE_TYPES) }) sourceType!: VerdictSourceType;
  @ApiProperty() sourceId!: string;
  @ApiProperty({ enum: ["sealed"] }) status!: "sealed";
  @ApiProperty() revealAt!: string;
  @ApiProperty({ type: SealedPayloadResponse }) sealed!: SealedPayloadResponse;
}

class RevealedVerdictResponse {
  @ApiProperty() id!: string;
  @ApiProperty({ enum: Object.values(VERDICT_SOURCE_TYPES) }) sourceType!: VerdictSourceType;
  @ApiProperty() sourceId!: string;
  @ApiProperty({ enum: ["revealed"] }) status!: "revealed";
  @ApiProperty() revealAt!: string;
  @ApiProperty() revealedAt!: string;
  @ApiProperty() key!: string;
  @ApiProperty({ type: "object", additionalProperties: true }) result!: Record<string, unknown>;
}

class BattleTruthResponse {
  @ApiProperty() verdictId!: string;
}

@ApiTags("Verdicts")
@ApiBearerAuth()
@UseGuards(AuthGuard)
@ApiExtraModels(SealedPayloadResponse, SealedVerdictResponse, RevealedVerdictResponse, BattleTruthResponse)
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
  ) {
    return this.verdicts.getVerdictBySource(sourceType, sourceId);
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
  get(@Param("id", ParseUUIDPipe) id: string) {
    return this.verdicts.getVerdict(id);
  }
}
