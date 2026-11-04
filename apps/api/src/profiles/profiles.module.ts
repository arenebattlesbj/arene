import { Module } from "@nestjs/common";
import { AuthModule } from "../auth/auth.module.ts";
import { AuthGuard } from "../auth/auth.guards.ts";
import { BlocksModule } from "../moderation/blocks.module.ts";
import { NotificationsModule } from "../notifications/notifications.module.ts";
import { MediaModule } from "../media/media.module.ts";
import { ProfilesController, RegieCreatorsController } from "./profiles.controller.ts";
import { ProfileRateLimitGuard } from "./profile-rate-limit.guard.ts";
import { ProfilesRepository } from "./profiles.repository.ts";
import { ProfilesService } from "./profiles.service.ts";

@Module({
  imports: [AuthModule, BlocksModule, NotificationsModule, MediaModule],
  controllers: [ProfilesController, RegieCreatorsController],
  providers: [AuthGuard, ProfileRateLimitGuard, ProfilesRepository, ProfilesService],
  exports: [ProfilesService],
})
export class ProfilesModule {}
