import assert from "node:assert/strict";
import { describe, it } from "node:test";
import {
  createDuelSchedule,
  decodeDuelCursor,
  encodeDuelCursor,
  isDuelVoteOpen,
  isEligibleToVote,
  isVerdictHourReached,
  validSponsorCampaign,
  validDuelContent,
  resolveDuelCampColors,
} from "./duels.ts";

describe("règles des duels quotidiens", () => {
  it("valide le contenu et refuse les questions hors limites", () => {
    assert.equal(validDuelContent("Qui a gagné ?", "Danse"), true);
    assert.equal(validDuelContent("   ", "Danse"), false);
    assert.equal(validDuelContent("x".repeat(201), "Danse"), false);
    assert.equal(validDuelContent("Question", " "), false);
  });

  it("sépare les couleurs de deux créateurs qui ont choisi la même", () => {
    assert.deepEqual(resolveDuelCampColors("lagoon", "lagoon", true), ["lagoon", "electric_blue"]);
    assert.deepEqual(resolveDuelCampColors("lagoon", "lagoon", false), ["electric_blue", "lagoon"]);
    assert.deepEqual(resolveDuelCampColors("rose", "citron", true), ["rose", "citron"]);
  });

  it("calcule le verdict à 21 h au Bénin et rejette une fermeture après 20 h 55", () => {
    const schedule = createDuelSchedule(
      new Date("2026-10-30T09:00:00.000Z"),
      new Date("2026-10-30T19:55:00.000Z"),
    );
    assert.ok(schedule);
    assert.equal(schedule.verdictAt.toISOString(), "2026-10-30T20:00:00.000Z");
    assert.equal(
      createDuelSchedule(new Date("2026-10-30T09:00:00Z"), new Date("2026-10-30T19:56:00Z")),
      null,
    );
  });

  it("n’autorise les notifications du soir qu’à partir de 21 h au Bénin", () => {
    assert.equal(isVerdictHourReached(new Date("2026-10-30T19:59:59.999Z")), false);
    assert.equal(isVerdictHourReached(new Date("2026-10-30T20:00:00.000Z")), true);
  });

  it("exige un seul jour civil béninois pour une fenêtre de vote", () => {
    assert.equal(
      createDuelSchedule(new Date("2026-10-30T22:00:00Z"), new Date("2026-10-30T23:00:00Z")),
      null,
    );
  });

  it("ferme la fenêtre exactement à l’heure configurée", () => {
    const schedule = createDuelSchedule(
      new Date("2026-10-30T09:00:00Z"),
      new Date("2026-10-30T19:55:00Z"),
    )!;
    assert.equal(isDuelVoteOpen(schedule, new Date("2026-10-30T09:00:00Z")), true);
    assert.equal(isDuelVoteOpen(schedule, new Date("2026-10-30T19:55:00Z")), false);
  });

  it("requiert un compte vérifié dès sa première minute", () => {
    assert.equal(isEligibleToVote(true), true);
    assert.equal(isEligibleToVote(false), false);
  });

  it("encode et valide le curseur de fil sans perdre le rythme des sponsors", () => {
    const cursor = { createdAt: new Date("2026-10-30T12:00:00Z"), id: "3daac083-268c-4c12-8d16-0b2e335e895b" };
    const encoded = encodeDuelCursor(cursor, 4);
    assert.deepEqual(decodeDuelCursor(encoded), { ...cursor, itemsSinceLastSponsor: 4 });
    assert.equal(decodeDuelCursor("invalid"), null);
  });

  it("conserve le rang du fil personnalisé dans le curseur", () => {
    const cursor = {
      createdAt: new Date("2026-10-30T12:00:00Z"),
      id: "3daac083-268c-4c12-8d16-0b2e335e895b",
      feedRank: 1,
      feedScore: 42,
    };

    assert.deepEqual(decodeDuelCursor(encodeDuelCursor(cursor)), {
      ...cursor,
      itemsSinceLastSponsor: 0,
    });
  });

  it("valide les périodes de campagnes et réserve l’état actif à la période réelle", () => {
    const now = new Date("2026-10-30T12:00:00Z");
    const startsAt = new Date("2026-10-30T11:00:00Z");
    const endsAt = new Date("2026-10-30T13:00:00Z");
    assert.equal(validSponsorCampaign("Marque", startsAt, endsAt, "planned", now), true);
    assert.equal(validSponsorCampaign("Marque", startsAt, endsAt, "active", now), true);
    assert.equal(validSponsorCampaign(" ", startsAt, endsAt, "planned", now), false);
    assert.equal(validSponsorCampaign("Marque", endsAt, startsAt, "planned", now), false);
    assert.equal(validSponsorCampaign("Marque", new Date("2026-10-30T13:00:00Z"), endsAt, "active", now), false);
    assert.equal(validSponsorCampaign("Marque", startsAt, now, "planned", now), false);
  });
});
