import { createHash } from "node:crypto";

export type GloryFamily = "creator" | "voter" | "tribe";
export type GloryAwardKind = "badge" | "trophy" | "title";

export interface BadgeDefinition {
  code: string;
  name: string;
  family: GloryFamily;
  condition: string;
}

export const BADGES: readonly BadgeDefinition[] = [
  { code: "creator-first-victory", name: "Première victoire", family: "creator", condition: "Remporte ton premier duel." },
  { code: "creator-comeback", name: "Remontée", family: "creator", condition: "Remporte un duel après avoir été mené." },
  { code: "creator-unbeaten", name: "Invaincu", family: "creator", condition: "Gagne cinq duels consécutifs." },
  { code: "voter-decisive-voice", name: "Voix décisive", family: "voter", condition: "Ta voix est décisive dans un duel." },
  { code: "voter-streak", name: "Série", family: "voter", condition: "Vote pendant sept jours de suite." },
  { code: "voter-oracle", name: "Oracle", family: "voter", condition: "Réussis dix pronostics consécutifs." },
  { code: "tribe-loudest-cry", name: "Plus grand cri", family: "tribe", condition: "Fais partie de la tribu au plus grand cri." },
  { code: "tribe-champion", name: "Tribu championne", family: "tribe", condition: "Fais partie de la tribu championne de saison." },
  { code: "tribe-loyal", name: "Fidèle", family: "tribe", condition: "Soutiens ta tribu pendant une saison entière." },
];

export const TROPHIES = [
  { code: "battle-winner", name: "Vainqueur de bataille", family: "creator" },
  { code: "supporters-cup", name: "Coupe des supporters", family: "creator" },
  { code: "season-champion", name: "Champion de saison", family: "creator" },
] as const;

export const TITLES = [
  { code: "battle-oracle", name: "Oracle des batailles", family: "voter" },
  { code: "voice-of-the-people", name: "Voix du peuple", family: "voter" },
  { code: "season-champion-title", name: "Champion de saison", family: "creator" },
] as const;

export interface JuryCandidate {
  userId: string;
  flair: number;
}

export interface DailyStreakResult {
  streakDays: number;
  freezesToConsume: number;
}

export function beninActivityDay(date: Date): string {
  const parts = new Intl.DateTimeFormat("en-CA", {
    timeZone: "Africa/Porto-Novo",
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
  }).formatToParts(date);
  const part = (type: Intl.DateTimeFormatPartTypes) => parts.find((value) => value.type === type)?.value ?? "";
  return `${part("year")}-${part("month")}-${part("day")}`;
}

export function flairDeltaForPrediction(correct: boolean): number {
  return correct ? 10 : 0;
}

export function nextDailyStreak(
  currentStreak: number,
  lastActivityDay: string | null,
  activityDay: string,
  availableFreezes: number,
): DailyStreakResult {
  const currentDate = parseDay(activityDay);
  if (!currentDate || !Number.isSafeInteger(currentStreak) || currentStreak < 0 ||
      !Number.isSafeInteger(availableFreezes) || availableFreezes < 0) {
    throw new RangeError("Les données de série ou de gel sont invalides.");
  }
  if (!lastActivityDay) return { streakDays: 1, freezesToConsume: 0 };

  const lastDate = parseDay(lastActivityDay);
  if (!lastDate) throw new RangeError("La dernière journée d’activité est invalide.");
  const dayGap = Math.round((currentDate.getTime() - lastDate.getTime()) / DAY_MS);
  if (dayGap <= 0) return { streakDays: currentStreak, freezesToConsume: 0 };
  if (dayGap === 1) return { streakDays: currentStreak + 1, freezesToConsume: 0 };

  const missedDays = dayGap - 1;
  if (missedDays <= availableFreezes) {
    return { streakDays: currentStreak + 1, freezesToConsume: missedDays };
  }
  return { streakDays: 1, freezesToConsume: 0 };
}

export function nextPredictionStreak(currentStreak: number, correct: boolean): number {
  return correct ? currentStreak + 1 : 0;
}

export function topJuryCandidates(candidates: readonly JuryCandidate[], limit = 100): JuryCandidate[] {
  if (!Number.isSafeInteger(limit) || limit < 1) throw new RangeError("La taille du vivier est invalide.");
  const sorted = [...candidates]
    .filter((candidate) => Number.isSafeInteger(candidate.flair) && candidate.flair >= 0)
    .sort((left, right) => right.flair - left.flair || left.userId.localeCompare(right.userId));
  if (sorted.length <= limit) return sorted;
  const cutoff = sorted[limit - 1]!.flair;
  let end = limit;
  while (end < sorted.length && sorted[end]!.flair === cutoff) end += 1;
  return sorted.slice(0, end);
}

export function candidateSnapshotHash(candidates: readonly JuryCandidate[]): string {
  const serialized = [...candidates]
    .sort((left, right) => right.flair - left.flair || left.userId.localeCompare(right.userId))
    .map((candidate) => `${candidate.userId}:${candidate.flair}`)
    .join("\n");
  return createHash("sha256").update(serialized).digest("hex");
}

const DAY_MS = 24 * 60 * 60 * 1000;

function parseDay(value: string): Date | null {
  if (!/^\d{4}-\d{2}-\d{2}$/u.test(value)) return null;
  const date = new Date(`${value}T00:00:00.000Z`);
  if (!Number.isFinite(date.getTime())) return null;
  return date.toISOString().slice(0, 10) === value ? date : null;
}
