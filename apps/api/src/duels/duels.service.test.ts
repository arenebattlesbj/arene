import assert from "node:assert/strict";
import { test } from "node:test";
import { DuelsService, type CreateDuelInput } from "./duels.service.ts";
import {
  DuelsRepository,
  type DuelRecord,
  type NewDuelRecord,
} from "./duels.repository.ts";
import { MediaService } from "../media/media.service.ts";
import { ProfilesService } from "../profiles/profiles.service.ts";
import { ChallengesService } from "../challenges/challenges.service.ts";
import { BlocksService } from "../moderation/blocks.service.ts";

test("la création d'un duel conserve l'identité des camps après une modification de profil", async () => {
  const creatorAId = "creator-a";
  const creatorBId = "creator-b";
  const profiles = new Map([
    [
      creatorAId,
      {
        name: "Awa",
        verified: true,
        campName: "Les Éclairs",
        campColorId: "violet",
      },
    ],
    [
      creatorBId,
      {
        name: "Malik",
        verified: true,
        campName: "Les Requins",
        campColorId: "lagoon",
      },
    ],
  ]);
  let savedDuel: NewDuelRecord | null = null;
  const repository = {
    async launchedBy() {
      return { name: "Arène", isArene: true };
    },
    async create(input: NewDuelRecord) {
      savedDuel = { ...input };
    },
    async find(id: string): Promise<DuelRecord | null> {
      if (!savedDuel || savedDuel.id !== id) return null;
      return {
        id: savedDuel.id,
        question: savedDuel.question,
        category: savedDuel.category,
        opensAt: savedDuel.opensAt,
        closesAt: savedDuel.closesAt,
        verdictAt: savedDuel.verdictAt,
        createdAt: new Date("2026-11-01T18:00:00Z"),
        candidates: [
          {
            id: "candidate-a",
            name: "Awa",
            side: "A",
            mediaId: savedDuel.mediaAId,
            campName: savedDuel.creatorACampName,
            campColorId: savedDuel.creatorACampColorId,
          },
          {
            id: "candidate-b",
            name: "Malik",
            side: "B",
            mediaId: savedDuel.mediaBId,
            campName: savedDuel.creatorBCampName,
            campColorId: savedDuel.creatorBCampColorId,
          },
        ],
        voterCount: 0,
        voteCandidateId: null,
        votesA: 0,
        votesB: 0,
        pronosticCandidateId: null,
        sponsorBrandName: null,
      };
    },
  };
  const media = {
    async requireApprovedOwned() {},
    async approvedVariants() {
      return [];
    },
  };
  const service = new DuelsService(
    repository as unknown as DuelsRepository,
    media as unknown as MediaService,
    {
      async getProfile(creatorId: string) {
        const profile = profiles.get(creatorId);
        assert.ok(profile);
        return profile;
      },
    } as unknown as ProfilesService,
    {} as ChallengesService,
    {} as BlocksService,
    { now: () => new Date("2026-11-01T18:00:00Z") },
  );
  const input: CreateDuelInput = {
    question: "Qui va gagner ?",
    category: "Danse",
    creatorAId,
    mediaAId: "media-a",
    creatorBId,
    mediaBId: "media-b",
    opensAt: "2026-11-02T09:00:00Z",
    votingClosesAt: "2026-11-02T19:55:00Z",
  };

  const created = await service.create("organizer", input);
  profiles.set(creatorAId, {
    name: "Awa",
    verified: true,
    campName: "Nouveau camp",
    campColorId: "jade",
  });
  const archived = await service.get(created.id, null);

  assert.deepEqual(
    archived.candidates.map(({ campName, campColorId }) => ({
      campName,
      campColorId,
    })),
    [
      { campName: "Les Éclairs", campColorId: "violet" },
      { campName: "Les Requins", campColorId: "lagoon" },
    ],
  );
});

test("l’état du fil annonce les votes ouverts puis les verdicts après 21 h au Bénin", async () => {
  const days: string[] = [];
  let now = new Date("2026-11-05T19:54:00Z");
  const service = new DuelsService(
    {
      async countUnvotedFeedDuels() {
        return 2;
      },
      async countVerdictsForDay(day: string) {
        days.push(day);
        return 1;
      },
    } as unknown as DuelsRepository,
    {} as MediaService,
    {} as ProfilesService,
    {} as ChallengesService,
    { async blockedIds() { return []; } } as unknown as BlocksService,
    { now: () => now },
  );

  assert.deepEqual(await service.feedStatus("viewer"), {
    remainingDuelsToVote: 2,
    verdictsAvailable: false,
  });

  now = new Date("2026-11-05T20:00:00Z");
  assert.deepEqual(await service.feedStatus("viewer"), {
    remainingDuelsToVote: 0,
    verdictsAvailable: true,
  });
  assert.deepEqual(days, ["2026-11-05"]);
});
