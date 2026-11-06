#!/usr/bin/env bash
# Démarre ou arrête Arène sur le PC du fondateur, ouvert au public par le tunnel Tailscale.
#   scripts/arene-pc.sh demarrer   (ou : arreter, etat)
# Journaux : .local/journaux/ (ignoré par Git).
set -euo pipefail
cd "$(dirname "$0")/.."
ADRESSE="https://$(tailscale status --json 2>/dev/null | python3 -c 'import sys,json;print(json.load(sys.stdin)["Self"]["DNSName"].rstrip("."))' 2>/dev/null || echo "tunnel-inconnu")"
JOURNAUX=.local/journaux
mkdir -p "$JOURNAUX"

port_occupe() { local ports; ports=$(ss -ltn); [[ "$ports" == *":$1 "* ]]; }

lancer() { # nom port commande...
  local nom=$1 port=$2; shift 2
  if [ "$port" != "-" ] && port_occupe "$port"; then
    echo "· $nom tourne déjà (port $port)"
  elif [ "$port" = "-" ] && pgrep -f "dist/media/worker.js" >/dev/null; then
    echo "· $nom tourne déjà"
  else
    setsid nohup "$@" >"$JOURNAUX/$nom.log" 2>&1 < /dev/null &
    echo "✔ $nom démarré (journal : $JOURNAUX/$nom.log)"
  fi
}

case "${1:-etat}" in
  demarrer)
    docker compose up -d --wait db redis storage
    docker compose exec -T storage sh -c 'echo "s3.bucket.create -name arene-media" | weed shell' >/dev/null 2>&1 || true
    if ! pnpm --filter @arene/api build >"$JOURNAUX/compilation.log" 2>&1; then
      echo "! La compilation du serveur a signalé des erreurs (voir $JOURNAUX/compilation.log) : le serveur démarre avec la dernière version compilée."
    fi
    lancer serveur 3000 pnpm --filter @arene/api start
    lancer videos - pnpm --filter @arene/api media:worker
    lancer regie 3001 pnpm --filter @arene/regie dev
    lancer recharge 3002 env ARENE_API_URL=http://localhost:3000 pnpm --filter @arene/recharge dev
    tailscale funnel --bg 3000 >/dev/null
    tailscale funnel --bg --https=8443 9000 >/dev/null
    echo
    echo "Arène est ouverte au public tant que ce PC reste allumé :"
    echo "  serveur  : $ADRESSE"
    echo "  stockage : $ADRESSE:8443"
    echo "  régie    : http://localhost:3001 (sur ce PC seulement)"
    echo "  recharge : http://localhost:3002 (Mobile Money, sur ce PC seulement)"
    ;;
  arreter)
    tailscale funnel --https=443 off >/dev/null 2>&1 || true
    tailscale funnel --https=8443 off >/dev/null 2>&1 || true
    pkill -f "dist/main.js" || true
    pkill -f "dist/media/worker.js" || true
    pkill -f "next dev --port 3001" || true
    pkill -f "dev --port 3002" || true
    echo "Arène est fermée au public. La base et le stockage restent arrêtables avec : docker compose stop"
    ;;
  etat)
    for p in 3000:serveur 3001:regie 3002:recharge 9000:stockage 5435:base 6379:redis; do
      port_occupe "${p%%:*}" && echo "✔ ${p#*:}" || echo "✗ ${p#*:}"
    done
    if pgrep -f "node .*dist/media/worker.js" >/dev/null; then echo "✔ videos"; else echo "✗ videos"; fi
    tunnel=$(tailscale funnel status 2>/dev/null || true)
    if [[ "$tunnel" == *"Funnel on"* ]]; then echo "✔ tunnel public : $ADRESSE"; else echo "✗ tunnel public"; fi
    ;;
  *) echo "Usage : $0 demarrer | arreter | etat"; exit 1 ;;
esac
