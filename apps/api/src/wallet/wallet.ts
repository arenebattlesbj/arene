export const DAILY_RECHARGE_LIMIT_FCFA = 5000;

export interface RechargePack {
  id: string;
  credits: number;
  priceFcfa: number;
}

export interface WalletGift {
  id: string;
  name: string;
  priceFcfa: number;
  energyGain: number;
}

export const RECHARGE_PACKS: readonly RechargePack[] = [
  { id: "credits-500", credits: 500, priceFcfa: 500 },
  { id: "credits-1000", credits: 1000, priceFcfa: 1000 },
  { id: "credits-2000", credits: 2000, priceFcfa: 2000 },
  { id: "credits-5000", credits: 5000, priceFcfa: 5000 },
];

export const WALLET_GIFTS: readonly WalletGift[] = [
  { id: "applaudissements", name: "Applaudissements", priceFcfa: 0, energyGain: 5 },
  { id: "tambour", name: "Tambour", priceFcfa: 50, energyGain: 5 },
  { id: "flamme", name: "Flamme du camp", priceFcfa: 100, energyGain: 10 },
  { id: "projecteur", name: "Projecteur", priceFcfa: 200, energyGain: 20 },
  { id: "ola", name: "Ola", priceFcfa: 500, energyGain: 25 },
  { id: "echarpe", name: "Écharpe du supporter", priceFcfa: 1000, energyGain: 15 },
  { id: "couronne", name: "Couronne d’Arène", priceFcfa: 2000, energyGain: 30 },
  { id: "trophee-or", name: "Trophée d’or", priceFcfa: 5000, energyGain: 35 },
  { id: "grande-arene", name: "La Grande Arène", priceFcfa: 10000, energyGain: 40 },
];

export function beninActivityDay(now: Date): string {
  if (Number.isNaN(now.getTime())) throw new RangeError("La date de l’opération est invalide.");
  const parts = new Intl.DateTimeFormat("en-CA", {
    timeZone: "Africa/Porto-Novo",
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
  }).formatToParts(now);
  const part = (type: Intl.DateTimeFormatPartTypes) => parts.find((value) => value.type === type)?.value;
  const year = part("year");
  const month = part("month");
  const day = part("day");
  if (!year || !month || !day) throw new RangeError("Le jour béninois ne peut pas être calculé.");
  return `${year}-${month}-${day}`;
}

export function rechargePack(packId: string): RechargePack | null {
  return RECHARGE_PACKS.find((pack) => pack.id === packId) ?? null;
}

export function walletGift(giftId: string): WalletGift | null {
  return WALLET_GIFTS.find((gift) => gift.id === giftId) ?? null;
}
