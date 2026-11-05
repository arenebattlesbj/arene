import { createCipheriv, createDecipheriv, randomBytes } from "node:crypto";

export type VerdictWinner = string | null;

export interface PublicVerdictInput {
  candidateAId: string;
  candidateBId: string;
  votesA: number;
  votesB: number;
}

export interface PublicVerdictResult extends PublicVerdictInput {
  winnerId: VerdictWinner;
  decisiveVoterIds: string[];
}

export interface VerdictDaySummary {
  correctPredictions: number;
  totalPredictions: number;
  flairEarned: number;
}

export interface EncryptedVerdictParts {
  publicKey: Buffer;
  publicPayload: { nonce: Buffer; ciphertext: Buffer; authTag: Buffer };
  effectsKey: Buffer;
  encryptedEffects: { nonce: Buffer; ciphertext: Buffer; authTag: Buffer };
}

export function verdictDaySummaryText(summary: VerdictDaySummary): string {
  if (summary.totalPredictions === 0) {
    return "Aucun pronostic révélé aujourd’hui · +0 flair";
  }
  return `Tu avais vu juste ${summary.correctPredictions} fois sur ${summary.totalPredictions} · +${summary.flairEarned} flair`;
}

export function isDecisiveVote(
  result: {
    candidateAId?: string;
    candidateBId?: string;
    winnerId: VerdictWinner;
    votesA: number;
    votesB: number;
  },
  voteCandidateId: string | null,
): boolean {
  if (!voteCandidateId || result.winnerId === null) return false;
  if (Math.abs(result.votesA - result.votesB) !== 1) return false;
  return voteCandidateId === result.winnerId;
}

export async function processIndependently<T>(
  items: readonly T[],
  processItem: (item: T) => Promise<void>,
  onError: (item: T, error: unknown) => void,
): Promise<void> {
  for (const item of items) {
    try {
      await processItem(item);
    } catch (error) {
      onError(item, error);
    }
  }
}

export function encryptVerdictParts(publicValue: unknown, effects: unknown): EncryptedVerdictParts {
  const publicKey = randomBytes(32);
  const effectsKey = randomBytes(32);
  return {
    publicKey,
    publicPayload: encryptVerdict(publicValue, publicKey),
    effectsKey,
    encryptedEffects: encryptVerdict(effects, effectsKey),
  };
}

export function calculatePublicVerdict(
  input: PublicVerdictInput,
  votes: readonly { voterId: string; candidateId: string }[],
): PublicVerdictResult {
  if (
    !input.candidateAId ||
    !input.candidateBId ||
    input.candidateAId === input.candidateBId ||
    !Number.isSafeInteger(input.votesA) ||
    input.votesA < 0 ||
    !Number.isSafeInteger(input.votesB) ||
    input.votesB < 0
  ) {
    throw new RangeError("Le décompte du verdict est invalide.");
  }
  const countedA = votes.filter((vote) => vote.candidateId === input.candidateAId).length;
  const countedB = votes.filter((vote) => vote.candidateId === input.candidateBId).length;
  if (countedA !== input.votesA || countedB !== input.votesB || countedA + countedB !== votes.length) {
    throw new RangeError("Les voix valides ne correspondent pas au décompte du verdict.");
  }
  const winnerId =
    input.votesA === input.votesB
      ? null
      : input.votesA > input.votesB
        ? input.candidateAId
        : input.candidateBId;
  const decisiveVoterIds = [...new Set(votes
    .filter((vote) => isDecisiveVote({ ...input, winnerId }, vote.candidateId))
    .map((vote) => vote.voterId))].sort();
  return { ...input, winnerId, decisiveVoterIds };
}

export function encryptVerdict(
  value: unknown,
  encryptionKey: Uint8Array,
): { nonce: Buffer; ciphertext: Buffer; authTag: Buffer } {
  if (encryptionKey.byteLength !== 32) throw new RangeError("La clé du verdict doit contenir 32 octets.");
  const nonce = randomBytes(12);
  const cipher = createCipheriv("aes-256-gcm", Buffer.from(encryptionKey), nonce);
  const ciphertext = Buffer.concat([cipher.update(JSON.stringify(value), "utf8"), cipher.final()]);
  return { nonce, ciphertext, authTag: cipher.getAuthTag() };
}

export function decryptVerdict(
  sealed: { nonce: Uint8Array; ciphertext: Uint8Array; authTag: Uint8Array },
  encryptionKey: Uint8Array,
): unknown {
  if (encryptionKey.byteLength !== 32) throw new RangeError("La clé du verdict doit contenir 32 octets.");
  const decipher = createDecipheriv(
    "aes-256-gcm",
    Buffer.from(encryptionKey),
    Buffer.from(sealed.nonce),
  );
  decipher.setAuthTag(Buffer.from(sealed.authTag));
  const plaintext = Buffer.concat([
    decipher.update(Buffer.from(sealed.ciphertext)),
    decipher.final(),
  ]);
  return JSON.parse(plaintext.toString("utf8")) as unknown;
}
