export interface ProfileFieldsUpdate {
  category?: string | null;
  presentation?: string | null;
  campName?: string | null;
  campColorId?: string | null;
  avatarMediaId?: string | null;
  coverMediaId?: string | null;
}

export const CREATOR_CAMP_COLOR_IDS = [
  "lagoon",
  "electric_blue",
  "jade",
  "violet",
  "rose",
  "coral",
  "turquoise",
  "citron",
] as const;

export type CreatorCampColorId = (typeof CREATOR_CAMP_COLOR_IDS)[number];

export interface ProfileCursor {
  createdAt: Date;
  userId: string;
}

export function encodeProfileCursor(cursor: ProfileCursor): string {
  return Buffer.from(`${cursor.createdAt.toISOString()}|${cursor.userId}`).toString("base64url");
}

export function decodeProfileCursor(cursor: string | undefined): ProfileCursor | null {
  if (!cursor) return null;
  try {
    const decoded = Buffer.from(cursor, "base64url").toString("utf8");
    const separator = decoded.indexOf("|");
    if (separator <= 0) return null;
    const createdAt = new Date(decoded.slice(0, separator));
    const userId = decoded.slice(separator + 1);
    if (!Number.isFinite(createdAt.getTime()) || !/^[\da-f-]{36}$/iu.test(userId)) return null;
    return { createdAt, userId };
  } catch {
    return null;
  }
}

export function isValidProfileCategory(value: string): boolean {
  const normalized = value.trim();
  return normalized.length >= 1 && normalized.length <= 80;
}

export function isValidProfilePresentation(value: string): boolean {
  const normalized = value.trim();
  return normalized.length >= 1 && normalized.length <= 500;
}

export function isValidCampName(value: string): boolean {
  const normalized = value.trim();
  return normalized.length >= 1 && normalized.length <= 30;
}

export function isValidCampColorId(value: string): value is CreatorCampColorId {
  return CREATOR_CAMP_COLOR_IDS.some((colorId) => colorId === value);
}
