import { HttpException, HttpStatus, Inject, Injectable, type CanActivate, type ExecutionContext } from "@nestjs/common";
import { RATE_LIMIT_STORE, type RateLimitStore } from "../rate-limit.ts";
import type { AuthenticatedIdentity } from "../auth/auth.service.ts";

@Injectable()
export class ProfileRateLimitGuard implements CanActivate {
  private readonly rateLimitStore: RateLimitStore;

  constructor(@Inject(RATE_LIMIT_STORE) rateLimitStore: RateLimitStore) {
    this.rateLimitStore = rateLimitStore;
  }

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const identity = context.switchToHttp().getRequest<{ user?: AuthenticatedIdentity }>().user;
    if (!identity) throw new HttpException("Connexion requise.", HttpStatus.UNAUTHORIZED);
    if (!(await this.rateLimitStore.consume(`rate:profile:follow:${identity.userId}`, 30, 60_000))) {
      throw new HttpException("Tu effectues trop d’abonnements. Réessaie dans une minute.", HttpStatus.TOO_MANY_REQUESTS);
    }
    return true;
  }
}
