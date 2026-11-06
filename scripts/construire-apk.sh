#!/usr/bin/env bash
# Construit l'application Android et l'installe.
# Usage : scripts/construire-apk.sh                       (émulateur, serveur du PC par le tunnel)
#         scripts/construire-apk.sh telephone             (téléphone branché en USB)
#         scripts/construire-apk.sh emulateur --installer (installe la dernière version, sans reconstruire)
# Facebook s'active seul si .local/facebook.env existe (jamais versionné), avec :
#   ARENE_FACEBOOK_APP_ID=…
#   ARENE_FACEBOOK_CLIENT_TOKEN=…
set -euo pipefail
racine="$(cd "$(dirname "$0")/.." && pwd)"
cible="${1:-emulateur}"
case "$cible" in
  emulateur) plateforme=android-x64; abi=x86_64; appareil=-e ;;
  telephone) plateforme=android-arm64; abi=arm64-v8a; appareil=-d ;;
  *) echo "Cible inconnue : $cible (emulateur ou telephone)"; exit 1 ;;
esac

if ! adb "$appareil" get-state >/dev/null 2>&1; then
  if [[ "$cible" == emulateur ]]; then
    echo "Aucun émulateur allumé. Lance-le, déverrouille-le, puis relance cette commande :"
    echo "  ~/Android/Sdk/emulator/emulator -avd phone -no-snapshot-save -gpu host &"
  else
    echo "Aucun téléphone branché en USB (débogage USB autorisé ?)."
  fi
  exit 1
fi

# Un APK par type de processeur : les bibliothèques vidéo (Agora) sont lourdes.
apk="$racine/apps/mobile/build/app/outputs/flutter-apk/app-$abi-release.apk"
if [[ "${2:-}" == "--installer" ]]; then
  adb "$appareil" install -r "$apk"
  echo "Application installée sur : $cible"
  exit 0
fi

definitions=(--dart-define-from-file=config/tunnel.json)
if [[ -f "$racine/.local/facebook.env" ]]; then
  set -a; source "$racine/.local/facebook.env"; set +a
fi
if [[ -n "${ARENE_FACEBOOK_APP_ID:-}" && -n "${ARENE_FACEBOOK_CLIENT_TOKEN:-}" ]]; then
  definitions+=(
    "--dart-define=ARENE_FACEBOOK_ENABLED=true"
    "--dart-define=ARENE_FACEBOOK_APP_ID=$ARENE_FACEBOOK_APP_ID"
    "--dart-define=ARENE_FACEBOOK_CLIENT_TOKEN=$ARENE_FACEBOOK_CLIENT_TOKEN"
  )
  echo "Facebook : activé"
else
  echo "Facebook : désactivé (pas de .local/facebook.env)"
fi

cd "$racine/apps/mobile"
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symboles --target-platform "$plateforme" "${definitions[@]}"
echo "Taille de l'APK : $(du -h "$apk" | cut -f1)"
adb "$appareil" install -r "$apk"
echo "Application installée sur : $cible"
