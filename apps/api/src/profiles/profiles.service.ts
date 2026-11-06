import { BadRequestException, ConflictException, Injectable, NotFoundException } from "@nestjs/common";
import type { ProfileFieldsUpdate } from "./profiles.ts";
import {
  decodeProfileCursor,
  encodeProfileCursor,
  isValidCampColorId,
  isValidCampName,
  isValidProfileCategory,
  isValidProfilePresentation,
} from "./profiles.ts";
import { ProfilesRepository } from "./profiles.repository.ts";
import type { DatabaseTransaction } from "../db/database.ts";
import { BlocksService } from "../moderation/blocks.service.ts";
import { NotificationsService } from "../notifications/push-sender.ts";
import { MediaService } from "../media/media.service.ts";

const MAX_CONNECTIONS_PAGE = 50;

@Injectable()
export class ProfilesService {
  private readonly repository: ProfilesRepository;
  private readonly blocks: BlocksService;
  private readonly notifications: NotificationsService;
  private readonly media: MediaService;

  constructor(repository: ProfilesRepository, blocks: BlocksService, notifications: NotificationsService, media: MediaService) {
    this.repository = repository;
    this.blocks = blocks;
    this.notifications = notifications;
    this.media = media;
  }

  accountPreferences(userId: string) {
    return this.repository.accountPreferences(userId);
  }

  async updateAccountPreferences(
    userId: string,
    input: Partial<{
      privateAccount: boolean;
      allowDuels: boolean;
      allowComments: boolean;
      showSeasonCredits: boolean;
      dataSaver: boolean;
    }>,
  ) {
    if (!Object.values(input).some((value) => value !== undefined)) {
      throw new BadRequestException("Modifie au moins une préférence.");
    }
    return this.repository.updateAccountPreferences(userId, input);
  }

  async regieCreators(q: string | undefined, cursorInput: string | undefined, limitInput = 20) {
    if (!Number.isSafeInteger(limitInput) || limitInput < 1) throw new BadRequestException("La taille de page est invalide.");
    const limit = Math.min(limitInput, 50);
    const cursor = decodeProfilesCursor(cursorInput);
    if (cursorInput && !cursor) throw new BadRequestException("Le curseur de pagination est invalide.");
    const rows = await this.repository.regieCreators(q, limit + 1, cursor);
    const items = rows.slice(0, limit).map((creator) => ({
      id: creator.id,
      pseudo: creator.name,
      name: creator.name,
      campName: creator.campName,
      campColorId: creator.campColorId,
    }));
    const last = rows.slice(0, limit).at(-1);
    return { items, nextCursor: rows.length > limit && last ? encodeProfilesCursor({ createdAt: last.createdAt, id: last.id }) : null };
  }

  async getProfile(userId: string, viewerId: string) {
    if (userId !== viewerId && (await this.blocks.areBlocked(userId, viewerId))) {
      throw new NotFoundException("Ce profil est introuvable.");
    }
    let profile = await this.repository.profile(userId, viewerId);
    if (!profile) throw new NotFoundException("Ce profil est introuvable.");
    if (profile.verified) {
      await this.repository.ensureCreatorTribe(userId);
      profile = await this.repository.profile(userId, viewerId);
      if (!profile) throw new NotFoundException("Ce profil est introuvable.");
    }
    return this.withProfileMedia(profile, viewerId);
  }

  async ensureCreatorTribes(userIds: readonly string[]) {
    const uniqueIds = [...new Set(userIds)];
    const tribes = await Promise.all(uniqueIds.map((userId) => this.repository.ensureCreatorTribe(userId)));
    if (tribes.some((tribe) => tribe === null)) {
      throw new ConflictException("Une saison exige des créateurs actifs dont l’identité est vérifiée.");
    }

    return tribes;
  }

  async creatorTribes(userIds: readonly string[]) {
    const tribes = await this.repository.creatorTribes(userIds);
    if (tribes.length !== new Set(userIds).size) {
      throw new NotFoundException("Une tribu de créateur est introuvable.");
    }
    return tribes;
  }

  async communities(viewerId: string) {
    const communities = await this.repository.communities(
      viewerId,
      await this.blocks.blockedIds(viewerId),
    );
    const ids = [...new Set(
      [...communities.joined, ...communities.discover]
        .map((community) => community.avatarMediaId)
        .filter((id): id is string => id !== null),
    )];
    const variants = ids.length ? await this.media.displayVariants(ids) : [];
    const avatars = new Map(
      variants.flatMap((item) => item ? [[item.mediaId, item.variants.image ?? null] as const] : []),
    );
    const hydrate = (items: typeof communities.joined) => items.map(({ avatarMediaId, ...item }) => ({
      ...item,
      avatarUrl: avatarMediaId ? avatars.get(avatarMediaId) ?? null : null,
    }));
    return {
      joined: hydrate(communities.joined),
      discover: hydrate(communities.discover),
    };
  }

  async creatorTribePage(viewerId: string, creatorId: string) {
    const creator = await this.getProfile(creatorId, viewerId);
    if (!creator.verified || !creator.tribe) {
      throw new NotFoundException("Cette tribu est introuvable.");
    }
    const activity = await this.repository.creatorTribeActivity(creatorId, viewerId);
    if (!activity) throw new NotFoundException("Cette tribu est introuvable.");
    return { creator, ...activity };
  }

  async joinCreatorTribe(userId: string, creatorId: string) {
    if (userId === creatorId) {
      throw new ConflictException("Tu ne peux pas rejoindre ta propre tribu.");
    }
    if (await this.blocks.areBlocked(userId, creatorId)) {
      throw new NotFoundException("Cette communauté est introuvable.");
    }
    const tribe = await this.repository.creatorTribeMembership(creatorId, userId);
    if (!tribe) throw new NotFoundException("Cette communauté est introuvable.");
    await this.repository.joinCreatorTribe(userId, creatorId);
    return this.repository.creatorTribeMembership(creatorId, userId);
  }

  async leaveCreatorTribe(userId: string, creatorId: string) {
    if (await this.blocks.areBlocked(userId, creatorId)) {
      throw new NotFoundException("Cette communauté est introuvable.");
    }
    const tribe = await this.repository.creatorTribeMembership(creatorId, userId);
    if (!tribe) throw new NotFoundException("Cette communauté est introuvable.");
    await this.repository.leaveCreatorTribe(userId, creatorId);
    return this.repository.creatorTribeMembership(creatorId, userId);
  }

  campIdentities(userIds: readonly string[]) {
    return this.repository.campIdentities(userIds);
  }

  displayNamesInTransaction(tx: DatabaseTransaction, userIds: readonly string[]) {
    return this.repository.displayNamesInTransaction(tx, [...new Set(userIds)]);
  }

  async isFollowing(followerId: string, followedId: string): Promise<boolean> {
    return this.repository.isFollowing(followerId, followedId);
  }

  async followingIds(userId: string): Promise<string[]> {
    const [following, excluded] = await Promise.all([
      this.repository.followingIds(userId),
      this.blocks.blockedIds(userId),
    ]);
    const blocked = new Set(excluded);
    return following.filter((followedId) => !blocked.has(followedId));
  }

  async trendingCreators(viewerId: string | null) {
    const excludedUserIds = viewerId
      ? await this.blocks.blockedIds(viewerId)
      : [];
    const creators = await this.repository.trendingCreators(
      viewerId,
      excludedUserIds,
    );
    const mediaIds = creators.flatMap((creator) =>
      creator.avatarMediaId ? [creator.avatarMediaId] : [],
    );
    const variants = await this.media.displayVariants(mediaIds);
    const byId = new Map(
      variants.flatMap((item) =>
        item ? [[item.mediaId, item.variants] as const] : [],
      ),
    );
    return creators.map((creator) => ({
      id: creator.id,
      name: creator.name,
      followers: creator.followers,
      campName: creator.campName ?? `Camp ${creator.name}`,
      campColorId: creator.campColorId,
      avatarUrl: creator.avatarMediaId
        ? byId.get(creator.avatarMediaId)?.image ?? null
        : null,
    }));
  }

  followerIds(userId: string): Promise<string[]> {
    return this.repository.followerIds(userId);
  }

  async updateProfile(userId: string, update: ProfileFieldsUpdate) {
    if (
      update.category === undefined &&
      update.presentation === undefined &&
      update.campName === undefined &&
      update.campColorId === undefined &&
      update.avatarMediaId === undefined &&
      update.coverMediaId === undefined
    ) {
      throw new BadRequestException("Modifie au moins un champ du profil.");
    }
    if (update.category !== undefined && update.category !== null && !isValidProfileCategory(update.category)) {
      throw new BadRequestException("La catégorie doit contenir de 1 à 80 caractères.");
    }
    if (
      update.presentation !== undefined &&
      update.presentation !== null &&
      !isValidProfilePresentation(update.presentation)
    ) {
      throw new BadRequestException("La présentation doit contenir de 1 à 500 caractères.");
    }
    if (update.campName !== undefined && update.campName !== null && !isValidCampName(update.campName)) {
      throw new BadRequestException("Le nom du camp doit contenir de 1 à 30 caractères.");
    }
    if (
      update.campColorId !== undefined &&
      update.campColorId !== null &&
      !isValidCampColorId(update.campColorId)
    ) {
      throw new BadRequestException("La couleur du camp ne fait pas partie de la palette Arène.");
    }
    if (update.campName !== undefined || update.campColorId !== undefined) {
      const profile = await this.repository.profile(userId, userId);
      if (!profile?.verified) {
        throw new ConflictException("Seuls les créateurs vérifiés peuvent personnaliser leur camp.");
      }
    }
    for (const mediaId of [update.avatarMediaId, update.coverMediaId]) {
      if (mediaId !== undefined && mediaId !== null) {
        await this.media.requireApprovedOwned(userId, [mediaId]);
      }
    }
    await this.repository.updateProfile(userId, update);
    return this.getProfile(userId, userId);
  }

  async follow(followerId: string, followedId: string) {
    if (followerId === followedId) throw new ConflictException("Tu ne peux pas t’abonner à ton propre profil.");
    if (await this.blocks.areBlocked(followerId, followedId)) throw new NotFoundException("Ce profil est introuvable.");
    if (!(await this.repository.userExists(followedId))) throw new NotFoundException("Ce profil est introuvable.");
    await this.repository.transaction(async (tx) => {
      const added = await this.repository.followInTransaction(tx, followerId, followedId);
      if (added) {
        await this.notifications.notifyInTransaction(tx, {
        recipientId: followedId,
        sourceUserId: followerId,
        eventKey: `follow:${followerId}:${followedId}`,
        category: "follow",
        title: "Nouvel abonné",
        body: "Une personne s’est abonnée à ton profil.",
        routeType: "profile",
        routeId: followerId,
        });
      }
    });
    return this.getProfile(followedId, followerId);
  }

  async unfollow(followerId: string, followedId: string) {
    if (followerId === followedId) throw new ConflictException("Tu ne peux pas te désabonner de ton propre profil.");
    if (await this.blocks.areBlocked(followerId, followedId)) throw new NotFoundException("Ce profil est introuvable.");
    if (!(await this.repository.userExists(followedId))) throw new NotFoundException("Ce profil est introuvable.");
    await this.repository.unfollow(followerId, followedId);
    return this.getProfile(followedId, followerId);
  }

  async connections(
    userId: string,
    viewerId: string,
    direction: "followers" | "following",
    cursorInput: string | undefined,
    limitInput: number,
  ) {
    if (userId !== viewerId && (await this.blocks.areBlocked(userId, viewerId))) {
      throw new NotFoundException("Ce profil est introuvable.");
    }
    const [blockedByOwner, blockedByViewer] = await Promise.all([
      this.blocks.blockedIds(userId),
      this.blocks.blockedIds(viewerId),
    ]);
    const excludedUserIds = [...new Set([...blockedByOwner, ...blockedByViewer])];
    if (!(await this.repository.userExists(userId))) throw new NotFoundException("Ce profil est introuvable.");
    const cursor = decodeProfileCursor(cursorInput);
    if (cursorInput && !cursor) throw new BadRequestException("Le curseur de pagination est invalide.");
    const limit = Math.min(Math.max(limitInput, 1), MAX_CONNECTIONS_PAGE);
    const page = await this.repository.connections(userId, viewerId, direction, excludedUserIds, cursor, limit);
    const mediaIds = page.items.map((item) => item.avatarMediaId).filter((id): id is string => id !== null);
    const ownedIds = new Set(page.items.filter((item) => item.id === viewerId).map((item) => item.avatarMediaId).filter((id): id is string => id !== null));
    const approved = mediaIds.length > 0 ? await this.media.displayVariants(mediaIds) : [];
    const approvedById = new Map(approved.filter((item): item is NonNullable<typeof item> => item !== null).map((item) => [item.mediaId, item.variants.image ?? null]));
    const owned = ownedIds.size > 0 ? await this.media.ownedVariants(viewerId, [...ownedIds]).catch(() => []) : [];
    const ownedById = new Map(owned.filter((item): item is NonNullable<typeof item> => item !== null).map((item) => [item.mediaId, item.variants.image ?? null]));
    return {
      items: page.items.map((item) => ({
        id: item.id,
        name: item.name,
        verified: item.verified,
        avatarUrl: item.avatarMediaId ? (item.id === viewerId ? ownedById : approvedById).get(item.avatarMediaId) ?? null : null,
        followers: item.followers,
        isFollowing: item.isFollowing,
        createdAt: item.createdAt,
      })),
      nextCursor: page.nextCursor ? encodeProfileCursor(page.nextCursor) : null,
    };
  }

  private async withProfileMedia(profile: Awaited<ReturnType<ProfilesRepository["profile"]>> & object, viewerId: string) {
    const ids = [profile.avatarMediaId, profile.coverMediaId].filter((id): id is string => id !== null);
    const variants = ids.length === 0
      ? []
      : viewerId === profile.id
      ? await this.media.ownedVariants(viewerId, ids)
      : await this.media.displayVariants(ids);
    const byId = new Map(variants.filter((item): item is NonNullable<typeof item> => item !== null).map((item) => [item.mediaId, item.variants]));
    return {
      ...profile,
      avatarUrl: profile.avatarMediaId ? byId.get(profile.avatarMediaId)?.image ?? null : null,
      coverUrl: profile.coverMediaId ? byId.get(profile.coverMediaId)?.image ?? null : null,
    };
  }
}

function decodeProfilesCursor(cursor: string | undefined): { createdAt: Date; id: string } | null {
  if (!cursor) return null;
  try {
    const value = JSON.parse(Buffer.from(cursor, "base64url").toString("utf8")) as { createdAt?: unknown; id?: unknown };
    if (typeof value.createdAt !== "string" || typeof value.id !== "string") return null;
    const createdAt = new Date(value.createdAt);
    return Number.isFinite(createdAt.getTime()) ? { createdAt, id: value.id } : null;
  } catch {
    return null;
  }
}

function encodeProfilesCursor(cursor: { createdAt: Date; id: string }): string {
  return Buffer.from(JSON.stringify({ createdAt: cursor.createdAt.toISOString(), id: cursor.id })).toString("base64url");
}
