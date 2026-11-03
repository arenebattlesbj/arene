import { Module } from "@nestjs/common";
import { AuthModule } from "../auth/auth.module.ts";
import { ChallengesModule } from "../challenges/challenges.module.ts";
import { MediaModule } from "../media/media.module.ts";
import { ProfilesModule } from "../profiles/profiles.module.ts";
import { BlocksModule } from "../moderation/blocks.module.ts";
import {
  DuelsController,
  DuelsRegieController,
  DuelsRegieListController,
  SponsorCampaignsRegieController,
} from "./duels.controller.ts";
import { DuelsRepository } from "./duels.repository.ts";
import { DuelsService } from "./duels.service.ts";

@Module({
  imports: [AuthModule, MediaModule, ProfilesModule, ChallengesModule, BlocksModule],
  controllers: [DuelsController, DuelsRegieController, DuelsRegieListController, SponsorCampaignsRegieController],
  providers: [DuelsRepository, DuelsService],
  exports: [DuelsService],
})
export class DuelsModule {}
