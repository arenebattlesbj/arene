import assert from "node:assert/strict";
import test from "node:test";
import {
  DAILY_RECHARGE_LIMIT_FCFA,
  beninActivityDay,
  rechargePack,
  walletGift,
} from "./wallet.ts";

test("le plafond journalier est fixé à 5 000 FCFA", () => {
  assert.equal(DAILY_RECHARGE_LIMIT_FCFA, 5000);
});

test("le jour du portefeuille suit le fuseau du Bénin", () => {
  assert.equal(beninActivityDay(new Date("2026-11-01T22:59:00Z")), "2026-11-01");
  assert.equal(beninActivityDay(new Date("2026-11-01T23:00:00Z")), "2026-11-02");
});

test("les prix serveur reprennent le catalogue de la boutique", () => {
  assert.deepEqual(walletGift("tambour"), {
    id: "tambour",
    name: "Tambour",
    priceFcfa: 50,
    energyGain: 5,
  });
  assert.deepEqual(walletGift("applaudissements"), {
    id: "applaudissements",
    name: "Applaudissements",
    priceFcfa: 0,
    energyGain: 5,
  });
  assert.deepEqual(rechargePack("credits-1000"), {
    id: "credits-1000",
    credits: 1000,
    priceFcfa: 1000,
  });
  for (const credits of [500, 2000, 5000]) {
    assert.deepEqual(rechargePack(`credits-${credits}`), {
      id: `credits-${credits}`,
      credits,
      priceFcfa: credits,
    });
  }
});
