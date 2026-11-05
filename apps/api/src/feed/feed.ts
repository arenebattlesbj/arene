export type FeedSource = "duels" | "posts" | "sponsors";
export type FeedCardType = "duel" | "publication" | "live" | "ceremony";

export interface FeedCandidate<T> {
  id: string;
  createdAt: Date;
  source: FeedSource;
  type: FeedCardType;
  content: T;
  sponsored: boolean;
  sponsorBrandName: string | null;
  rankingGroup?: number;
  rankingScore?: number;
}

export interface FeedComposerState {
  organicSinceLastSponsor: number;
  hasEmittedAny: boolean;
}

export interface FeedComposition<T> {
  items: FeedCandidate<T>[];
  state: FeedComposerState;
  hasUnconsumedOrganic: boolean;
  hasUnconsumedSponsors: boolean;
}

const MIN_ORGANIC_BETWEEN_SPONSORS = 5;

export function composeFeed<T>(
  organicCandidates: FeedCandidate<T>[],
  sponsorCandidates: FeedCandidate<T>[],
  initialState: FeedComposerState,
  limit: number,
): FeedComposition<T> {
  const organic = [...organicCandidates].sort(compareFeedCandidates);
  const sponsors = [...sponsorCandidates].sort(compareFeedCandidates);
  const items: FeedCandidate<T>[] = [];
  let organicIndex = 0;
  let sponsorIndex = 0;
  let organicSinceLastSponsor = initialState.organicSinceLastSponsor;
  let hasEmittedAny = initialState.hasEmittedAny;

  while (items.length < limit) {
    const nextOrganic = organic[organicIndex];
    const previous = items.at(-1);
    const nextSponsor = sponsors[sponsorIndex];
    const canInsertSponsor =
      hasEmittedAny &&
      organicSinceLastSponsor >= MIN_ORGANIC_BETWEEN_SPONSORS &&
      nextSponsor !== undefined &&
      previous?.type !== "live" &&
      previous?.type !== "ceremony" &&
      nextOrganic?.type !== "live" &&
      nextOrganic?.type !== "ceremony";

    if (canInsertSponsor) {
      items.push(nextSponsor);
      sponsorIndex += 1;
      organicSinceLastSponsor = 0;
      hasEmittedAny = true;
      continue;
    }

    if (!nextOrganic) break;
    items.push(nextOrganic);
    organicIndex += 1;
    organicSinceLastSponsor = Math.min(MIN_ORGANIC_BETWEEN_SPONSORS, organicSinceLastSponsor + 1);
    hasEmittedAny = true;
  }

  return {
    items,
    state: { organicSinceLastSponsor, hasEmittedAny },
    hasUnconsumedOrganic: organicIndex < organic.length,
    hasUnconsumedSponsors: sponsorIndex < sponsors.length,
  };
}

function compareFeedCandidates<T>(left: FeedCandidate<T>, right: FeedCandidate<T>): number {
  const groupOrder = (left.rankingGroup ?? 0) - (right.rankingGroup ?? 0);
  if (groupOrder !== 0) return groupOrder;
  if (left.rankingScore !== undefined || right.rankingScore !== undefined) {
    const scoreOrder = (right.rankingScore ?? 0) - (left.rankingScore ?? 0);
    if (scoreOrder !== 0) return scoreOrder;
  }
  const dateOrder = right.createdAt.getTime() - left.createdAt.getTime();
  if (dateOrder !== 0) return dateOrder;
  const idOrder = left.id === right.id ? 0 : left.id > right.id ? -1 : 1;
  if (idOrder !== 0) return idOrder;
  return left.source === right.source ? 0 : left.source > right.source ? 1 : -1;
}
