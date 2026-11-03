import { Module } from "@nestjs/common";
import { AuthModule } from "../auth/auth.module.ts";
import { CONFIG, type AppConfig } from "../config.ts";
import { MediaController, RegieCreatorMediaController } from "./media.controller.ts";
import { BullMediaQueue, InMemoryMediaQueue, MEDIA_QUEUE, MediaQueueShutdown } from "./media.queue.ts";
import { MediaRepository } from "./media.repository.ts";
import { MediaService } from "./media.service.ts";
import { InMemoryMediaStorage, MEDIA_STORAGE, S3MediaStorage } from "./media.storage.ts";

@Module({
  imports: [AuthModule],
  controllers: [MediaController, RegieCreatorMediaController],
  providers: [
    MediaRepository,
    MediaService,
    MediaQueueShutdown,
    {
      provide: MEDIA_STORAGE,
      useFactory: (config: AppConfig) =>
        config.nodeEnv === "test" ? new InMemoryMediaStorage() : new S3MediaStorage(config),
      inject: [CONFIG],
    },
    {
      provide: MEDIA_QUEUE,
      useFactory: (config: AppConfig) =>
        config.nodeEnv === "test" ? new InMemoryMediaQueue() : new BullMediaQueue(config),
      inject: [CONFIG],
    },
  ],
  exports: [MediaService],
})
export class MediaModule {}
