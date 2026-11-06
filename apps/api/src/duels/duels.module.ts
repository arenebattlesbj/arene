import { Module } from "@nestjs/common";
import { AuthModule } from "../auth/auth.module.ts";
import { ChallengesModule } from "../challenges/challenges.module.ts";
import { MediaModule } from "../media/media.module.ts";
import { ProfilesModule } from "../profiles/profiles.module.ts";
import { BlocksModule } from "../moderation/blocks.module.ts";
import { NotificationsModule } from "../notifications/notifications.module.ts";
import {
  DuelsController,
  DuelsRegieController,
  DuelsRegieListController,
  SponsorCampaignsRegieController,
} from "./duels.controller.ts";
import {
  CreatorChallengesController,
  RegieCreatorChallengesController,
} from "./creator-challenges.controller.ts";
import { CreatorChallengesRepository } from "./creator-challenges.repository.ts";
import { CreatorChallengesService } from "./creator-challenges.service.ts";
import { DuelsRepository } from "./duels.repository.ts";
import { DuelsService } from "./duels.service.ts";

@Module({
  imports: [AuthModule, MediaModule, ProfilesModule, ChallengesModule, BlocksModule, NotificationsModule],
  controllers: [
    DuelsController,
    DuelsRegieController,
    DuelsRegieListController,
    SponsorCampaignsRegieController,
    CreatorChallengesController,
    RegieCreatorChallengesController,
  ],
  providers: [DuelsRepository, DuelsService, CreatorChallengesRepository, CreatorChallengesService],
  exports: [DuelsService],
})
export class DuelsModule {}
