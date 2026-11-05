export const SEARCH_TYPES = ["all", "creators", "posts", "communities"] as const;
export type SearchType = (typeof SEARCH_TYPES)[number];
export type SearchResultType = Exclude<SearchType, "all">;

export interface SearchCursor {
  createdAt: Date;
  id: string;
  type: SearchResultType;
}

export interface SearchRecord {
  id: string;
  type: SearchResultType;
  title: string;
  body: string | null;
  createdAt: Date;
  ownerId: string;
  avatarMediaId: string | null;
  mediaIds: string[];
  verified: boolean;
  category: string | null;
  followerCount: number;
  memberCount: number;
  isFollowing: boolean;
  isMember: boolean;
}

export function normalizeSearchQuery(value: string): string {
  return value
    .normalize("NFD")
    .replace(/[\u0300-\u036f]/gu, "")
    .trim()
    .toLocaleLowerCase("fr-BJ");
}

export function decodeSearchCursor(value: string | undefined): SearchCursor | null {
  if (!value) return null;
  if (value.length > 512) return null;
  try {
    const parsed: unknown = JSON.parse(Buffer.from(value, "base64url").toString("utf8"));
    if (
      typeof parsed !== "object" ||
      parsed === null ||
      !("createdAt" in parsed) ||
      !("id" in parsed) ||
      !("type" in parsed) ||
      typeof parsed.createdAt !== "string" ||
      typeof parsed.id !== "string" ||
      typeof parsed.type !== "string" ||
      !["creators", "posts", "communities"].includes(parsed.type) ||
      !/^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/iu.test(parsed.id)
    ) return null;
    const createdAt = new Date(parsed.createdAt);
    if (!Number.isFinite(createdAt.getTime())) return null;
    return { createdAt, id: parsed.id, type: parsed.type as SearchResultType };
  } catch {
    return null;
  }
}

export function encodeSearchCursor(cursor: SearchCursor): string {
  return Buffer.from(JSON.stringify({
    createdAt: cursor.createdAt.toISOString(),
    id: cursor.id,
    type: cursor.type,
  })).toString("base64url");
}
