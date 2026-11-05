import assert from "node:assert/strict";
import { test } from "node:test";
import { decodeSearchCursor, encodeSearchCursor, normalizeSearchQuery } from "./search.ts";

test("la recherche normalise les accents et les majuscules", () => {
  assert.equal(normalizeSearchQuery("  ÉLÉPHANT  "), "elephant");
  assert.equal(normalizeSearchQuery("Nova"), "nova");
});

test("le curseur de recherche conserve l’ordre et rejette les formes invalides", () => {
  const cursor = {
    createdAt: new Date("2026-11-05T12:00:00.000Z"),
    id: "8a92dd12-330e-4456-8a31-997c9754e948",
    type: "posts" as const,
  };
  assert.deepEqual(decodeSearchCursor(encodeSearchCursor(cursor)), cursor);
  assert.equal(decodeSearchCursor("not-a-cursor"), null);
});
