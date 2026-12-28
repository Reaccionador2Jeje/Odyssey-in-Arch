#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
blender -b -t 4 -P tools/render_world.py
for prefix in world tile prop; do
  set --
  i=0
  while [ "$i" -lt 12 ]; do
    set -- "$@" "assets/sprites/frames/${prefix}_${i}.png"
    i=$((i+1))
  done
  montage "$@" -tile 4x3 -geometry +0+0 -background none "assets/sprites/${prefix}_v3.png"
  convert "assets/sprites/${prefix}_v3.png" -quality 85 "assets/sprites/${prefix}_v3.webp"
  rm "assets/sprites/${prefix}_v3.png"
done
