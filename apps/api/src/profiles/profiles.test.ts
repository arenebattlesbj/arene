import assert from "node:assert/strict";
import { test } from "node:test";
import {
  decodeProfileCursor,
  encodeProfileCursor,
  isValidCampColorId,
  isValidCampName,
  isValidProfileCategory,
  isValidProfilePresentation,
} from "./profiles.ts";

test("le curseur de profil est réversible et rejette les valeurs mal formées", () => {
  const cursor = { createdAt: new Date("2026-10-30T12:00:00.000Z"), userId: "123e4567-e89b-12d3-a456-426614174000" };
  assert.deepEqual(decodeProfileCursor(encodeProfileCursor(cursor)), cursor);
  assert.equal(decodeProfileCursor("not-a-cursor"), null);
});

test("la catégorie et la présentation respectent leurs limites de longueur", () => {
  assert.equal(isValidProfileCategory("Mode"), true);
  assert.equal(isValidProfileCategory(" ".repeat(81)), false);
  assert.equal(isValidProfilePresentation("La mode est une expression de soi."), true);
  assert.equal(isValidProfilePresentation(" ".repeat(501)), false);
});

test("les identités de camp respectent la longueur et la palette autorisée", () => {
  assert.equal(isValidCampName("Les Éclairs"), true);
  assert.equal(isValidCampName(" ".repeat(31)), false);
  assert.equal(isValidCampName("Team Bénin"), false);
  assert.equal(isValidCampName("Les Admins"), false);
  assert.equal(isValidCampColorId("lagoon"), true);
  assert.equal(isValidCampColorId("jade"), false);
  assert.equal(isValidCampColorId("coral"), false);
  assert.equal(isValidCampColorId("#FFFFFF"), false);
});
