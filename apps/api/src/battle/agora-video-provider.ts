import { Inject, Injectable, ServiceUnavailableException } from "@nestjs/common";
import { createRequire } from "node:module";
import { CLOCK, type Clock } from "../clock.ts";
import { CONFIG, type AppConfig } from "../config.ts";

const agoraToken = createRequire(import.meta.url)("agora-token") as typeof import("agora-token");
const TOKEN_TTL_SECONDS = 300;
const AGORA_ID_PATTERN = /^[\da-f]{32}$/iu;

export type BattleVideoRole = "publisher" | "subscriber";

export interface BattleVideoCredentials {
  battleId: string;
  userId: string;
  role: BattleVideoRole;
}

export interface BattleVideoToken {
  appId: string;
  channelName: string;
  userAccount: string;
  token: string;
  role: BattleVideoRole;
  expiresAt: string;
}

@Injectable()
export class AgoraVideoProvider {
  private readonly config: AppConfig;
  private readonly clock: Clock;

  constructor(@Inject(CONFIG) config: AppConfig, @Inject(CLOCK) clock: Clock) {
    this.config = config;
    this.clock = clock;
  }

  issue(credentials: BattleVideoCredentials): BattleVideoToken {
    const { agoraAppId: appId, agoraAppCertificate: certificate } = this.config;
    if (
      !appId ||
      !certificate ||
      !AGORA_ID_PATTERN.test(appId) ||
      !AGORA_ID_PATTERN.test(certificate) ||
      (credentials.role === "subscriber" && !this.config.agoraAudienceAuthEnabled)
    ) {
      throw new ServiceUnavailableException("Le service vidéo n’est pas configuré pour cet accès.");
    }

    const expiresAtSeconds = Math.floor(this.clock.now().getTime() / 1000) + TOKEN_TTL_SECONDS;
    const token = agoraToken.RtcTokenBuilder.buildTokenWithUserAccount(
      appId,
      certificate,
      credentials.battleId,
      credentials.userId,
      credentials.role === "publisher" ? agoraToken.RtcRole.PUBLISHER : agoraToken.RtcRole.SUBSCRIBER,
      expiresAtSeconds,
      expiresAtSeconds,
    );
    if (!token) throw new ServiceUnavailableException("Impossible de créer l’accès vidéo.");

    return {
      appId,
      channelName: credentials.battleId,
      userAccount: credentials.userId,
      token,
      role: credentials.role,
      expiresAt: new Date(expiresAtSeconds * 1000).toISOString(),
    };
  }
}
