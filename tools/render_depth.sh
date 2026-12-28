#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
blender -b -t 4 -P tools/render_depth.py
montage assets/sprites/frames/depth_??.png -tile 4x3 -geometry +0+0 -background none assets/sprites/depth_v5.png
convert assets/sprites/depth_v5.png -quality 83 assets/sprites/depth_v5.webp
rm assets/sprites/depth_v5.png
