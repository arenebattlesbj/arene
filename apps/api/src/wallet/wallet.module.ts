import { Module } from "@nestjs/common";
import { AuthModule } from "../auth/auth.module.ts";
import { RolesGuard } from "../auth/auth.guards.ts";
import { CONFIG, type AppConfig } from "../config.ts";
import { FedapayApi, FEDAPAY_PROVIDER } from "./fedapay-provider.ts";
import { FedapayRateLimitGuard } from "./fedapay-rate-limit.guard.ts";
import { FedapayController, WalletController, WalletRegieController } from "./wallet.controller.ts";
import { GOOGLE_PLAY_PUBLISHER, GooglePlayPublisherApi } from "./google-play-publisher.ts";
import { WalletFinanceRepository } from "./wallet-finance.repository.ts";
import { WalletFinanceService } from "./wallet-finance.service.ts";
import { WalletRepository } from "./wallet.repository.ts";
import { WalletService } from "./wallet.service.ts";

@Module({
  imports: [AuthModule],
  controllers: [WalletController, FedapayController, WalletRegieController],
  providers: [
    WalletRepository,
    WalletService,
    WalletFinanceRepository,
    WalletFinanceService,
    FedapayRateLimitGuard,
    RolesGuard,
    {
      provide: FEDAPAY_PROVIDER,
      useFactory: (config: AppConfig) => new FedapayApi(config),
      inject: [CONFIG],
    },
    {
      provide: GOOGLE_PLAY_PUBLISHER,
      useFactory: (config: AppConfig) => new GooglePlayPublisherApi(config),
      inject: [CONFIG],
    },
  ],
  exports: [WalletService],
})
export class WalletModule {}
