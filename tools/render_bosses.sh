#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
blender -b -t 4 -P tools/render_bosses.py
set --
i=0
while [ "$i" -lt 24 ]; do
  set -- "$@" "assets/sprites/frames/boss_$(printf '%02d' "$i").png"
  i=$((i+1))
done
montage "$@" -tile 6x4 -geometry +0+0 -background none assets/sprites/bosses_v4.png
convert assets/sprites/bosses_v4.png -quality 84 assets/sprites/bosses_v4.webp
rm assets/sprites/bosses_v4.png
