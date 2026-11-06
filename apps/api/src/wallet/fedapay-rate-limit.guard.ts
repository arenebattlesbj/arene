import { Inject, Injectable, UnauthorizedException, type CanActivate, type ExecutionContext } from "@nestjs/common";
import { RATE_LIMIT_STORE, rateLimitExceeded, type RateLimitStore } from "../rate-limit.ts";

@Injectable()
export class FedapayRateLimitGuard implements CanActivate {
  private readonly store: RateLimitStore;

  constructor(@Inject(RATE_LIMIT_STORE) store: RateLimitStore) {
    this.store = store;
  }

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const request = context.switchToHttp().getRequest<{
      ip?: string;
      socket?: { remoteAddress?: string };
    }>();
    const address = request.ip ?? request.socket?.remoteAddress;
    if (!address) throw new UnauthorizedException("Adresse réseau indisponible.");
    if (!(await this.store.consume(`rate:fedapay:${address}`, 5, 60_000))) {
      throw rateLimitExceeded();
    }
    return true;
  }
}
