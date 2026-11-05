import assert from "node:assert/strict";
import { describe, it } from "node:test";
import { decodeContentCursor, encodeContentCursor } from "../posts/posts.ts";
import { decodeDuelCursor, encodeDuelCursor } from "../duels/duels.ts";
import { composeFeed, type FeedCandidate, type FeedComposerState } from "./feed.ts";
import { FeedService } from "./feed.service.ts";

describe("composition du fil", () => {
  it("classe les éléments selon leur score sans modifier le mode chronologique", () => {
    const items = [
      { ...candidate("ancien", "posts", "publication", 1), rankingScore: 2 },
      { ...candidate("populaire", "duels", "duel", 2), rankingScore: 12 },
    ];
    const result = composeFeed(
      items,
      [],
      { organicSinceLastSponsor: 0, hasEmittedAny: false },
      10,
    );
    assert.deepEqual(result.items.map(({ id }) => id), ["populaire", "ancien"]);
  });

  it("fait passer les nouveautés avant les publications suivies et populaires", () => {
    const items = [
      { ...candidate("populaire", "posts", "publication", 1), rankingGroup: 2, rankingScore: 90 },
      { ...candidate("nouveau", "posts", "publication", 2), rankingGroup: 0, rankingScore: 0 },
      { ...candidate("suivi", "duels", "duel", 3), rankingGroup: 1, rankingScore: 3 },
    ];
    const result = composeFeed(
      items,
      [],
      { organicSinceLastSponsor: 0, hasEmittedAny: false },
      10,
    );

    assert.deepEqual(result.items.map(({ id }) => id), ["nouveau", "suivi", "populaire"]);
  });

  it("renvoie les tendances et active les classements serveur dédiés", async () => {
    const creators = [{ id: uuid(1), name: "Nova", followers: 42, avatarUrl: null }];
    const duelsSource = {
      organicFeedPage: async (
        _viewerId: string | null,
        cursor: string | undefined,
        _limit: number,
        followedIds?: string[] | null,
      ) => {
        assert.equal(cursor, undefined);
        assert.equal(followedIds, null);
        return {
          items: [{
            id: uuid(2),
            createdAt: new Date(),
            sponsorBrandName: null,
            voterCount: 7,
          }],
          hasMore: false,
        };
      },
      sponsoredFeedPage: async () => ({ items: [], hasMore: false }),
    };
    const postsSource = {
      feed: async (
        _viewerId: string | null,
        _cursor: string | undefined,
        _limit: number,
        _ownerId: string | undefined,
        _followedOnly?: boolean,
        trending?: boolean,
      ) => {
        assert.equal(trending, true);
        return { items: [], nextCursor: null };
      },
      trendingHashtags: async () => [{ tag: "danse", uses: 9 }],
    };
    const feed = new FeedService(
      duelsSource,
      postsSource,
      { jwtSecret: "test-feed-cursor-secret" },
      {
        followingIds: async () => [],
        trendingCreators: async () => creators,
      },
    );

    const result = await feed.page(null, undefined, 10, "tendances");
    assert.equal(result.nextCursor, null);
    assert.deepEqual(result.trendingCreators, creators);
    assert.deepEqual(result.trendingHashtags, [{ tag: "danse", uses: 9 }]);
    assert.equal(result.items.length, 1);
  });

  it("compose un fil invité sans identité personnalisée", async () => {
    const duelsSource = {
      organicFeedPage: async (viewerId: string | null) => {
        assert.equal(viewerId, null);
        return { items: [], hasMore: false };
      },
      sponsoredFeedPage: async (viewerId: string | null) => {
        assert.equal(viewerId, null);
        return { items: [], hasMore: false };
      },
    };
    const postsSource = {
      feed: async (viewerId: string | null) => {
        assert.equal(viewerId, null);
        return { items: [], nextCursor: null };
      },
    };
    const feed = new FeedService(duelsSource, postsSource, { jwtSecret: "test-feed-cursor-secret" }, {
      followingIds: async () => [],
    });

    assert.deepEqual(await feed.page(null), {
      items: [],
      nextCursor: null,
      remainingDuelsToVote: 0,
      verdictsAvailable: false,
    });
  });

  it("transmet le classement personnalisé et les rappels du serveur", async () => {
    let duelForYou = false;
    let postForYou = false;
    const createdAt = new Date("2026-11-05T12:00:00Z");
    const suggestedCreator = {
      id: uuid(23),
      name: "Nova",
      followers: 42,
      avatarUrl: null,
    };
    const feed = new FeedService(
      {
        organicFeedPage: async (_viewerId, _cursor, _limit, _followedIds, forYou) => {
          duelForYou = forYou === true;
          return {
            items: [{
              id: uuid(20),
              createdAt,
              sponsorBrandName: null,
              feedRank: 1,
              rankingScore: 4,
            }],
            hasMore: false,
          };
        },
        sponsoredFeedPage: async () => ({ items: [], hasMore: false }),
        feedStatus: async () => ({
          remainingDuelsToVote: 2,
          verdictsAvailable: false,
        }),
      },
      {
        feed: async (
          _viewerId,
          _cursor,
          _limit,
          _ownerId,
          _followedOnly,
          _trending,
          forYou,
        ) => {
          postForYou = forYou === true;
          return {
            items: [{
              id: uuid(21),
              createdAt,
              feedRank: 0,
              rankingScore: 0,
            }],
            nextCursor: null,
          };
        },
      },
      { jwtSecret: "test-feed-cursor-secret" },
      {
        followingIds: async () => [],
        trendingCreators: async () => [suggestedCreator],
      },
      { now: () => createdAt },
    );

    const page = await feed.page(uuid(22));

    assert.equal(duelForYou, true);
    assert.equal(postForYou, true);
    assert.deepEqual(page.items.map(({ id }) => id), [uuid(21), uuid(20)]);
    assert.equal(page.remainingDuelsToVote, 2);
    assert.equal(page.verdictsAvailable, false);
    assert.deepEqual(page.suggestedCreators, [suggestedCreator]);
  });

  it("respecte la fréquence des sponsors sur 200 contenus et conserve l’ordre sans doublons", () => {
    let organic = Array.from({ length: 200 }, (_, index) =>
      candidate(`duel-${index}`, "duels", "duel", index),
    );
    let sponsors = Array.from({ length: 40 }, (_, index) =>
      candidate(`sponsor-${index}`, "sponsors", "duel", index, true),
    );
    let state: FeedComposerState = { organicSinceLastSponsor: 0, hasEmittedAny: false };
    const output: FeedCandidate<number>[] = [];

    while (organic.length > 0) {
      const page = composeFeed(organic, sponsors, state, 10);
      assert.ok(page.items.length > 0);
      output.push(...page.items);
      state = page.state;
      const emittedIds = new Set(page.items.map(({ id }) => id));
      organic = organic.filter(({ id }) => !emittedIds.has(id));
      sponsors = sponsors.filter(({ id }) => !emittedIds.has(id));
    }

    const keys = output.map(({ source, id }) => `${source}:${id}`);
    assert.equal(new Set(keys).size, keys.length);
    assert.equal(output.filter(({ source }) => source === "duels").length, 200);
    assert.equal(output[0]?.sponsored, false);
    for (let index = 0; index + 5 < output.length; index += 1) {
      assert.ok(output.slice(index, index + 6).filter(({ sponsored }) => sponsored).length <= 1);
    }
    for (let index = 0; index < output.length; index += 1) {
      if (!output[index]?.sponsored) continue;
      assert.notEqual(output[index - 1]?.type, "live");
      assert.notEqual(output[index - 1]?.type, "ceremony");
      assert.notEqual(output[index + 1]?.type, "live");
      assert.notEqual(output[index + 1]?.type, "ceremony");
    }
  });

  it("ne place pas de sponsor en premier ni à côté d’un direct ou d’une cérémonie", () => {
    const organic = [
      candidate("d1", "duels", "duel", 1),
      candidate("d2", "duels", "duel", 2),
      candidate("d3", "duels", "duel", 3),
      candidate("d4", "duels", "duel", 4),
      candidate("live", "duels", "live", 5),
      candidate("d6", "duels", "duel", 6),
      candidate("d7", "duels", "duel", 7),
      candidate("d8", "duels", "duel", 8),
      candidate("d9", "duels", "duel", 9),
      candidate("ceremony", "duels", "ceremony", 10),
      candidate("d11", "duels", "duel", 11),
    ];
    const sponsors = [candidate("s1", "sponsors", "duel", 1, true)];
    const result = composeFeed(organic, sponsors, { organicSinceLastSponsor: 0, hasEmittedAny: false }, 20);
    assert.equal(result.items[0]?.sponsored, false);
    for (const [index, item] of result.items.entries()) {
      if (item.sponsored) {
        assert.notEqual(result.items[index - 1]?.type, "live");
        assert.notEqual(result.items[index - 1]?.type, "ceremony");
        assert.notEqual(result.items[index + 1]?.type, "live");
        assert.notEqual(result.items[index + 1]?.type, "ceremony");
      }
    }
  });

  it("garde un instantané entre les pages quand un nouvel élément est inséré", async () => {
    const duels = Array.from({ length: 20 }, (_, index) => ({
      id: uuid(index + 1),
      createdAt: new Date(Date.now() - 10_000 - index * 1_000),
      sponsorBrandName: null,
    }));
    const posts = Array.from({ length: 20 }, (_, index) => ({
      id: uuid(index + 101),
      createdAt: new Date(Date.now() - 100_000 - index * 1_000),
    }));
    let newlyInsertedPost: (typeof posts)[number] | null = null;
    const duelsSource = {
      organicFeedPage: async (_viewerId: string, cursor: string | undefined, limit: number) => {
        const key = cursor ? decodeDuelCursor(cursor) : null;
        const eligible = afterCursor(duels, key);
        return { items: eligible.slice(0, limit), hasMore: eligible.length > limit };
      },
      sponsoredFeedPage: async () => ({ items: [], hasMore: false }),
    };
    const postsSource = {
      feed: async (_viewerId: string, cursor: string | undefined, limit: number) => {
        const key = cursor ? decodeContentCursor(cursor) : null;
        const available = newlyInsertedPost ? [...posts, newlyInsertedPost] : posts;
        const eligible = afterCursor(available, key);
        const items = eligible.slice(0, limit);
        const last = items.at(-1);
        return {
          items,
          nextCursor: eligible.length > limit && last
            ? encodeContentCursor({ createdAt: last.createdAt, id: last.id })
            : null,
        };
      },
    };
    const feed = new FeedService(duelsSource, postsSource, { jwtSecret: "test-feed-cursor-secret" }, {
      followingIds: async () => [],
    });
    const seen: string[] = [];
    let cursor: string | undefined;
    let pages = 0;
    while (pages < 10) {
      const page = await feed.page("viewer", cursor, 10);
      seen.push(...page.items.map(({ id, type }) => `${type}:${id}`));
      pages += 1;
      if (pages === 1) {
        newlyInsertedPost = {
          id: uuid(999),
          createdAt: new Date(Date.now() + 60_000),
        };
      }
      cursor = page.nextCursor ?? undefined;
      if (!cursor) break;
    }

    assert.equal(pages, 4);
    assert.equal(seen.length, 40);
    assert.equal(new Set(seen).size, seen.length);
    assert.ok(!seen.some((key) => key.endsWith(uuid(999))));
  });
});

function candidate(
  id: string,
  source: FeedCandidate<number>["source"],
  type: FeedCandidate<number>["type"],
  index: number,
  sponsored = false,
): FeedCandidate<number> {
  return {
    id,
    createdAt: new Date(1_000_000 - index * 1_000),
    source,
    type,
    content: index,
    sponsored,
    sponsorBrandName: sponsored ? "Marque" : null,
  };
}

function afterCursor<T extends { id: string; createdAt: Date }>(
  items: T[],
  cursor: { id: string; createdAt: Date } | null,
): T[] {
  return items
    .filter((item) =>
      !cursor ||
      item.createdAt < cursor.createdAt ||
      (item.createdAt.getTime() === cursor.createdAt.getTime() && item.id < cursor.id),
    )
    .sort((left, right) =>
      right.createdAt.getTime() - left.createdAt.getTime() ||
      (left.id === right.id ? 0 : left.id > right.id ? -1 : 1),
    );
}

function uuid(value: number): string {
  return `00000000-0000-4000-8000-${value.toString(16).padStart(12, "0")}`;
}
