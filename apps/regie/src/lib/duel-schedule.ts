export function beninDateIso(day: string, time: string): string {
  if (!/^\d{4}-\d{2}-\d{2}$/.test(day) || !/^\d{2}:\d{2}$/.test(time)) {
    throw new Error("La date ou l’heure du Bénin est invalide.");
  }
  const date = new Date(`${day}T${time}:00+01:00`);
  if (Number.isNaN(date.getTime()) || date.toISOString().slice(0, 10) !== day) {
    throw new Error("La date du Bénin est invalide.");
  }
  return `${day}T${time}:00+01:00`;
}

export function validateVotingClose(time: string): boolean {
  const match = /^(\d{2}):(\d{2})$/.exec(time);
  return match !== null && Number(match[1]) * 60 + Number(match[2]) <= 20 * 60 + 55;
}

export function validateDifferentCreators(creatorAId: string, creatorBId: string): boolean {
  return creatorAId.length > 0 && creatorBId.length > 0 && creatorAId !== creatorBId;
}
