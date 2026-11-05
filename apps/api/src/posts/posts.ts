export const MAX_POST_TEXT_LENGTH = 500;
export const MAX_POST_MEDIA = 10;
export const MAX_POST_PAGE_SIZE = 50;
export const STORY_LIFETIME_MS = 24 * 60 * 60 * 1000;
export const STORY_REACTIONS = ["👏", "❤️", "😂", "🔥"] as const;

export type PostVisibility = "public" | "followers";
export type PostKind = "normal" | "avatar_update" | "cover_update";
export type ContentStatus = "pending_moderation" | "published" | "rejected" | "withdrawn";

export interface ContentCursor {
  createdAt: Date;
  id: string;
  feedRank?: number;
  feedScore?: number;
}

export function isValidPostContent(text: string | null, mediaIds: string[]): boolean {
  const normalizedText = text?.trim() ?? "";
  return (
    (normalizedText.length > 0 || mediaIds.length > 0) &&
    normalizedText.length <= MAX_POST_TEXT_LENGTH &&
    mediaIds.length <= MAX_POST_MEDIA &&
    new Set(mediaIds).size === mediaIds.length
  );
}

export function isValidVisibility(value: string): value is PostVisibility {
  return value === "public" || value === "followers";
}

export function isValidPostKind(value: string): value is PostKind {
  return value === "normal" || value === "avatar_update" || value === "cover_update";
}

export function isValidStoryReaction(value: string): value is (typeof STORY_REACTIONS)[number] {
  return STORY_REACTIONS.includes(value as (typeof STORY_REACTIONS)[number]);
}

export function isContentVisible(
  status: ContentStatus,
  visibility: PostVisibility,
  isFollowing: boolean,
): boolean {
  return status === "published" && (visibility === "public" || isFollowing);
}

export function encodeContentCursor(cursor: ContentCursor): string {
  return Buffer.from(JSON.stringify({
    createdAt: cursor.createdAt.toISOString(),
    id: cursor.id,
    ...(cursor.feedRank === undefined ? {} : { feedRank: cursor.feedRank }),
    ...(cursor.feedScore === undefined ? {} : { feedScore: cursor.feedScore }),
  })).toString("base64url");
}

export function decodeContentCursor(value: string | undefined): ContentCursor | null {
  if (!value) return null;
  try {
    const parsed: unknown = JSON.parse(Buffer.from(value, "base64url").toString("utf8"));
    if (
      typeof parsed !== "object" ||
      parsed === null ||
      !("createdAt" in parsed) ||
      !("id" in parsed) ||
      typeof parsed.createdAt !== "string" ||
      typeof parsed.id !== "string" ||
      !/^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i.test(parsed.id)
    ) return null;
    const createdAt = new Date(parsed.createdAt);
    if (!Number.isFinite(createdAt.getTime())) return null;
    const feedRank = "feedRank" in parsed ? parsed.feedRank : undefined;
    const feedScore = "feedScore" in parsed ? parsed.feedScore : undefined;
    if (
      (feedRank !== undefined && (!Number.isSafeInteger(feedRank) || Number(feedRank) < -1)) ||
      (feedScore !== undefined && (!Number.isFinite(feedScore) || Number(feedScore) < 0))
    ) return null;
    return {
      createdAt,
      id: parsed.id,
      ...(feedRank === undefined ? {} : { feedRank: Number(feedRank) }),
      ...(feedScore === undefined ? {} : { feedScore: Number(feedScore) }),
    };
  } catch {
    return null;
  }
}
