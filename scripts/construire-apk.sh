#!/usr/bin/env bash
# Construit l'application Android et l'installe.
# Usage : scripts/construire-apk.sh            (émulateur, serveur du PC par le tunnel)
#         scripts/construire-apk.sh telephone  (téléphone branché en USB)
# Facebook s'active seul si .local/facebook.env existe (jamais versionné), avec :
#   ARENE_FACEBOOK_APP_ID=…
#   ARENE_FACEBOOK_CLIENT_TOKEN=…
set -euo pipefail
racine="$(cd "$(dirname "$0")/.." && pwd)"
cible="${1:-emulateur}"
case "$cible" in
  emulateur) plateforme=android-x64; appareil=-e ;;
  telephone) plateforme=android-arm64; appareil=-d ;;
  *) echo "Cible inconnue : $cible (emulateur ou telephone)"; exit 1 ;;
esac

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
flutter build apk --release --target-platform "$plateforme" "${definitions[@]}"
adb "$appareil" install -r build/app/outputs/flutter-apk/app-release.apk
echo "Application installée sur : $cible"
