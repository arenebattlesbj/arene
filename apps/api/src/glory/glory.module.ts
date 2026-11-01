import { Module } from "@nestjs/common";
import { AuthModule } from "../auth/auth.module.ts";
import { BattleModule } from "../battle/battle.module.ts";
import { NotificationsModule } from "../notifications/notifications.module.ts";
import { GloryController } from "./glory.controller.ts";
import { GloryRepository } from "./glory.repository.ts";
import { GloryService } from "./glory.service.ts";

@Module({
  imports: [AuthModule, BattleModule, NotificationsModule],
  controllers: [GloryController],
  providers: [GloryRepository, GloryService],
  exports: [GloryService],
})
export class GloryModule {}
