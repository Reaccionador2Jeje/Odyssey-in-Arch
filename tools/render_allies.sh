#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
blender -b -t 4 -P tools/render_allies.py
montage assets/sprites/frames/ally_beastie_??.png assets/sprites/frames/ally_puffy_??.png assets/sprites/frames/ally_ferris_??.png assets/sprites/frames/ally_gopher_??.png assets/sprites/frames/ally_konqi_??.png assets/sprites/frames/ally_octocat_??.png -tile 8x6 -geometry +0+0 -background none assets/sprites/allies_v6.png
convert assets/sprites/allies_v6.png -quality 86 assets/sprites/allies_v6.webp
rm assets/sprites/allies_v6.png
