export const MAX_DUEL_QUESTION_LENGTH = 200;
export const MAX_DUEL_CATEGORY_LENGTH = 80;
export const MIN_ACCOUNT_AGE_MS = 3 * 24 * 60 * 60 * 1000;
const BENIN_VERDICT_UTC_HOUR = 20;
const LATEST_CLOSE_MINUTE = 55;
const BENIN_TIME_ZONE = "Africa/Porto-Novo";

export interface DuelSchedule {
  opensAt: Date;
  closesAt: Date;
  verdictAt: Date;
}

export interface DuelCursor {
  createdAt: Date;
  id: string;
}

export type SponsorCampaignStatus = "planned" | "active" | "paused" | "ended";

export function validDuelContent(question: string, category: string): boolean {
  return question.trim().length > 0 &&
    question.trim().length <= MAX_DUEL_QUESTION_LENGTH &&
    category.trim().length > 0 &&
    category.trim().length <= MAX_DUEL_CATEGORY_LENGTH;
}

export function createDuelSchedule(opensAt: Date, closesAt: Date): DuelSchedule | null {
  if (!Number.isFinite(opensAt.getTime()) || !Number.isFinite(closesAt.getTime()) || opensAt >= closesAt) return null;
  const openDay = beninDateParts(opensAt);
  const closeDay = beninDateParts(closesAt);
  if (openDay.year !== closeDay.year || openDay.month !== closeDay.month || openDay.day !== closeDay.day) return null;
  if (closeDay.hour > 20 || (closeDay.hour === 20 && closeDay.minute > LATEST_CLOSE_MINUTE)) return null;

  const verdictAt = new Date(Date.UTC(closeDay.year, closeDay.month - 1, closeDay.day, BENIN_VERDICT_UTC_HOUR));
  if (closesAt.getTime() > verdictAt.getTime() - 5 * 60_000) return null;
  return { opensAt, closesAt, verdictAt };
}

export function isEligibleToVote(accountVerified: boolean, accountCreatedAt: Date, now: Date): boolean {
  return accountVerified &&
    Number.isFinite(accountCreatedAt.getTime()) &&
    now.getTime() - accountCreatedAt.getTime() >= MIN_ACCOUNT_AGE_MS;
}

export function isDuelVoteOpen(schedule: DuelSchedule, now: Date): boolean {
  return now >= schedule.opensAt && now < schedule.closesAt;
}

export function validSponsorCampaign(
  brandName: string,
  startsAt: Date,
  endsAt: Date,
  status: SponsorCampaignStatus,
  now: Date,
): boolean {
  if (
    brandName.trim().length < 1 ||
    brandName.trim().length > 100 ||
    !Number.isFinite(startsAt.getTime()) ||
    !Number.isFinite(endsAt.getTime()) ||
    startsAt >= endsAt
  ) return false;
  if ((status === "planned" || status === "active") && endsAt <= now) return false;
  return status !== "active" || (startsAt <= now && now < endsAt);
}

export function encodeDuelCursor(cursor: DuelCursor, itemsSinceLastSponsor = 0): string {
  return Buffer.from(JSON.stringify({
    createdAt: cursor.createdAt.toISOString(),
    id: cursor.id,
    itemsSinceLastSponsor,
  })).toString("base64url");
}

export function decodeDuelCursor(value: string | undefined): (DuelCursor & { itemsSinceLastSponsor: number }) | null {
  if (!value) return null;
  try {
    const parsed: unknown = JSON.parse(Buffer.from(value, "base64url").toString("utf8"));
    if (
      typeof parsed !== "object" || parsed === null ||
      !("createdAt" in parsed) || !("id" in parsed) ||
      typeof parsed.createdAt !== "string" || typeof parsed.id !== "string" ||
      !/^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/iu.test(parsed.id)
    ) return null;
    const createdAt = new Date(parsed.createdAt);
    if (!Number.isFinite(createdAt.getTime())) return null;
    const itemsSinceLastSponsor =
      "itemsSinceLastSponsor" in parsed && Number.isSafeInteger(parsed.itemsSinceLastSponsor) &&
      Number(parsed.itemsSinceLastSponsor) >= 0
        ? Number(parsed.itemsSinceLastSponsor)
        : 0;
    return { createdAt, id: parsed.id, itemsSinceLastSponsor };
  } catch {
    return null;
  }
}

export function encodeContentCursor(createdAt: Date, id: string, itemsSinceLastSponsor: number): string {
  return encodeDuelCursor({ createdAt, id }, itemsSinceLastSponsor);
}

function beninDateParts(date: Date): { year: number; month: number; day: number; hour: number; minute: number } {
  const parts = new Intl.DateTimeFormat("en-GB", {
    timeZone: BENIN_TIME_ZONE,
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
    hour: "2-digit",
    minute: "2-digit",
    hourCycle: "h23",
  }).formatToParts(date);
  const value = (type: Intl.DateTimeFormatPartTypes) => Number(parts.find((part) => part.type === type)?.value);
  return { year: value("year"), month: value("month"), day: value("day"), hour: value("hour"), minute: value("minute") };
}
