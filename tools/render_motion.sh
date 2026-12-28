#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
blender -b -t 4 -P tools/render_motion.py
montage assets/sprites/frames/motion_tux_??.png assets/sprites/frames/motion_gnu_??.png -tile 16x2 -geometry +0+0 -background none assets/sprites/motion_v5.png
convert assets/sprites/motion_v5.png -quality 86 assets/sprites/motion_v5.webp
rm assets/sprites/motion_v5.png
