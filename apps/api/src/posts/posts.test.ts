import assert from "node:assert/strict";
import { test } from "node:test";
import {
  MAX_POST_MEDIA,
  MAX_POST_TEXT_LENGTH,
  STORY_REACTIONS,
  decodeContentCursor,
  encodeContentCursor,
  isContentVisible,
  isValidPostContent,
  isValidStoryReaction,
  isValidVisibility,
} from "./posts.ts";
import { contientMotInterdit } from "./mots-interdits.ts";

test("une publication exige du texte ou un média et respecte les limites", () => {
  assert.equal(isValidPostContent(null, []), false);
  assert.equal(isValidPostContent(" ", []), false);
  assert.equal(isValidPostContent("texte", []), true);
  assert.equal(isValidPostContent(null, ["media-id"]), true);
  assert.equal(isValidPostContent("x".repeat(MAX_POST_TEXT_LENGTH + 1), []), false);
  assert.equal(isValidPostContent(null, Array.from({ length: MAX_POST_MEDIA + 1 }, (_, index) => String(index))), false);
  assert.equal(isValidPostContent(null, ["same", "same"]), false);
});

test("les visibilités et les réactions sont limitées aux options du MVP", () => {
  assert.equal(isValidVisibility("public"), true);
  assert.equal(isValidVisibility("followers"), true);
  assert.equal(isValidVisibility("tribe"), false);
  assert.ok(STORY_REACTIONS.every(isValidStoryReaction));
  assert.equal(isValidStoryReaction("message libre"), false);
});

test("une publication n’est visible qu’après validation et selon son audience", () => {
  assert.equal(isContentVisible("pending_moderation", "public", true), false);
  assert.equal(isContentVisible("published", "public", false), true);
  assert.equal(isContentVisible("published", "followers", false), false);
  assert.equal(isContentVisible("published", "followers", true), true);
  assert.equal(isContentVisible("withdrawn", "public", true), false);
});

test("le curseur de contenu se décode de façon réversible et rejette les valeurs invalides", () => {
  const cursor = { createdAt: new Date("2026-10-30T12:00:00.000Z"), id: "123e4567-e89b-12d3-a456-426614174000" };
  assert.deepEqual(decodeContentCursor(encodeContentCursor(cursor)), cursor);
  assert.equal(decodeContentCursor("invalide"), null);
});

test("le curseur de fil conserve le rang et le score personnalisés", () => {
  const cursor = {
    createdAt: new Date("2026-10-30T12:00:00.000Z"),
    id: "123e4567-e89b-12d3-a456-426614174000",
    feedRank: 0,
    feedScore: 17,
  };

  assert.deepEqual(decodeContentCursor(encodeContentCursor(cursor)), cursor);
});

test("le filtre des commentaires ignore la casse et les accents, sans sous-chaînes", () => {
  assert.equal(contientMotInterdit("Tu es un CRÉTIN."), true);
  assert.equal(contientMotInterdit("Sale NOIR !"), true);
  assert.equal(contientMotInterdit("Retourne dans ton pays"), true);
  assert.equal(contientMotInterdit("Ce concombre est bon."), false);
  assert.equal(contientMotInterdit("J’aime beaucoup cette danse."), false);
});
