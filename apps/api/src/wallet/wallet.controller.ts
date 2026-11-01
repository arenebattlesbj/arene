import {
  Body,
  Controller,
  DefaultValuePipe,
  Get,
  ParseIntPipe,
  Post,
  Query,
  UseGuards,
} from "@nestjs/common";
import {
  ApiBearerAuth,
  ApiOkResponse,
  ApiProperty,
  ApiResponse,
  ApiTags,
} from "@nestjs/swagger";
import { IsString, Length, MaxLength } from "class-validator";
import { AuthGuard, CurrentIdentity } from "../auth/auth.guards.ts";
import type { AuthenticatedIdentity } from "../auth/auth.service.ts";
import { WalletService } from "./wallet.service.ts";

class GiftPurchaseDto {
  @ApiProperty({ minLength: 1, maxLength: 64 }) @IsString() @Length(1, 64) giftId!: string;
  @ApiProperty({ minLength: 8, maxLength: 128 }) @IsString() @Length(8, 128) idempotencyKey!: string;
}

class GooglePlayRechargeDto {
  @ApiProperty({ minLength: 1, maxLength: 64 }) @IsString() @Length(1, 64) packId!: string;
  @ApiProperty({ minLength: 8, maxLength: 128 }) @IsString() @Length(8, 128) idempotencyKey!: string;
  @ApiProperty({ minLength: 1, maxLength: 4096, writeOnly: true }) @IsString() @MaxLength(4096) purchaseToken!: string;
}

class WalletInventoryItemResponse {
  @ApiProperty() giftId!: string;
  @ApiProperty({ type: "integer", minimum: 1 }) quantity!: number;
}

class WalletLedgerEntryResponse {
  @ApiProperty({ format: "uuid" }) id!: string;
  @ApiProperty() receiptNumber!: string;
  @ApiProperty({ enum: ["recharge", "gift_purchase", "gift_send", "refund"] })
  operation!: "recharge" | "gift_purchase" | "gift_send" | "refund";
  @ApiProperty({ type: "integer" }) creditDelta!: number;
  @ApiProperty({ type: "integer", minimum: 0 }) amountFcfa!: number;
  @ApiProperty() description!: string;
  @ApiProperty({ type: "string", nullable: true }) giftId!: string | null;
  @ApiProperty({ type: "string", format: "date-time" }) createdAt!: string;
}

class WalletHistoryResponse {
  @ApiProperty({ type: [WalletLedgerEntryResponse] }) items!: WalletLedgerEntryResponse[];
  @ApiProperty({ type: "string", nullable: true }) nextCursor!: string | null;
}

class WalletControllerResponse {
  @ApiProperty({ type: "integer", minimum: 0 }) credits!: number;
  @ApiProperty({ type: "integer", minimum: 0 }) dailyRechargedFcfa!: number;
  @ApiProperty({ type: "integer", minimum: 0 }) dailyRechargeLimitFcfa!: number;
  @ApiProperty({ type: [WalletInventoryItemResponse] }) inventory!: WalletInventoryItemResponse[];
  @ApiProperty({ type: [WalletLedgerEntryResponse] }) transactions!: WalletLedgerEntryResponse[];
  @ApiProperty({ type: "string", nullable: true }) nextCursor!: string | null;
}

class GiftPurchaseResponse {
  @ApiProperty({ type: WalletLedgerEntryResponse }) transaction!: WalletLedgerEntryResponse;
  @ApiProperty({ type: "integer", minimum: 0 }) credits!: number;
  @ApiProperty({ type: [WalletInventoryItemResponse] }) inventory!: WalletInventoryItemResponse[];
}

class GooglePlayRechargeResponse {
  @ApiProperty({ type: WalletLedgerEntryResponse }) transaction!: WalletLedgerEntryResponse;
  @ApiProperty() replay!: boolean;
}

function httpErrorResponse(status: number, description: string) {
  return ApiResponse({
    status,
    description,
    schema: { $ref: "#/components/schemas/HttpError" },
  });
}

@Controller("wallet")
@ApiTags("Portefeuille")
@ApiBearerAuth()
@httpErrorResponse(401, "Authentification requise.")
@UseGuards(AuthGuard)
export class WalletController {
  private readonly wallet: WalletService;

  constructor(wallet: WalletService) {
    this.wallet = wallet;
  }

  @Get()
  @ApiOkResponse({ type: WalletControllerResponse })
  snapshot(@CurrentIdentity() identity: AuthenticatedIdentity) {
    return this.wallet.snapshot(identity.userId);
  }

  @Get("transactions")
  @ApiOkResponse({
    type: WalletHistoryResponse,
    description: "Historique paginé du portefeuille, du plus récent au plus ancien.",
  })
  @httpErrorResponse(400, "Curseur ou taille de page invalide.")
  history(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Query("cursor") cursor: string | undefined,
    @Query("limit", new DefaultValuePipe(20), ParseIntPipe) limit: number,
  ) {
    return this.wallet.history(identity.userId, cursor, limit);
  }

  @Post("gifts")
  @ApiOkResponse({ type: GiftPurchaseResponse, description: "Cadeau acheté et ajouté à l’inventaire." })
  @httpErrorResponse(400, "Identifiant du cadeau ou clé d’idempotence invalide.")
  @httpErrorResponse(403, "Un compte vérifié est nécessaire.")
  @httpErrorResponse(409, "Solde insuffisant ou clé d’idempotence déjà utilisée.")
  purchaseGift(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Body() body: GiftPurchaseDto,
  ) {
    return this.wallet.purchaseGift({
      userId: identity.userId,
      accountVerified: identity.accountVerified,
      ...body,
    });
  }

  @Post("recharges/google-play")
  @ApiOkResponse({
    type: GooglePlayRechargeResponse,
    description: "Achat Google Play vérifié et crédité de façon idempotente.",
  })
  @httpErrorResponse(400, "Pack ou clé d’idempotence invalide.")
  @httpErrorResponse(403, "Un compte vérifié est nécessaire.")
  @httpErrorResponse(409, "Achat non confirmé, déjà utilisé ou plafond journalier atteint.")
  @httpErrorResponse(503, "La recharge Google Play n’est pas disponible.")
  rechargeWithGooglePlay(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Body() body: GooglePlayRechargeDto,
  ) {
    return this.wallet.rechargeWithGooglePlay({
      userId: identity.userId,
      accountVerified: identity.accountVerified,
      ...body,
    });
  }
}
