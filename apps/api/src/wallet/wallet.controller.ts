import {
  Body,
  Controller,
  DefaultValuePipe,
  Get,
  Headers,
  Param,
  Patch,
  ParseIntPipe,
  ParseUUIDPipe,
  Post,
  Query,
  Req,
  UseGuards,
} from "@nestjs/common";
import {
  ApiBearerAuth,
  ApiOkResponse,
  ApiProperty,
  ApiResponse,
  ApiTags,
} from "@nestjs/swagger";
import { IsIn, IsInt, IsString, IsUUID, Length, Max, MaxLength, Min } from "class-validator";
import { AuthGuard, CurrentIdentity, RegieAccess, Roles, RolesGuard } from "../auth/auth.guards.ts";
import type { AuthenticatedIdentity } from "../auth/auth.service.ts";
import { WalletService } from "./wallet.service.ts";
import { WalletFinanceService } from "./wallet-finance.service.ts";
import { FedapayRateLimitGuard } from "./fedapay-rate-limit.guard.ts";
import type { CreatorIncomeOperation } from "./wallet-finance.repository.ts";

class GiftPurchaseDto {
  @ApiProperty({ minLength: 1, maxLength: 64 }) @IsString() @Length(1, 64) giftId!: string;
  @ApiProperty({ minLength: 8, maxLength: 128 }) @IsString() @Length(8, 128) idempotencyKey!: string;
}

class GooglePlayRechargeDto {
  @ApiProperty({ minLength: 1, maxLength: 64 }) @IsString() @Length(1, 64) packId!: string;
  @ApiProperty({ minLength: 8, maxLength: 128 }) @IsString() @Length(8, 128) idempotencyKey!: string;
  @ApiProperty({ minLength: 1, maxLength: 4096, writeOnly: true }) @IsString() @MaxLength(4096) purchaseToken!: string;
}

class DailyRechargeLimitDto {
  @ApiProperty({ type: "integer", minimum: 0, maximum: 5000 }) @IsInt() @Min(0) @Max(5000) limitFcfa!: number;
}

class FedapayRechargeDto {
  @ApiProperty({ minLength: 3, maxLength: 128 }) @IsString() @Length(3, 128) target!: string;
  @ApiProperty({ enum: ["credits-500", "credits-1000", "credits-2000", "credits-5000"] })
  @IsString()
  @IsIn(["credits-500", "credits-1000", "credits-2000", "credits-5000"])
  packId!: string;
  @ApiProperty({ minLength: 8, maxLength: 128 }) @IsString() @Length(8, 128) idempotencyKey!: string;
}

class CreatorWithdrawalDto {
  @ApiProperty({ type: "integer", minimum: 1000 }) @IsInt() @Min(1000) amountFcfa!: number;
  @ApiProperty({ minLength: 8, maxLength: 20 }) @IsString() @Length(8, 20) mobileNumber!: string;
  @ApiProperty({ minLength: 8, maxLength: 128 }) @IsString() @Length(8, 128) idempotencyKey!: string;
}

class CreatorIncomeDto {
  @ApiProperty({ format: "uuid" }) @IsUUID() creatorId!: string;
  @ApiProperty({ enum: ["battle_cachet", "season_prize"] })
  @IsString()
  @IsIn(["battle_cachet", "season_prize"])
  operation!: CreatorIncomeOperation;
  @ApiProperty({ type: "integer", minimum: 1 }) @IsInt() @Min(1) amountFcfa!: number;
  @ApiProperty({ format: "uuid" }) @IsUUID() referenceId!: string;
}

class WalletInventoryItemResponse {
  @ApiProperty() giftId!: string;
  @ApiProperty({ type: "integer", minimum: 1 }) quantity!: number;
}

class WalletReceivedGiftResponse {
  @ApiProperty() receiptNumber!: string;
  @ApiProperty() giftId!: string;
  @ApiProperty() description!: string;
  @ApiProperty({ type: "integer", minimum: 0 }) amountFcfa!: number;
  @ApiProperty({ type: "integer", minimum: 1 }) energyGain!: number;
  @ApiProperty({ type: "string", format: "date-time" }) createdAt!: string;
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
  @ApiProperty({ type: "string", nullable: true }) paymentMethod!: string | null;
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
  @ApiProperty({ type: [WalletReceivedGiftResponse] }) receivedGifts!: WalletReceivedGiftResponse[];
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

class DailyRechargeLimitResponse {
  @ApiProperty({ type: "integer", minimum: 0, maximum: 5000 }) dailyRechargeLimitFcfa!: number;
}

class FedapayRechargeResponse {
  @ApiProperty() transactionId!: string;
  @ApiProperty({ format: "uri" }) paymentUrl!: string;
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
  private readonly finance: WalletFinanceService;

  constructor(wallet: WalletService, finance: WalletFinanceService) {
    this.wallet = wallet;
    this.finance = finance;
  }

  @Get()
  @ApiOkResponse({ type: WalletControllerResponse })
  snapshot(@CurrentIdentity() identity: AuthenticatedIdentity) {
    return this.wallet.snapshot(identity.userId);
  }

  @Patch("daily-limit")
  @ApiOkResponse({ type: DailyRechargeLimitResponse })
  @httpErrorResponse(400, "Limite invalide.")
  @httpErrorResponse(409, "La limite ne peut qu’être abaissée.")
  setDailyRechargeLimit(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Body() body: DailyRechargeLimitDto,
  ) {
    return this.wallet.setDailyRechargeLimit(identity.userId, body.limitFcfa);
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

  @Get("creator-earnings")
  @UseGuards(RolesGuard)
  @Roles("createur_verifie")
  @ApiOkResponse({ description: "Revenus de bataille/saison et retraits du créateur vérifié." })
  creatorEarnings(@CurrentIdentity() identity: AuthenticatedIdentity) {
    return this.finance.creatorEarnings(identity.userId);
  }

  @Post("withdrawals")
  @UseGuards(RolesGuard)
  @Roles("createur_verifie")
  @ApiOkResponse({ description: "Demande de retrait Mobile Money, enregistrée une seule fois." })
  @httpErrorResponse(400, "Montant, numéro ou clé d’idempotence invalide.")
  @httpErrorResponse(409, "Solde insuffisant ou retrait déjà en cours.")
  requestWithdrawal(
    @CurrentIdentity() identity: AuthenticatedIdentity,
    @Body() body: CreatorWithdrawalDto,
  ) {
    return this.finance.requestWithdrawal({ creatorId: identity.userId, ...body });
  }
}

@Controller("wallet")
@ApiTags("Portefeuille")
export class FedapayController {
  private readonly finance: WalletFinanceService;

  constructor(finance: WalletFinanceService) {
    this.finance = finance;
  }

  @Post("recharges/fedapay")
  @UseGuards(FedapayRateLimitGuard)
  @ApiOkResponse({ type: FedapayRechargeResponse })
  @httpErrorResponse(400, "Compte Arène ou pack invalide.")
  @httpErrorResponse(409, "Limite de recharge atteinte.")
  @httpErrorResponse(503, "FedaPay n’est pas configuré ou indisponible.")
  createFedapayRecharge(@Body() body: FedapayRechargeDto) {
    return this.finance.createFedapayRecharge(body);
  }

  @Post("recharges/fedapay/webhook")
  @ApiOkResponse({ description: "Notification FedaPay vérifiée et traitée." })
  @httpErrorResponse(401, "Signature FedaPay invalide.")
  async fedapayWebhook(
    @Headers("x-fedapay-signature") signature: string | undefined,
    @Req() request: { rawBody?: Buffer },
  ) {
    try {
      return await this.finance.handleFedapayWebhook({ signature, rawBody: request.rawBody });
    } catch (error) {
      // Never log the secret or the full signature: only why the notification was refused.
      console.warn(
        `Notification FedaPay refusée : ${error instanceof Error ? error.message : String(error)}` +
          ` (signature ${signature ? "présente" : "absente"}, corps ${request.rawBody ? `${request.rawBody.length} octets` : "absent"})`,
      );
      throw error;
    }
  }
}

@Controller("regie/wallet")
@ApiTags("Régie — revenus créateurs")
@RegieAccess()
export class WalletRegieController {
  private readonly finance: WalletFinanceService;

  constructor(finance: WalletFinanceService) {
    this.finance = finance;
  }

  @Get("withdrawals")
  @ApiOkResponse({ description: "Retraits en attente de validation ou de paiement." })
  withdrawalQueue() {
    return this.finance.withdrawalQueue();
  }

  @Post("incomes")
  @ApiOkResponse({ description: "Enregistre un cachet de bataille ou un prix de saison." })
  recordIncome(@Body() body: CreatorIncomeDto) {
    return this.finance.recordCreatorIncome(body);
  }

  @Post("withdrawals/:id/valider")
  @ApiOkResponse()
  validateWithdrawal(@Param("id", ParseUUIDPipe) id: string) {
    return this.finance.transitionWithdrawal(id, "validated");
  }

  @Post("withdrawals/:id/payer")
  @ApiOkResponse()
  payWithdrawal(@Param("id", ParseUUIDPipe) id: string) {
    return this.finance.transitionWithdrawal(id, "paid");
  }

  @Post("withdrawals/:id/refuser")
  @ApiOkResponse()
  rejectWithdrawal(@Param("id", ParseUUIDPipe) id: string) {
    return this.finance.transitionWithdrawal(id, "rejected");
  }
}
