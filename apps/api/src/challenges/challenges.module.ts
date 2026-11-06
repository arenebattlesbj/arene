import { Module } from "@nestjs/common";
import { AuthModule } from "../auth/auth.module.ts";
import { GloryModule } from "../glory/glory.module.ts";
import { MediaModule } from "../media/media.module.ts";
import { NotificationsModule } from "../notifications/notifications.module.ts";
import { PostsModule } from "../posts/posts.module.ts";
import { ChallengesController, ChallengesRegieController } from "./challenges.controller.ts";
import { ChallengesRepository } from "./challenges.repository.ts";
import { ChallengesService } from "./challenges.service.ts";

@Module({
  imports: [AuthModule, GloryModule, MediaModule, NotificationsModule, PostsModule],
  controllers: [ChallengesController, ChallengesRegieController],
  providers: [ChallengesRepository, ChallengesService],
  exports: [ChallengesService],
})
export class ChallengesModule {}
