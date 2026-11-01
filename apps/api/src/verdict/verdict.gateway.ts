import { type OnModuleDestroy } from "@nestjs/common";
import {
  WebSocketGateway,
  WebSocketServer,
  type OnGatewayInit,
} from "@nestjs/websockets";
import type { Server } from "socket.io";
import type { Subscription } from "rxjs";
import { VerdictService } from "./verdict.service.ts";

@WebSocketGateway()
export class VerdictGateway implements OnGatewayInit, OnModuleDestroy {
  @WebSocketServer() server!: Server;

  private readonly verdicts: VerdictService;
  private subscription: Subscription | undefined;

  constructor(verdicts: VerdictService) {
    this.verdicts = verdicts;
  }

  afterInit(): void {
    this.subscription = this.verdicts.broadcasts.subscribe((event) => {
      this.server.emit(event.type, event);
    });
  }

  onModuleDestroy(): void {
    this.subscription?.unsubscribe();
  }
}
