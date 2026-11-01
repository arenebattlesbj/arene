import { ForbiddenException, Inject, Injectable, NotFoundException, ConflictException } from "@nestjs/common";
import type { AuthenticatedIdentity } from "../auth/auth.service.ts";
import { BattleRepository } from "./battle.repository.ts";
import { AgoraVideoProvider, type BattleVideoRole, type BattleVideoToken } from "./agora-video-provider.ts";
import { BlocksService } from "../moderation/blocks.service.ts";

type VideoBattleLookup = Pick<BattleRepository, "findVideoContext">;
type VideoTokenIssuer = Pick<AgoraVideoProvider, "issue">;
type BattleBlockLookup = Pick<BlocksService, "areBlocked">;

@Injectable()
export class BattleVideoService {
  private readonly repository: VideoBattleLookup;
  private readonly provider: VideoTokenIssuer;
  private readonly blocks: BattleBlockLookup;

  constructor(
    @Inject(BattleRepository) repository: VideoBattleLookup,
    @Inject(AgoraVideoProvider) provider: VideoTokenIssuer,
    @Inject(BlocksService) blocks: BattleBlockLookup,
  ) {
    this.repository = repository;
    this.provider = provider;
    this.blocks = blocks;
  }

  async issueAccess(battleId: string, identity: AuthenticatedIdentity): Promise<BattleVideoToken> {
    if (!identity.accountVerified) throw new ForbiddenException("Un compte vérifié est requis pour rejoindre le direct.");

    const battle = await this.repository.findVideoContext(battleId);
    if (!battle) throw new NotFoundException(`Bataille inconnue : ${battleId}`);
    const creators = [battle.creatorAId, battle.creatorBId];
    for (const creatorId of creators) {
      if (await this.blocks.areBlocked(identity.userId, creatorId)) {
        throw new NotFoundException("Bataille inconnue ou inaccessible.");
      }
    }
    if (battle.status !== "LIVE") throw new ConflictException("Le direct n’est pas actif.");

    const isCreator = identity.userId === battle.creatorAId || identity.userId === battle.creatorBId;
    if (isCreator && !identity.roles.includes("createur_verifie")) {
      throw new ForbiddenException("Le compte créateur n’est pas vérifié.");
    }
    const role: BattleVideoRole = isCreator ? "publisher" : "subscriber";
    return this.provider.issue({ battleId, userId: identity.userId, role });
  }
}
