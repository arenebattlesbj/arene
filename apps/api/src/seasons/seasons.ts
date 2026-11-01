export interface SeasonMatchSeed {
  round: number;
  position: number;
  creatorAId: string | null;
  creatorBId: string | null;
  scheduledAt: Date | null;
}

export interface SeasonMatchCursor {
  round: number;
  position: number;
}

export function encodeSeasonVoterCursor(userId: string): string {
  return Buffer.from(userId, "utf8").toString("base64url");
}

export function decodeSeasonVoterCursor(value: string | undefined): string | null {
  if (!value) return null;
  const decoded = Buffer.from(value, "base64url").toString("utf8");
  return /^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/iu.test(decoded)
    ? decoded
    : null;
}

export function encodeSeasonMatchCursor(cursor: SeasonMatchCursor): string {
  return Buffer.from(`${cursor.round}:${cursor.position}`, "utf8").toString("base64url");
}

export function decodeSeasonMatchCursor(value: string | undefined): SeasonMatchCursor | null {
  if (!value) return null;
  try {
    const decoded = Buffer.from(value, "base64url").toString("utf8");
    const match = /^([1-9]\d*):(0|[1-9]\d*)$/u.exec(decoded);
    if (!match) return null;
    const round = Number(match[1]);
    const position = Number(match[2]);
    return Number.isSafeInteger(round) && Number.isSafeInteger(position) ? { round, position } : null;
  } catch {
    return null;
  }
}

export function createSeasonBracket(
  participantIds: readonly string[],
  roundSchedule: readonly (Date | null)[],
): SeasonMatchSeed[] {
  if (participantIds.length < 2 || (participantIds.length & (participantIds.length - 1)) !== 0) {
    throw new RangeError("Le nombre de participants doit être une puissance de deux supérieure ou égale à deux.");
  }
  if (new Set(participantIds).size !== participantIds.length || participantIds.some((id) => !id.trim())) {
    throw new RangeError("Chaque participant doit être unique et identifié.");
  }
  const rounds = Math.log2(participantIds.length);
  if (roundSchedule.length !== rounds) {
    throw new RangeError("Le calendrier doit fournir une date par tour.");
  }
  if (roundSchedule.some((date) => date !== null && !Number.isFinite(date.getTime()))) {
    throw new RangeError("Une date du calendrier est invalide.");
  }
  for (let index = 1; index < roundSchedule.length; index += 1) {
    const previous = roundSchedule[index - 1];
    const current = roundSchedule[index];
    if (previous && current && current < previous) {
      throw new RangeError("Les dates du calendrier doivent respecter l’ordre des tours.");
    }
  }

  const matches: SeasonMatchSeed[] = [];
  for (let round = 1; round <= rounds; round += 1) {
    const matchCount = participantIds.length / 2 ** round;
    for (let position = 0; position < matchCount; position += 1) {
      matches.push({
        round,
        position,
        creatorAId: round === 1 ? participantIds[position * 2]! : null,
        creatorBId: round === 1 ? participantIds[position * 2 + 1]! : null,
        scheduledAt: roundSchedule[round - 1] ?? null,
      });
    }
  }
  return matches;
}

export function seasonNextMatch(round: number, position: number): {
  round: number;
  position: number;
  side: "A" | "B";
} {
  if (!Number.isSafeInteger(round) || round < 1 || !Number.isSafeInteger(position) || position < 0) {
    throw new RangeError("La position du match est invalide.");
  }
  return {
    round: round + 1,
    position: Math.floor(position / 2),
    side: position % 2 === 0 ? "A" : "B",
  };
}

export function seasonWinnerForAbandonment(
  creatorAId: string,
  creatorBId: string,
  abandonedCreatorId: string,
): string {
  if (creatorAId === creatorBId || (abandonedCreatorId !== creatorAId && abandonedCreatorId !== creatorBId)) {
    throw new RangeError("L’abandon doit concerner l’un des deux participants.");
  }
  return abandonedCreatorId === creatorAId ? creatorBId : creatorAId;
}

export function compareTribeStanding(
  left: { activeSupporters: number; energy: number },
  right: { activeSupporters: number; energy: number },
): number {
  return right.activeSupporters - left.activeSupporters || right.energy - left.energy;
}
