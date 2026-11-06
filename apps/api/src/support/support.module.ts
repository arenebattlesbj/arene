import { Module } from "@nestjs/common";
import { AuthModule } from "../auth/auth.module.ts";
import { NotificationsModule } from "../notifications/notifications.module.ts";
import { SupportController, SupportRegieController } from "./support.controller.ts";
import { SupportRepository } from "./support.repository.ts";
import { SupportService } from "./support.service.ts";

@Module({
  imports: [AuthModule, NotificationsModule],
  controllers: [SupportController, SupportRegieController],
  providers: [SupportRepository, SupportService],
  exports: [SupportService],
})
export class SupportModule {}
