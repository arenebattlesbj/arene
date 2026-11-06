import assert from "node:assert/strict";
import test from "node:test";
import { ConflictException, ForbiddenException, NotFoundException } from "@nestjs/common";
import { ChallengesRepository } from "./challenges.repository.ts";
import { ChallengesService } from "./challenges.service.ts";
import { GloryService } from "../glory/glory.service.ts";
import { MediaService } from "../media/media.service.ts";
import { PostsService } from "../posts/posts.service.ts";
import {
  advanceDailyQuestProgress,
  challengeSubmissionEndsAt,
  challengeSubmissionIsOpen,
  challengeVoteIsOpen,
  challengeVotingStartsAt,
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

test("le défi flash passe de la participation au vote après dix minutes", () => {
  const challenge = {
    kind: "flash" as const,
    startsAt: new Date("2026-11-05T12:00:00.000Z"),
    endsAt: new Date("2026-11-05T20:00:00.000Z"),
  };
  const voteStartsAt = new Date("2026-11-05T12:10:00.000Z");
  assert.equal(challengeSubmissionEndsAt(challenge).getTime(), voteStartsAt.getTime());
  assert.equal(challengeVotingStartsAt(challenge).getTime(), voteStartsAt.getTime());
  assert.equal(
    challengeSubmissionIsOpen(challenge, new Date("2026-11-05T12:09:59.999Z")),
    true,
  );
  assert.equal(challengeSubmissionIsOpen(challenge, voteStartsAt), false);
  assert.equal(challengeVoteIsOpen(challenge, new Date("2026-11-05T12:09:59.999Z")), false);
  assert.equal(challengeVoteIsOpen(challenge, voteStartsAt), true);
  assert.equal(challengeVoteIsOpen(challenge, challenge.endsAt), false);
});

test("le rendez-vous photo ouvre le vote à 18 h au Bénin le dimanche", () => {
  const challenge = {
    kind: "sunday_photo" as const,
    startsAt: new Date("2026-11-08T08:00:00.000Z"),
    endsAt: new Date("2026-11-08T20:00:00.000Z"),
  };
  const voteStartsAt = new Date("2026-11-08T17:00:00.000Z");
  assert.equal(challengeVotingStartsAt(challenge).getTime(), voteStartsAt.getTime());
  assert.equal(challengeSubmissionIsOpen(challenge, new Date("2026-11-08T16:59:59.999Z")), true);
  assert.equal(challengeSubmissionIsOpen(challenge, voteStartsAt), false);
  assert.equal(challengeVoteIsOpen(challenge, voteStartsAt), true);
  assert.throws(
    () => challengeVotingStartsAt({ ...challenge, endsAt: new Date("2026-11-09T20:00:00.000Z") }),
    /dimanche/u,
  );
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
    challengeParticipants: async () => [],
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
    { notify: async () => undefined } as never,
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
    { notify: async () => undefined } as never,
    { now: () => now },
  );
  assert.deepEqual(await results.challengeWinners("challenge", "viewer"), []);
});

test("le vote public d’un défi est gratuit, unique et interdit sur sa propre réponse", async () => {
  const now = new Date("2026-11-05T12:11:00.000Z");
  let submissionOwner = "author";
  let voteResult: "recorded" | "same" | "different" = "recorded";
  let voteWrites = 0;
  const repository = {
    communityChallenge: async () => ({
      id: "challenge",
      kind: "flash",
      title: "Défi",
      theme: "Improvisation",
      startsAt: new Date("2026-11-05T12:00:00.000Z"),
      endsAt: new Date("2026-11-05T13:00:00.000Z"),
      status: "open",
    }),
    submission: async () => ({
      id: "submission",
      userId: submissionOwner,
      postId: "post",
    }),
    voteOnSubmission: async () => {
      voteWrites += 1;
      return voteResult;
    },
  } as unknown as ChallengesRepository;
  const posts = {
    getPost: async () => ({ id: "post" }),
  } as unknown as PostsService;
  const service = new ChallengesService(
    repository,
    {} as GloryService,
    {} as MediaService,
    posts,
    { notify: async () => undefined } as never,
    { now: () => now },
  );

  await assert.rejects(
    service.voteChallengeEntry("challenge", "submission", "viewer", false),
    ForbiddenException,
  );
  submissionOwner = "viewer";
  await assert.rejects(
    service.voteChallengeEntry("challenge", "submission", "viewer", true),
    ConflictException,
  );
  assert.equal(voteWrites, 0);

  submissionOwner = "author";
  assert.deepEqual(
    await service.voteChallengeEntry("challenge", "submission", "viewer", true),
    { recorded: true },
  );
  voteResult = "same";
  assert.deepEqual(
    await service.voteChallengeEntry("challenge", "submission", "viewer", true),
    { recorded: false },
  );
  voteResult = "different";
  await assert.rejects(
    service.voteChallengeEntry("challenge", "submission", "viewer", true),
    ConflictException,
  );
  assert.equal(voteWrites, 3);
});
