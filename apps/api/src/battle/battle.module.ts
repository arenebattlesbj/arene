import { Module } from "@nestjs/common";
import { AuthModule } from "../auth/auth.module.ts";
import { RolesGuard } from "../auth/auth.guards.ts";
import { WalletModule } from "../wallet/wallet.module.ts";
import { BlocksModule } from "../moderation/blocks.module.ts";
import { ProfilesModule } from "../profiles/profiles.module.ts";
import { NotificationsModule } from "../notifications/notifications.module.ts";
import { BattlesController } from "./battles.controller.ts";
import { BattlesGateway } from "./battles.gateway.ts";
import { AgoraVideoProvider } from "./agora-video-provider.ts";
import { BattleVideoService } from "./battle-video.service.ts";
import { BattleRepository } from "./battle.repository.ts";
import { BattlesService } from "./battles.service.ts";

@Module({
  imports: [AuthModule, WalletModule, BlocksModule, ProfilesModule, NotificationsModule],
  controllers: [BattlesController],
  providers: [BattleRepository, BattlesService, BattlesGateway, BattleVideoService, AgoraVideoProvider, RolesGuard],
  exports: [BattlesService],
})
export class BattleModule {}
