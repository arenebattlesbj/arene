import { BadRequestException, Injectable } from "@nestjs/common";
import { BlocksService } from "../moderation/blocks.service.ts";
import { MediaService } from "../media/media.service.ts";
import { ProfilesService } from "../profiles/profiles.service.ts";
import { decodeSearchCursor, encodeSearchCursor, normalizeSearchQuery, type SearchType } from "./search.ts";
import { SearchRepository } from "./search.repository.ts";

const MAX_PAGE_SIZE = 30;

@Injectable()
export class SearchService {
  private readonly repository: SearchRepository;
  private readonly blocks: BlocksService;
  private readonly profiles: ProfilesService;
  private readonly media: MediaService;

  constructor(
    repository: SearchRepository,
    blocks: BlocksService,
    profiles: ProfilesService,
    media: MediaService,
  ) {
    this.repository = repository;
    this.blocks = blocks;
    this.profiles = profiles;
    this.media = media;
  }

  async search(
    queryInput: string | undefined,
    typeInput: string | undefined,
    viewerId: string | null,
    cursorInput: string | undefined,
    limitInput: number,
  ) {
    const query = normalizeSearchQuery(queryInput ?? "");
    if ([...query].length < 2 || [...query].length > 80) {
      throw new BadRequestException("La recherche doit contenir de 2 à 80 caractères.");
    }
    const type = typeInput ?? "all";
    if (!["all", "creators", "posts", "communities"].includes(type)) {
      throw new BadRequestException("Le filtre de recherche est invalide.");
    }
    if (!Number.isSafeInteger(limitInput) || limitInput < 1) {
      throw new BadRequestException("La taille de page est invalide.");
    }
    const cursor = decodeSearchCursor(cursorInput);
    if (cursorInput && !cursor) throw new BadRequestException("Le curseur de recherche est invalide.");
    const limit = Math.min(limitInput, MAX_PAGE_SIZE);
    const [followingIds, blockedIds] = viewerId
      ? await Promise.all([this.profiles.followingIds(viewerId), this.blocks.blockedIds(viewerId)])
      : [[], []];
    const records = await this.repository.search(
      query,
      type as SearchType,
      viewerId,
      followingIds,
      blockedIds,
      cursor,
      limit,
    );
    const page = records.slice(0, limit);
    const mediaIds = [...new Set(page.flatMap((item) => [
      item.avatarMediaId,
      ...item.mediaIds.slice(0, 1),
    ]).filter((id): id is string => id !== null))];
    const variants = await this.media.displayVariants(mediaIds);
    const byId = new Map(
      variants.flatMap((item) => item ? [[item.mediaId, item.variants] as const] : []),
    );
    const last = page.at(-1);
    return {
      items: page.map((item) => ({
        id: item.id,
        type: item.type,
        title: item.title,
        body: item.body,
        createdAt: item.createdAt,
        ownerId: item.ownerId,
        avatarUrl: item.avatarMediaId ? byId.get(item.avatarMediaId)?.image ?? null : null,
        mediaUrl: item.mediaIds[0] ? byId.get(item.mediaIds[0])?.image ?? byId.get(item.mediaIds[0])?.thumbnail ?? null : null,
        verified: item.verified,
        category: item.category,
        followerCount: item.followerCount,
        memberCount: item.memberCount,
        isFollowing: item.isFollowing,
        isMember: item.isMember,
      })),
      nextCursor: records.length > limit && last
        ? encodeSearchCursor({ createdAt: last.createdAt, id: last.id, type: last.type })
        : null,
    };
  }
}
