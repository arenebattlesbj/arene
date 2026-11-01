import { Module } from "@nestjs/common";
import { AuthModule } from "../auth/auth.module.ts";
import { BattleModule } from "../battle/battle.module.ts";
import { DuelsModule } from "../duels/duels.module.ts";
import { GloryModule } from "../glory/glory.module.ts";
import { SeasonsModule } from "../seasons/seasons.module.ts";
import { NotificationsModule } from "../notifications/notifications.module.ts";
import { VerdictController } from "./verdict.controller.ts";
import { VerdictGateway } from "./verdict.gateway.ts";
import { VerdictRepository } from "./verdict.repository.ts";
import { VerdictService } from "./verdict.service.ts";

@Module({
  imports: [AuthModule, BattleModule, DuelsModule, GloryModule, SeasonsModule, NotificationsModule],
  controllers: [VerdictController],
  providers: [VerdictRepository, VerdictService, VerdictGateway],
})
export class VerdictModule {}
