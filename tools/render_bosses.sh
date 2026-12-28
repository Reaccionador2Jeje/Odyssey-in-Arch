#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
blender -b -t 4 -P tools/render_bosses.py
montage assets/sprites/frames/boss_??.png -tile 6x4 -geometry +0+0 -background none assets/sprites/bosses_v4.png
convert assets/sprites/bosses_v4.png -quality 84 assets/sprites/bosses_v4.webp
rm assets/sprites/bosses_v4.png
