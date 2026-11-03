import { BadRequestException, Inject, Injectable } from "@nestjs/common";
import { createHmac, timingSafeEqual } from "node:crypto";
import { CONFIG, type AppConfig } from "../config.ts";
import {
  decodeContentCursor,
  encodeContentCursor,
} from "../posts/posts.ts";
import { PostsService } from "../posts/posts.service.ts";
import { decodeDuelCursor, encodeDuelCursor } from "../duels/duels.ts";
import { DuelsService } from "../duels/duels.service.ts";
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
}

interface FeedDuelSource {
  organicFeedPage(
    viewerId: string | null,
    cursorInput: string | undefined,
    limit: number,
  ): Promise<{ items: FeedDuelContent[]; hasMore: boolean }>;
  sponsoredFeedPage(
    viewerId: string | null,
    cursorInput: string | undefined,
    limit: number,
  ): Promise<{ items: FeedDuelContent[]; hasMore: boolean }>;
}

interface FeedPostContent {
  id: string;
  createdAt: Date;
}

interface FeedPostSource {
  feed(
    viewerId: string | null,
    cursorInput: string | undefined,
    limitInput: number,
    ownerId: string | undefined,
  ): Promise<{ items: FeedPostContent[]; nextCursor: string | null }>;
}

interface FeedCursor {
  duels: string;
  posts: string;
  sponsors: string;
  state: FeedComposerState;
}

@Injectable()
export class FeedService {
  private readonly duels: FeedDuelSource;
  private readonly posts: FeedPostSource;
  private readonly cursorSecret: string;

  constructor(
    @Inject(DuelsService) duels: FeedDuelSource,
    @Inject(PostsService) posts: FeedPostSource,
    @Inject(CONFIG) config: Pick<AppConfig, "jwtSecret">,
  ) {
    this.duels = duels;
    this.posts = posts;
    this.cursorSecret = config.jwtSecret;
  }

  async page(viewerId: string | null, cursorInput?: string, limitInput = DEFAULT_PAGE_SIZE) {
    const cursor = cursorInput
      ? decodeFeedCursor(cursorInput, this.cursorSecret)
      : createInitialFeedCursor(new Date());
    if (!cursor) throw new BadRequestException("Le curseur du fil est invalide.");
    if (!Number.isSafeInteger(limitInput) || limitInput < 1) {
      throw new BadRequestException("La taille de page doit être un entier positif.");
    }
    const limit = Math.min(limitInput, MAX_PAGE_SIZE);

    const [duelsPage, postsPage, sponsorsPage] = await Promise.all([
      this.duels.organicFeedPage(viewerId, cursor.duels, limit + 1),
      this.posts.feed(viewerId, cursor.posts, limit + 1, undefined),
      this.duels.sponsoredFeedPage(viewerId, cursor.sponsors, limit + 1),
    ]);

    const organic: FeedCandidate<unknown>[] = [
      ...duelsPage.items.map((content) => ({
        id: content.id,
        createdAt: new Date(content.createdAt),
        source: "duels" as const,
        type: "duel" as const,
        content,
        sponsored: false,
        sponsorBrandName: null,
      })),
      ...postsPage.items.map((content) => ({
        id: content.id,
        createdAt: new Date(content.createdAt),
        source: "posts" as const,
        type: "publication" as const,
        content,
        sponsored: false,
        sponsorBrandName: null,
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

    const composition = composeFeed(organic, sponsors, cursor.state, limit);
    const lastDuel = lastSourceItem(composition.items, "duels");
    const lastPost = lastSourceItem(composition.items, "posts");
    const lastSponsor = lastSourceItem(composition.items, "sponsors");
    const nextCursor: FeedCursor = {
      duels: lastDuel
        ? encodeDuelCursor({ createdAt: lastDuel.createdAt, id: lastDuel.id })
        : cursor.duels,
      posts: lastPost
        ? encodeContentCursor({ createdAt: lastPost.createdAt, id: lastPost.id })
        : cursor.posts,
      sponsors: lastSponsor
        ? encodeDuelCursor({ createdAt: lastSponsor.createdAt, id: lastSponsor.id })
        : cursor.sponsors,
      state: composition.state,
    };

    const hasMoreOrganic =
      composition.hasUnconsumedOrganic || duelsPage.hasMore || postsPage.nextCursor !== null;
    const canContinueWithSponsors =
      composition.hasUnconsumedSponsors &&
      composition.state.hasEmittedAny &&
      (composition.state.organicSinceLastSponsor >= 5 || hasMoreOrganic);
    const hasMore = hasMoreOrganic || canContinueWithSponsors;

    return {
      items: composition.items.map(({ id, createdAt, type, content, sponsored, sponsorBrandName }) => ({
        id,
        createdAt,
        type,
        content,
        sponsored,
        sponsorBrandName,
      })),
      nextCursor: hasMore ? encodeFeedCursor(nextCursor, this.cursorSecret) : null,
    };
  }
}

function createInitialFeedCursor(snapshotAt: Date): FeedCursor {
  const position = { createdAt: snapshotAt, id: MAX_UUID };
  return {
    duels: encodeDuelCursor(position),
    posts: encodeContentCursor(position),
    sponsors: encodeDuelCursor(position),
    state: { organicSinceLastSponsor: 0, hasEmittedAny: false },
  };
}

function decodeFeedCursor(value: string | undefined, secret: string): FeedCursor | null {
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
      !("state" in parsed) ||
      typeof parsed.duels !== "string" ||
      typeof parsed.posts !== "string" ||
      typeof parsed.sponsors !== "string" ||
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
    return {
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
