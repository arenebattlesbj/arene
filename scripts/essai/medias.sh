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
clip() { # nom couleur1 couleur2 couleur3 titre sous-titre hashtags : vidéo verticale « moderne » de 10 s
  [[ -s "$sortie/$1.mp4" ]] && return 0
  local nom=$1 c1=$2 c2=$3 c3=$4 titre=$5 sous=$6 tags=$7 d=10
  local logo="$racine/apps/mobile/assets/images/logo/arene-logo.webp"
  ffmpeg -loglevel error -y \
    -f lavfi -i "gradients=s=720x1280:c0=${c1}:c1=${c2}:c2=${c3}:nb_colors=3:speed=0.04:duration=${d}:rate=30" \
    -f lavfi -i "gradients=s=720x1280:type=radial:c0=0xffffff:c1=0x000000:x0=360:y0=420:x1=360:y1=1280:duration=${d}:rate=30" \
    -loop 1 -t ${d} -i "$logo" \
    -f lavfi -i "color=c=white:s=720x8:d=${d}:r=30" \
    -f lavfi -i "color=c=0xF25F14:s=240x10:d=${d}:r=30" \
    -f lavfi -i "aevalsrc='0.7*sin(2*PI*(50+90*exp(-30*mod(t,0.5)))*mod(t,0.5))*exp(-8*mod(t,0.5))+0.12*sin(2*PI*1760*t)*exp(-40*mod(t+0.25,0.5))+0.06*sin(2*PI*220*t)*(0.5+0.5*sin(2*PI*t/4))|0.7*sin(2*PI*(50+90*exp(-30*mod(t,0.5)))*mod(t,0.5))*exp(-8*mod(t,0.5))+0.12*sin(2*PI*1760*t)*exp(-40*mod(t+0.25,0.5))+0.06*sin(2*PI*277*t)*(0.5+0.5*sin(2*PI*t/4))':s=44100:d=${d}" \
    -filter_complex "[0][1]blend=all_mode=softlight:all_opacity=0.55,vignette=PI/4.5,format=yuv420p[fond];\
[2]scale=200:-1[logo];[fond][logo]overlay=x=40:y=60[a];\
[a]drawtext=fontfile=${police}:text='${titre}':fontsize=150:fontcolor=white:shadowcolor=black@0.35:shadowx=6:shadowy=8:x='if(lt(t,0.7),(w-tw)/2-w*pow(1-t/0.7,3),(w-tw)/2)':y=h*0.36[b];\
[b][4]overlay=x='(W-w)/2':y='H*0.36+175':enable='gte(t,0.7)'[c];\
[c]drawtext=fontfile=${police2}:text='${sous}':fontsize=44:fontcolor=white:alpha='min(1,max(0,(t-0.9)/0.4))':x=(w-tw)/2:y='h*0.53+30*max(0,1-(t-0.9)/0.4)',\
drawtext=fontfile=${police2}:text='${tags}':fontsize=34:fontcolor=white@0.85:alpha='min(1,max(0,(t-1.4)/0.4))':x=(w-tw)/2:y=h*0.59,\
drawtext=fontfile=${police}:text='VOTE CE SOIR · 21 H':fontsize=38:fontcolor=white:box=1:boxcolor=0xF25F14:boxborderw=22:alpha='min(1,max(0,(t-2.4)/0.3))':x=(w-tw)/2:y=h*0.80,\
drawbox=x=0:y=0:w=iw:h=ih:color=white@0.10:t=fill:enable='lt(mod(t,0.5),0.06)'[d];\
[d][3]overlay=x='-w+w*t/${d}':y=H-8,format=yuv420p[v]" \
    -map "[v]" -map 5 -c:v libx264 -pix_fmt yuv420p -profile:v high -preset veryfast -crf 21 -c:a aac -b:a 128k -t ${d} -movflags +faststart \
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
clip orion-clip  0x7c3aed 0x1e1b4b 0xec4899 ORION 'Nouveau pas de danse' '#danse   #cotonou'
clip nova-clip   0x0ea5e9 0x0b1d3a 0x22d3ee NOVA  'Freestyle du soir'    '#chant   #arene'
clip afro-clip   0xf25f14 0x2a0a00 0xffc23d AFRO  'Le défi du dimanche'  '#defi   #afrobeat'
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
