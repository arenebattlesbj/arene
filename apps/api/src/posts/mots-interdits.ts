const MOTS_INTERDITS = [
  "abruti",
  "andouille",
  "bâtard",
  "con",
  "connard",
  "connasse",
  "crétin",
  "débile",
  "enculé",
  "enfoiré",
  "idiot",
  "imbécile",
  "ordure",
  "salaud",
  "sale arabe",
  "sale béninois",
  "sale chrétien",
  "sale français",
  "sale juif",
  "sale musulman",
  "sale noir",
  "retourne dans ton pays",
  "race inférieure",
  "religion de merde",
] as const;

function tokenize(value: string): string[] {
  return value
    .normalize("NFD")
    .replace(/\p{M}/gu, "")
    .toLowerCase()
    .match(/[\p{L}\p{N}]+/gu) ?? [];
}

const SEQUENCES_INTERDITES = MOTS_INTERDITS.map(tokenize);

export function contientMotInterdit(text: string): boolean {
  const tokens = tokenize(text);
  return SEQUENCES_INTERDITES.some((sequence) =>
    tokens.some((_, start) =>
      sequence.every((token, offset) => tokens[start + offset] === token),
    ),
  );
}
