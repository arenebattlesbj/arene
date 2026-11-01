import assert from "node:assert/strict";
import test from "node:test";
import { NotFoundException } from "@nestjs/common";
import { ChallengesRepository } from "./challenges.repository.ts";
import { ChallengesService } from "./challenges.service.ts";
import { GloryService } from "../glory/glory.service.ts";
import { MediaService } from "../media/media.service.ts";
import { PostsService } from "../posts/posts.service.ts";
import {
  advanceDailyQuestProgress,
  completedDailyQuestCount,
  mayJoinWeeklyCamp,
  rankFlashEntries,
} from "./challenges.ts";

test("les quêtes quotidiennes plafonnent leur progression et signalent une seule complétion", () => {
  assert.deepEqual(advanceDailyQuestProgress("vote", 2), { progress: 3, completedNow: true });
  assert.deepEqual(advanceDailyQuestProgress("vote", 3), { progress: 3, completedNow: false });
  assert.equal(completedDailyQuestCount({ vote: 3, prediction: 2, share_open: 1 }), 3);
  assert.equal(completedDailyQuestCount({ vote: 3, prediction: 1, share_open: 1 }), 2);
});

test("le classement des réponses flash privilégie les votes puis l’ancienneté", () => {
  const entries = [
    { id: "c", votes: 4, submittedAt: new Date("2026-01-03T00:00:00Z") },
    { id: "b", votes: 5, submittedAt: new Date("2026-01-02T00:00:00Z") },
    { id: "a", votes: 5, submittedAt: new Date("2026-01-01T00:00:00Z") },
    { id: "d", votes: 1, submittedAt: new Date("2026-01-01T00:00:00Z") },
  ];
  assert.deepEqual(rankFlashEntries(entries).map((entry) => entry.id), ["a", "b", "c"]);
});

test("un membre ne peut changer de camp qu’à la semaine suivante", () => {
  const startsAt = new Date("2026-01-05T00:00:00Z");
  const endsAt = new Date("2026-01-12T00:00:00Z");
  assert.equal(mayJoinWeeklyCamp(startsAt, endsAt, new Date("2026-01-06T00:00:00Z"), null, "A"), true);
  assert.equal(mayJoinWeeklyCamp(startsAt, endsAt, new Date("2026-01-06T00:00:00Z"), "A", "B"), false);
  assert.equal(mayJoinWeeklyCamp(startsAt, endsAt, endsAt, "A", "B"), false);
});

test("les réponses de défi restent soumises à la modération des publications", async () => {
  const now = new Date("2026-10-30T12:00:00.000Z");
  let postCreated = false;
  const repository = {
    communityChallenge: async () => ({
      id: "challenge",
      kind: "flash",
      title: "Défi",
      theme: "Improvisation",
      startsAt: new Date(now.getTime() - 60_000),
      endsAt: new Date(now.getTime() + 60_000),
      status: "open",
    }),
    addSubmission: async () => ({ id: "submission", inserted: true }),
    challengeEntries: async () => [
      { id: "submission", userId: "author", postId: "post", votes: 5, submittedAt: now },
    ],
  } as unknown as ChallengesRepository;
  const media = {
    approvedVariants: async () => [{ mediaId: "media", mediaType: "video" }],
  } as unknown as MediaService;
  const posts = {
    createPost: async () => {
      postCreated = true;
      return { id: "post", status: "pending_moderation" };
    },
    getPost: async () => {
      throw new NotFoundException("Publication non approuvée.");
    },
  } as unknown as PostsService;
  const service = new ChallengesService(
    repository,
    {} as GloryService,
    media,
    posts,
    { now: () => now },
  );

  const submission = await service.submitChallenge("challenge", "author", {
    body: null,
    mediaIds: ["media"],
  });
  assert.equal(postCreated, true);
  assert.equal(submission.status, "pending_moderation");

  const closedRepository = {
    ...repository,
    communityChallenge: async () => ({
      id: "challenge",
      kind: "flash",
      title: "Défi",
      theme: "Improvisation",
      startsAt: new Date(now.getTime() - 60_000),
      endsAt: new Date(now.getTime() - 1),
      status: "closed",
    }),
  } as unknown as ChallengesRepository;
  const results = new ChallengesService(
    closedRepository,
    {} as GloryService,
    media,
    posts,
    { now: () => now },
  );
  assert.deepEqual(await results.challengeWinners("challenge", "viewer"), []);
});
