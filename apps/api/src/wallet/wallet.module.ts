import { Module } from "@nestjs/common";
import { AuthModule } from "../auth/auth.module.ts";
import { CONFIG, type AppConfig } from "../config.ts";
import { WalletController } from "./wallet.controller.ts";
import { GOOGLE_PLAY_PUBLISHER, GooglePlayPublisherApi } from "./google-play-publisher.ts";
import { WalletRepository } from "./wallet.repository.ts";
import { WalletService } from "./wallet.service.ts";

@Module({
  imports: [AuthModule],
  controllers: [WalletController],
  providers: [
    WalletRepository,
    WalletService,
    {
      provide: GOOGLE_PLAY_PUBLISHER,
      useFactory: (config: AppConfig) => new GooglePlayPublisherApi(config),
      inject: [CONFIG],
    },
  ],
  exports: [WalletService],
})
export class WalletModule {}
