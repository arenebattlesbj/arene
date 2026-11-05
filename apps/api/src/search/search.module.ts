import { Module } from "@nestjs/common";
import { AuthModule } from "../auth/auth.module.ts";
import { BlocksModule } from "../moderation/blocks.module.ts";
import { MediaModule } from "../media/media.module.ts";
import { ProfilesModule } from "../profiles/profiles.module.ts";
import { SearchController } from "./search.controller.ts";
import { SearchRepository } from "./search.repository.ts";
import { SearchService } from "./search.service.ts";

@Module({
  imports: [AuthModule, BlocksModule, MediaModule, ProfilesModule],
  controllers: [SearchController],
  providers: [SearchRepository, SearchService],
})
export class SearchModule {}
