import { Module } from "@nestjs/common";
import { AuthModule } from "../auth/auth.module.ts";
import { MediaModule } from "../media/media.module.ts";
import { ProfilesModule } from "../profiles/profiles.module.ts";
import { BlocksModule } from "../moderation/blocks.module.ts";
import { NotificationsModule } from "../notifications/notifications.module.ts";
import { PostsController, PostsModerationController, StoriesController } from "./posts.controller.ts";
import { PostsRepository } from "./posts.repository.ts";
import { PostsService } from "./posts.service.ts";

@Module({
  imports: [AuthModule, MediaModule, ProfilesModule, BlocksModule, NotificationsModule],
  controllers: [PostsController, StoriesController, PostsModerationController],
  providers: [PostsRepository, PostsService],
  exports: [PostsService],
})
export class PostsModule {}
