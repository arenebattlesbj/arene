import { Module } from "@nestjs/common";
import { AuthModule } from "../auth/auth.module.ts";
import { AuthGuard, RolesGuard } from "../auth/auth.guards.ts";
import { NotificationsModule } from "../notifications/notifications.module.ts";
import { PostsModule } from "../posts/posts.module.ts";
import { ProfilesModule } from "../profiles/profiles.module.ts";
import { BlocksModule } from "./blocks.module.ts";
import { ModerationController } from "./moderation.controller.ts";
import { ModerationRepository } from "./moderation.repository.ts";
import { ModerationService } from "./moderation.service.ts";

@Module({
  imports: [AuthModule, BlocksModule, NotificationsModule, PostsModule, ProfilesModule],
  controllers: [ModerationController],
  providers: [AuthGuard, RolesGuard, ModerationRepository, ModerationService],
  exports: [ModerationService],
})
export class ModerationModule {}
