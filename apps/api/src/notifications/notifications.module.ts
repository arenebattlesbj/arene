import { Module } from "@nestjs/common";
import { AuthModule } from "../auth/auth.module.ts";
import { BlocksModule } from "../moderation/blocks.module.ts";
import { AuthGuard } from "../auth/auth.guards.ts";
import { MediaModule } from "../media/media.module.ts";
import { NotificationsController } from "./notifications.controller.ts";
import { NotificationsRepository } from "./notifications.repository.ts";
import { FirebasePushSender, NotificationsService, PUSH_SENDER } from "./push-sender.ts";

@Module({
  imports: [AuthModule, BlocksModule, MediaModule],
  controllers: [NotificationsController],
  providers: [
    NotificationsRepository,
    NotificationsService,
    AuthGuard,
    FirebasePushSender,
    { provide: PUSH_SENDER, useExisting: FirebasePushSender },
  ],
  exports: [NotificationsService],
})
export class NotificationsModule {}
