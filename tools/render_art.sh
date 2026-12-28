#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
blender -b -t 4 -P tools/render_sprites.py
blender -b -t 4 -P tools/render_scenery.py
montage assets/sprites/frames/tux_0.png assets/sprites/frames/tux_1.png assets/sprites/frames/tux_2.png assets/sprites/frames/tux_3.png assets/sprites/frames/tux_4.png assets/sprites/frames/tux_5.png assets/sprites/frames/gnu_0.png assets/sprites/frames/gnu_1.png assets/sprites/frames/gnu_2.png assets/sprites/frames/gnu_3.png assets/sprites/frames/gnu_4.png assets/sprites/frames/gnu_5.png -tile 6x2 -geometry +0+0 -background none assets/sprites/heroes.png
montage assets/sprites/frames/walker_0.png assets/sprites/frames/shooter_0.png assets/sprites/frames/shield_0.png assets/sprites/frames/hopper_0.png assets/sprites/frames/charge_0.png assets/sprites/frames/storm_0.png assets/sprites/frames/dragon_0.png -tile 7x1 -geometry +0+0 -background none assets/sprites/enemies.png
montage assets/sprites/frames/scenery_ice.png assets/sprites/frames/scenery_forest.png assets/sprites/frames/scenery_desert.png assets/sprites/frames/scenery_city.png assets/sprites/frames/scenery_mountain.png -tile 5x1 -geometry +0+0 -background none assets/sprites/scenery.png
convert assets/sprites/scenery.png -quality 86 assets/sprites/scenery.webp
rm assets/sprites/scenery.png
