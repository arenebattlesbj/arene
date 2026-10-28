# Mesures du sprint 1 — arène Unity sur téléphone

Objectif (CLAUDE.md) : 30 images/s stables dans l'arène, ouverture en moins de 4 s, sur un Android d'entrée de gamme.

## Téléphone de test

TECNO KI7 · Android 13 (API 33) · MediaTek Helio G88 (mt6768, GPU Mali-G52) · 8 Go de RAM.
Processeur graphique d'entrée de gamme, très répandu au Bénin ; mais plus de mémoire que le téléphone de référence (3 Go).

## Application de test

`apps/arena/Builds/arena-test.apk` (31 Mo), construite par `ArenaBuild.SceneAndAndroid` : arène seule, Lion royal rejoué toutes les 15 s, encadré de mesures à l'écran (toucher pour changer de niveau), journal `ARENE_PERF` toutes les 5 s (`adb logcat -s Unity | grep ARENE_PERF`).

## Résultats du 28 octobre 2026 (niveau Immersif)

| Période | Images/s | Pire image | Remarque |
|---|---|---|---|
| 0–5 s | 7,8 à 10,6 | 2,2 s | Chargement : à-coup au démarrage (compilation des shaders probable) |
| 5–10 s | 27,8 à 28,1 | 50–67 ms | Arène + début du Lion royal |
| 10–15 s | 25,7 à 25,8 | 84–89 ms | Pic du Lion royal |
| 15–20 s | 23,4 | 799 ms | Un à-coup isolé |

Ouverture de l'écran Android : 0,8 s (le temps jusqu'à l'arène affichée reste à mesurer précisément).

Niveaux Avancé et Accessible : non mesurés, le câble USB a décroché (erreurs USB « -71 » côté PC : câble ou port en cause).

## Lecture

- Proche de l'objectif, pas encore « 30 stables » en Immersif sur Helio G88.
- Pistes d'optimisation : halo (bloom) en demi-résolution, faisceaux transparents plus légers, préchauffage des shaders au chargement, encadré de mesures (OnGUI) retiré hors test.
- À faire : mesurer les trois niveaux, 30 minutes de chauffe, temps jusqu'à l'arène affichée.
