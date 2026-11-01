import { Module } from "@nestjs/common";
import { AuthModule } from "../auth/auth.module.ts";
import { DuelsModule } from "../duels/duels.module.ts";
import { PostsModule } from "../posts/posts.module.ts";
import { FeedController } from "./feed.controller.ts";
import { FeedService } from "./feed.service.ts";

@Module({
  imports: [AuthModule, DuelsModule, PostsModule],
  controllers: [FeedController],
  providers: [FeedService],
  exports: [FeedService],
})
export class FeedModule {}
