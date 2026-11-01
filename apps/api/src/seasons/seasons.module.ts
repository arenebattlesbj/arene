import { Module } from "@nestjs/common";
import { AuthModule } from "../auth/auth.module.ts";
import { BattleModule } from "../battle/battle.module.ts";
import { DuelsModule } from "../duels/duels.module.ts";
import { ProfilesModule } from "../profiles/profiles.module.ts";
import { SeasonsController, SeasonsRegieController } from "./seasons.controller.ts";
import { SeasonsRepository } from "./seasons.repository.ts";
import { SeasonsService } from "./seasons.service.ts";

@Module({
  imports: [AuthModule, BattleModule, DuelsModule, ProfilesModule],
  controllers: [SeasonsController, SeasonsRegieController],
  providers: [SeasonsRepository, SeasonsService],
  exports: [SeasonsService],
})
export class SeasonsModule {}
