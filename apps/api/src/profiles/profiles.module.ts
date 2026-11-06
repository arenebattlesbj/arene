import { Module } from "@nestjs/common";
import { AuthModule } from "../auth/auth.module.ts";
import { AuthGuard } from "../auth/auth.guards.ts";
import { BlocksModule } from "../moderation/blocks.module.ts";
import { NotificationsModule } from "../notifications/notifications.module.ts";
import { MediaModule } from "../media/media.module.ts";
import { ProfilesController, RegieCreatorsController } from "./profiles.controller.ts";
import {
  CreatorApplicationController,
  RegieCreatorApplicationsController,
} from "./creator-applications.controller.ts";
import { CreatorApplicationsRepository } from "./creator-applications.repository.ts";
import { CreatorApplicationsService } from "./creator-applications.service.ts";
import { ProfileRateLimitGuard } from "./profile-rate-limit.guard.ts";
import { ProfilesRepository } from "./profiles.repository.ts";
import { ProfilesService } from "./profiles.service.ts";
import { SupportModule } from "../support/support.module.ts";

@Module({
  imports: [AuthModule, BlocksModule, NotificationsModule, MediaModule, SupportModule],
  controllers: [
    ProfilesController,
    RegieCreatorsController,
    CreatorApplicationController,
    RegieCreatorApplicationsController,
  ],
  providers: [
    AuthGuard,
    ProfileRateLimitGuard,
    ProfilesRepository,
    ProfilesService,
    CreatorApplicationsRepository,
    CreatorApplicationsService,
  ],
  exports: [ProfilesService],
})
export class ProfilesModule {}
