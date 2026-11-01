import { Module } from "@nestjs/common";
import { AuthModule } from "../auth/auth.module.ts";
import { AuthGuard } from "../auth/auth.guards.ts";
import { BlocksModule } from "../moderation/blocks.module.ts";
import { NotificationsModule } from "../notifications/notifications.module.ts";
import { ProfilesController } from "./profiles.controller.ts";
import { ProfileRateLimitGuard } from "./profile-rate-limit.guard.ts";
import { ProfilesRepository } from "./profiles.repository.ts";
import { ProfilesService } from "./profiles.service.ts";

@Module({
  imports: [AuthModule, BlocksModule, NotificationsModule],
  controllers: [ProfilesController],
  providers: [AuthGuard, ProfileRateLimitGuard, ProfilesRepository, ProfilesService],
  exports: [ProfilesService],
})
export class ProfilesModule {}
