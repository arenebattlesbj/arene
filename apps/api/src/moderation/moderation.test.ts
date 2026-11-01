import assert from "node:assert/strict";
import { test } from "node:test";
import {
  isModerationDecision,
  isReportCategory,
  isReportTargetType,
} from "./moderation.ts";

test("les catégories et cibles de signalement sont limitées aux choix validés", () => {
  assert.equal(isReportCategory("hate_discrimination"), true);
  assert.equal(isReportCategory("other"), true);
  assert.equal(isReportCategory("threats"), false);
  assert.equal(isReportTargetType("account"), true);
  assert.equal(isReportTargetType("live"), false);
});

test("les décisions disponibles correspondent aux mesures autorisées", () => {
  assert.equal(isModerationDecision("suspend_7_days"), true);
  assert.equal(isModerationDecision("ban_permanently"), false);
});
