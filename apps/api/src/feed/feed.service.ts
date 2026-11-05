import { BadRequestException, Inject, Injectable } from "@nestjs/common";
import { createHmac, timingSafeEqual } from "node:crypto";
import { CLOCK, type Clock } from "../clock.ts";
import { CONFIG, type AppConfig } from "../config.ts";
import {
  decodeContentCursor,
  encodeContentCursor,
} from "../posts/posts.ts";
import { PostsService } from "../posts/posts.service.ts";
import { decodeDuelCursor, encodeDuelCursor } from "../duels/duels.ts";
import { DuelsService } from "../duels/duels.service.ts";
import { ProfilesService } from "../profiles/profiles.service.ts";
import {
  composeFeed,
  type FeedCandidate,
  type FeedComposerState,
} from "./feed.ts";

const DEFAULT_PAGE_SIZE = 10;
const MAX_PAGE_SIZE = 30;
const MAX_UUID = "ffffffff-ffff-8fff-bfff-ffffffffffff";

interface FeedDuelContent {
  id: string;
  createdAt: Date;
  sponsorBrandName: string | null;
  voterCount?: number;
  feedRank?: number;
  rankingScore?: number;
}

interface FeedDuelSource {
  organicFeedPage(
    viewerId: string | null,
    cursorInput: string | undefined,
    limit: number,
    followedCreatorIds?: string[] | null,
    forYou?: boolean,
    snapshotAt?: Date,
  ): Promise<{ items: FeedDuelContent[]; hasMore: boolean }>;
  feedStatus?(viewerId: string): Promise<FeedStatus>;
  sponsoredFeedPage(
    viewerId: string | null,
    cursorInput: string | undefined,
    limit: number,
  ): Promise<{ items: FeedDuelContent[]; hasMore: boolean }>;
}

interface FeedPostContent {
  id: string;
  createdAt: Date;
  likeCount?: number;
  commentCount?: number;
  feedRank?: number;
  rankingScore?: number;
}

interface FeedPostSource {
  feed(
    viewerId: string | null,
    cursorInput: string | undefined,
    limitInput: number,
    ownerId: string | undefined,
    followedOnly?: boolean,
    trending?: boolean,
    forYou?: boolean,
    snapshotAt?: Date,
  ): Promise<{ items: FeedPostContent[]; nextCursor: string | null }>;
  recordFeedViews?(viewerId: string, postIds: string[]): Promise<{ recorded: number }>;
  trendingHashtags?(viewerId: string | null): Promise<Array<{ tag: string; uses: number }>>;
}

interface FeedCursor {
  mode: FeedMode;
  snapshotAt: string;
  duels: string;
  posts: string;
  sponsors: string;
  state: FeedComposerState;
}

type FeedMode = "pour_toi" | "tendances" | "suivis";

interface FeedProfileSource {
  followingIds(userId: string): Promise<string[]>;
  trendingCreators?(viewerId: string | null): Promise<Array<{
    id: string;
    name: string;
    followers: number;
    avatarUrl: string | null;
  }>>;
}

interface FeedStatus {
  remainingDuelsToVote: number;
  verdictsAvailable: boolean;
}

@Injectable()
export class FeedService {
  private readonly duels: FeedDuelSource;
  private readonly posts: FeedPostSource;
  private readonly cursorSecret: string;
  private readonly profiles: FeedProfileSource;
  private readonly clock: Clock;

  constructor(
    @Inject(DuelsService) duels: FeedDuelSource,
    @Inject(PostsService) posts: FeedPostSource,
    @Inject(CONFIG) config: Pick<AppConfig, "jwtSecret">,
    @Inject(ProfilesService) profiles: FeedProfileSource,
    @Inject(CLOCK) clock: Clock = { now: () => new Date() },
  ) {
    this.duels = duels;
    this.posts = posts;
    this.cursorSecret = config.jwtSecret;
    this.profiles = profiles;
    this.clock = clock;
  }

  async page(
    viewerId: string | null,
    cursorInput?: string,
    limitInput = DEFAULT_PAGE_SIZE,
    mode: FeedMode = "pour_toi",
  ) {
    const now = this.clock.now();
    const cursor = cursorInput
      ? decodeFeedCursor(cursorInput, this.cursorSecret, mode, now)
      : createInitialFeedCursor(now, mode);
    if (!cursor) throw new BadRequestException("Le curseur du fil est invalide.");
    if (!Number.isSafeInteger(limitInput) || limitInput < 1) {
      throw new BadRequestException("La taille de page doit être un entier positif.");
    }
    const limit = Math.min(limitInput, MAX_PAGE_SIZE);

    const trending = mode === "tendances";
    const forYou = mode === "pour_toi" && viewerId !== null;
    const snapshotAt = new Date(cursor.snapshotAt);
    const followedIds = mode === "suivis" || forYou
      ? viewerId ? await this.profiles.followingIds(viewerId) : []
      : null;
    const [duelsPage, postsPage, sponsorsPage, feedStatus] = await Promise.all([
      this.duels.organicFeedPage(
        viewerId,
        trending ? undefined : cursor.duels,
        limit + 1,
        followedIds,
        forYou,
        snapshotAt,
      ),
      this.posts.feed(
        viewerId,
        trending ? undefined : cursor.posts,
        limit + 1,
        undefined,
        mode === "suivis",
        trending,
        forYou,
        snapshotAt,
      ),
      mode !== "pour_toi"
        ? Promise.resolve({ items: [], hasMore: false })
        : this.duels.sponsoredFeedPage(viewerId, cursor.sponsors, limit + 1),
      forYou && this.duels.feedStatus
        ? this.duels.feedStatus(viewerId)
        : Promise.resolve({ remainingDuelsToVote: 0, verdictsAvailable: false }),
    ]);

    const organic: FeedCandidate<unknown>[] = [
      ...duelsPage.items
        .filter((content) =>
          !trending ||
          new Date(content.createdAt).getTime() >= now.getTime() - 48 * 60 * 60 * 1000,
        )
        .map((content) => ({
        id: content.id,
        createdAt: new Date(content.createdAt),
        source: "duels" as const,
        type: "duel" as const,
        content,
        sponsored: false,
        sponsorBrandName: null,
        ...(forYou && content.feedRank !== undefined
          ? { rankingGroup: content.feedRank }
          : {}),
        ...(forYou && content.rankingScore !== undefined
          ? { rankingScore: content.rankingScore }
          : {}),
        ...(trending
          ? { rankingScore: Number(content.voterCount ?? 0) }
          : {}),
        })),
      ...postsPage.items.map((content) => ({
        id: content.id,
        createdAt: new Date(content.createdAt),
        source: "posts" as const,
        type: "publication" as const,
        content,
        sponsored: false,
        sponsorBrandName: null,
        ...(forYou && content.feedRank !== undefined
          ? { rankingGroup: content.feedRank }
          : {}),
        ...(forYou && content.rankingScore !== undefined
          ? { rankingScore: content.rankingScore }
          : {}),
        ...(trending
          ? {
              rankingScore:
                Number(content.likeCount ?? 0) +
                Number(content.commentCount ?? 0) * 2,
            }
          : {}),
      })),
    ];
    const sponsors: FeedCandidate<unknown>[] = sponsorsPage.items.map((content) => ({
      id: content.id,
      createdAt: new Date(content.createdAt),
      source: "sponsors",
      type: "duel",
      content,
      sponsored: true,
      sponsorBrandName: content.sponsorBrandName,
    }));

    const composition = composeFeed(
      organic,
      sponsors,
      trending
        ? { organicSinceLastSponsor: 0, hasEmittedAny: false }
        : cursor.state,
      limit,
    );
    const lastDuel = lastSourceItem(composition.items, "duels");
    const lastPost = lastSourceItem(composition.items, "posts");
    const lastSponsor = lastSourceItem(composition.items, "sponsors");
    const nextCursor: FeedCursor = {
      mode,
      snapshotAt: cursor.snapshotAt,
      duels: lastDuel
        ? encodeDuelCursor({
            createdAt: lastDuel.createdAt,
            id: lastDuel.id,
            ...(lastDuel.rankingGroup === undefined ? {} : { feedRank: lastDuel.rankingGroup }),
            ...(lastDuel.rankingScore === undefined ? {} : { feedScore: lastDuel.rankingScore }),
          })
        : cursor.duels,
      posts: lastPost
        ? encodeContentCursor({
            createdAt: lastPost.createdAt,
            id: lastPost.id,
            ...(lastPost.rankingGroup === undefined ? {} : { feedRank: lastPost.rankingGroup }),
            ...(lastPost.rankingScore === undefined ? {} : { feedScore: lastPost.rankingScore }),
          })
        : cursor.posts,
      sponsors: lastSponsor
        ? encodeDuelCursor({ createdAt: lastSponsor.createdAt, id: lastSponsor.id })
        : cursor.sponsors,
      state: composition.state,
    };

    const hasMoreOrganic = !trending && (
      composition.hasUnconsumedOrganic ||
      duelsPage.hasMore ||
      postsPage.nextCursor !== null
    );
    const canContinueWithSponsors =
      composition.hasUnconsumedSponsors &&
      composition.state.hasEmittedAny &&
      (composition.state.organicSinceLastSponsor >= 5 || hasMoreOrganic);
    const hasMore = hasMoreOrganic || canContinueWithSponsors;

    const showCreatorSuggestions =
      trending || forYou || (mode === "suivis" && followedIds?.length === 0);
    const [trendingCreators, trendingHashtags] = trending
      ? await Promise.all([
          this.profiles.trendingCreators?.(viewerId) ?? [],
          this.posts.trendingHashtags?.(viewerId) ?? [],
        ])
      : [[], []];
    const suggestedCreators = showCreatorSuggestions && !trending
      ? await (this.profiles.trendingCreators?.(viewerId) ?? Promise.resolve([]))
      : [];
    return {
      items: composition.items.map(({ id, createdAt, type, content, sponsored, sponsorBrandName }) => ({
        id,
        createdAt,
        type,
        content,
        sponsored,
        sponsorBrandName,
      })),
      nextCursor: trending
        ? null
        : hasMore
        ? encodeFeedCursor(nextCursor, this.cursorSecret)
        : null,
      ...(trending ? { trendingCreators, trendingHashtags } : {}),
      ...(showCreatorSuggestions && !trending ? { suggestedCreators } : {}),
      remainingDuelsToVote: feedStatus.remainingDuelsToVote,
      verdictsAvailable: feedStatus.verdictsAvailable,
    };
  }

  recordViewed(viewerId: string, postIds: string[]) {
    if (!this.posts.recordFeedViews) {
      throw new BadRequestException("Le suivi des publications vues est indisponible.");
    }
    return this.posts.recordFeedViews(viewerId, postIds);
  }
}

function createInitialFeedCursor(snapshotAt: Date, mode: FeedMode): FeedCursor {
  const position = { createdAt: snapshotAt, id: MAX_UUID };
  const rankingCursor = mode === "pour_toi"
    ? { feedRank: -1, feedScore: 2147483647 }
    : {};
  return {
    mode,
    snapshotAt: snapshotAt.toISOString(),
    duels: encodeDuelCursor({ ...position, ...rankingCursor }),
    posts: encodeContentCursor({ ...position, ...rankingCursor }),
    sponsors: encodeDuelCursor(position),
    state: { organicSinceLastSponsor: 0, hasEmittedAny: false },
  };
}

function decodeFeedCursor(
  value: string | undefined,
  secret: string,
  expectedMode: FeedMode,
  fallbackSnapshotAt: Date,
): FeedCursor | null {
  if (!value) return null;
  try {
    if (value.length > 4096) return null;
    const [payload, signature, extra] = value.split(".");
    if (!payload || !signature || !/^[A-Za-z0-9_-]{43}$/u.test(signature) || extra !== undefined) return null;
    const expected = createHmac("sha256", secret).update(payload).digest();
    const actual = Buffer.from(signature, "base64url");
    if (actual.length !== expected.length || !timingSafeEqual(actual, expected)) return null;
    const parsed: unknown = JSON.parse(Buffer.from(payload, "base64url").toString("utf8"));
    if (
      typeof parsed !== "object" ||
      parsed === null ||
      !("duels" in parsed) ||
      !("posts" in parsed) ||
      !("sponsors" in parsed) ||
      !("mode" in parsed) ||
      !("state" in parsed) ||
      typeof parsed.duels !== "string" ||
      typeof parsed.posts !== "string" ||
      typeof parsed.sponsors !== "string" ||
      parsed.mode !== expectedMode ||
      typeof parsed.state !== "object" ||
      parsed.state === null ||
      !("organicSinceLastSponsor" in parsed.state) ||
      !("hasEmittedAny" in parsed.state) ||
      !Number.isSafeInteger(parsed.state.organicSinceLastSponsor) ||
      Number(parsed.state.organicSinceLastSponsor) < 0 ||
      Number(parsed.state.organicSinceLastSponsor) > 5 ||
      typeof parsed.state.hasEmittedAny !== "boolean"
    ) return null;
    if (
      !decodeDuelCursor(parsed.duels) ||
      !decodeContentCursor(parsed.posts) ||
      !decodeDuelCursor(parsed.sponsors)
    ) return null;
    const snapshotAt =
      "snapshotAt" in parsed && typeof parsed.snapshotAt === "string"
        ? new Date(parsed.snapshotAt)
        : fallbackSnapshotAt;
    if (!Number.isFinite(snapshotAt.getTime())) return null;
    return {
      mode: expectedMode,
      snapshotAt: snapshotAt.toISOString(),
      duels: parsed.duels,
      posts: parsed.posts,
      sponsors: parsed.sponsors,
      state: {
        organicSinceLastSponsor: Number(parsed.state.organicSinceLastSponsor),
        hasEmittedAny: parsed.state.hasEmittedAny,
      },
    };
  } catch {
    return null;
  }
}

function encodeFeedCursor(cursor: FeedCursor, secret: string): string {
  const payload = Buffer.from(JSON.stringify(cursor)).toString("base64url");
  const signature = createHmac("sha256", secret).update(payload).digest("base64url");
  return `${payload}.${signature}`;
}

function lastSourceItem<T>(
  items: FeedCandidate<T>[],
  source: FeedCandidate<T>["source"],
): FeedCandidate<T> | undefined {
  return items.filter((item) => item.source === source).at(-1);
}
