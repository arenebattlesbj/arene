#!/usr/bin/env bash
# Médias d'essai (aucun visage réel) dans .local/medias-essai/, puis copie dans la
# galerie de l'émulateur (album Arene-essai). Usage : scripts/essai/medias.sh [--emulateur]
set -euo pipefail
racine="$(cd "$(dirname "$0")/../.." && pwd)"
sortie="$racine/.local/medias-essai"
police="$racine/apps/mobile/assets/fonts/Poppins-ExtraBold.ttf"
police2="$racine/apps/mobile/assets/fonts/Poppins-Medium.ttf"
mkdir -p "$sortie"

video() { # nom largeur hauteur durée couleur1 couleur2 titre sous-titre fréquence
  [[ -s "$sortie/$1.mp4" ]] && return 0
  local nom=$1 l=$2 h=$3 d=$4 c1=$5 c2=$6 titre=$7 sous=$8 f=$9
  ffmpeg -loglevel error -y \
    -f lavfi -i "gradients=s=${l}x${h}:c0=${c1}:c1=${c2}:x0=0:y0=0:x1=${l}:y1=${h}:speed=0.015:duration=${d}:rate=30" \
    -f lavfi -i "sine=frequency=${f}:beep_factor=6:sample_rate=44100:duration=${d}" \
    -vf "drawbox=x='(w-160)/2+sin(t*3)*w/4':y='h*0.62':w=160:h=160:color=white@0.25:t=fill,\
drawtext=fontfile=${police}:text='${titre}':fontsize=h/9:fontcolor=white:x=(w-tw)/2:y='h*0.36+sin(t*4)*20',\
drawtext=fontfile=${police2}:text='${sous}':fontsize=h/30:fontcolor=white:x=(w-tw)/2:y=h*0.50,\
drawtext=fontfile=${police2}:text='Vidéo d’essai Arène · %{eif\:t\:d} s':fontsize=h/40:fontcolor=white@0.8:x=(w-tw)/2:y=h*0.9" \
    -c:v libx264 -pix_fmt yuv420p -profile:v high -preset veryfast -crf 23 -c:a aac -b:a 96k -shortest -movflags +faststart \
    "$sortie/$nom.mp4"
}
photo() { # nom largeur hauteur couleur1 couleur2 titre qualité
  [[ -s "$sortie/$1.jpg" ]] && return 0
  local nom=$1 l=$2 h=$3 c1=$4 c2=$5 titre=$6 q=${7:-3}
  ffmpeg -loglevel error -y -f lavfi -i "gradients=s=${l}x${h}:c0=${c1}:c1=${c2}:x0=0:y0=0:x1=${l}:y1=${h}:duration=1:rate=1" \
    -frames:v 1 -vf "noise=alls=12:allf=u,drawtext=fontfile=${police}:text='${titre}':fontsize=min(w\,h)/7:fontcolor=white:x=(w-tw)/2:y=(h-th)/2,\
drawtext=fontfile=${police2}:text='Photo d’essai Arène':fontsize=min(w\,h)/28:fontcolor=white@0.8:x=(w-tw)/2:y=h*0.85" \
    -q:v "$q" "$sortie/$nom.jpg"
}

video orion-danse    720 1280 12 0x8b5cf6 0x2e1065 ORION 'Les Orions · pas de danse' 330
video nova-danse     720 1280 12 0x35c8ff 0x0b3954 NOVA  'Les Novas · pas de danse'  440
video defi-flash     720 1280 8  0xf25f14 0x5a1a00 FLASH 'Défi flash · 10 minutes'   520
video longue-75s     720 1280 75 0x35d6c1 0x063b35 LONGUE 'Vidéo de 75 secondes'     260
video horizontale    1280 720 10 0xff74b8 0x4a0a2a PAYSAGE 'Vidéo horizontale'       390
photo orion-portrait 1080 1920 0x8b5cf6 0x2e1065 ORION
photo nova-portrait  1080 1920 0x35c8ff 0x0b3954 NOVA
photo carree         1080 1080 0xc3e86d 0x2f3d0b CARRÉE
photo paysage        1920 1080 0x4d8dff 0x0a1f4d PAYSAGE
photo tres-lourde    6000 8000 0xffc23d 0x5a3d00 LOURDE 1
for i in $(seq -w 1 12); do photo "fil-$i" 1080 1350 0x0d2540 0x35c8ff "FIL $i" 6; done
ls -la "$sortie" | awk 'NR>1 {printf "%-22s %8.1f Mo\n", $9, $5/1048576}'

if [[ "${1:-}" == "--emulateur" ]]; then
  adb -e shell mkdir -p /sdcard/Movies/Arene-essai /sdcard/Pictures/Arene-essai
  adb -e push "$sortie"/*.mp4 /sdcard/Movies/Arene-essai/ >/dev/null
  adb -e push "$sortie"/*.jpg /sdcard/Pictures/Arene-essai/ >/dev/null
  for f in "$sortie"/*.mp4; do adb -e shell am broadcast -a android.intent.action.MEDIA_SCANNER_SCAN_FILE -d "file:///sdcard/Movies/Arene-essai/$(basename "$f")" >/dev/null; done
  for f in "$sortie"/*.jpg; do adb -e shell am broadcast -a android.intent.action.MEDIA_SCANNER_SCAN_FILE -d "file:///sdcard/Pictures/Arene-essai/$(basename "$f")" >/dev/null; done
  echo "Médias copiés dans la galerie de l'émulateur (album Arene-essai)."
fi
