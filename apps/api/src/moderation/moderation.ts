export const REPORT_CATEGORIES = [
  "harassment",
  "hate_discrimination",
  "violence_danger",
  "sexual_content",
  "spam_scam",
  "impersonation",
  "intellectual_property",
  "other",
] as const;

export type ReportCategory = (typeof REPORT_CATEGORIES)[number];
export type ReportTargetType = "account" | "post" | "story" | "comment" | "duel" | "challenge";
export type ModerationDecision = "dismiss" | "hide" | "restore" | "suspend_7_days";

export function isReportCategory(value: string): value is ReportCategory {
  return REPORT_CATEGORIES.includes(value as ReportCategory);
}

export function isReportTargetType(value: string): value is ReportTargetType {
  return ["account", "post", "story", "comment", "duel", "challenge"].includes(value);
}

export function isModerationDecision(value: string): value is ModerationDecision {
  return ["dismiss", "hide", "restore", "suspend_7_days"].includes(value);
}
