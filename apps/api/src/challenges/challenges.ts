export const DAILY_QUEST_GOALS = {
  vote: 3,
  prediction: 2,
  share_open: 1,
} as const;

export type DailyQuestKind = keyof typeof DAILY_QUEST_GOALS;

export interface FlashEntryVoteCount {
  id: string;
  votes: number;
  submittedAt: Date;
}

export interface ChallengeWindow {
  kind: "flash" | "sunday_photo";
  startsAt: Date;
  endsAt: Date;
}

export function challengeSubmissionEndsAt(challenge: ChallengeWindow): Date {
  if (challenge.kind === "flash") {
    return new Date(Math.min(
      challenge.startsAt.getTime() + 10 * 60_000,
      challenge.endsAt.getTime(),
    ));
  }
  return sundayVoteStartsAt(challenge.endsAt);
}

export function challengeVotingStartsAt(challenge: ChallengeWindow): Date {
  return challengeSubmissionEndsAt(challenge);
}

export function challengeVoteIsOpen(challenge: ChallengeWindow, now: Date): boolean {
  const startsAt = challengeVotingStartsAt(challenge);
  return startsAt < challenge.endsAt && now >= startsAt && now < challenge.endsAt;
}

export function challengeSubmissionIsOpen(challenge: ChallengeWindow, now: Date): boolean {
  const submissionEndsAt = challengeSubmissionEndsAt(challenge);
  return now >= challenge.startsAt && now < submissionEndsAt;
}

function sundayVoteStartsAt(endsAt: Date): Date {
  if (!Number.isFinite(endsAt.getTime())) {
    throw new RangeError("La période du défi du dimanche est invalide.");
  }
  const parts = new Intl.DateTimeFormat("en-CA", {
    timeZone: "Africa/Porto-Novo",
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
  }).formatToParts(endsAt);
  const date = Object.fromEntries(parts.map(({ type, value }) => [type, value]));
  const localDay = `${date.year}-${date.month}-${date.day}`;
  const weekday = new Date(`${localDay}T12:00:00Z`).getUTCDay();
  if (weekday !== 0) {
    throw new RangeError("Le rendez-vous photo doit se terminer un dimanche au Bénin.");
  }
  return new Date(`${localDay}T17:00:00.000Z`);
}

export function advanceDailyQuestProgress(
  kind: DailyQuestKind,
  currentProgress: number,
): { progress: number; completedNow: boolean } {
  const goal = DAILY_QUEST_GOALS[kind];
  if (!Number.isSafeInteger(currentProgress) || currentProgress < 0) {
    throw new RangeError("La progression de quête est invalide.");
  }
  if (currentProgress >= goal) return { progress: goal, completedNow: false };
  const progress = currentProgress + 1;
  return { progress, completedNow: progress === goal };
}

export function completedDailyQuestCount(progress: Readonly<Record<DailyQuestKind, number>>): number {
  return (Object.keys(DAILY_QUEST_GOALS) as DailyQuestKind[])
    .filter((kind) => progress[kind] >= DAILY_QUEST_GOALS[kind]).length;
}

export function rankFlashEntries<T extends FlashEntryVoteCount>(
  entries: readonly T[],
  limit = 3,
): T[] {
  if (!Number.isSafeInteger(limit) || limit < 1) {
    throw new RangeError("Le nombre de réponses retenues est invalide.");
  }
  if (entries.some((entry) => !Number.isSafeInteger(entry.votes) || entry.votes < 0)) {
    throw new RangeError("Le nombre de votes d’une réponse est invalide.");
  }
  return [...entries]
    .sort((left, right) =>
      right.votes - left.votes ||
      left.submittedAt.getTime() - right.submittedAt.getTime() ||
      left.id.localeCompare(right.id))
    .slice(0, limit);
}

export function mayJoinWeeklyCamp(
  startsAt: Date,
  endsAt: Date,
  now: Date,
  existingSide: "A" | "B" | null,
  requestedSide: "A" | "B",
): boolean {
  if (!Number.isFinite(startsAt.getTime()) || !Number.isFinite(endsAt.getTime()) ||
      !Number.isFinite(now.getTime()) || startsAt >= endsAt) {
    throw new RangeError("La période du camp hebdomadaire est invalide.");
  }
  if (now < startsAt || now >= endsAt) return false;
  return existingSide === null || existingSide === requestedSide;
}
