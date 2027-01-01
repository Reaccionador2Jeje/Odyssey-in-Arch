#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
if [ "${1:-}" != "--pack-only" ]; then
  ODYSSEY_EXPANSION=1 blender -b -t 4 -P tools/render_bosses.py
  ODYSSEY_EXPANSION=1 blender -b -t 4 -P tools/render_world.py
  ODYSSEY_EXPANSION=1 blender -b -t 4 -P tools/render_depth.py
  blender -b -t 4 -P tools/render_secrets.py
fi
pack() {
  name="$1"; tile="$2"; shift 2
  montage "$@" -tile "$tile" -geometry +0+0 -background none "assets/sprites/${name}.png"
  convert "assets/sprites/${name}.png" -quality 85 "assets/sprites/${name}.webp"
  rm "assets/sprites/${name}.png"
}
set --; i=24
while [ "$i" -lt 48 ]; do set -- "$@" "assets/sprites/frames/boss_${i}.png"; i=$((i+1)); done
pack bosses_v7 6x4 "$@"
for prefix in world tile prop depth; do
  set --; i=12
  while [ "$i" -lt 24 ]; do set -- "$@" "assets/sprites/frames/${prefix}_${i}.png"; i=$((i+1)); done
  pack "${prefix}_v7" 4x3 "$@"
done
pack secrets_v7 8x6 assets/sprites/frames/secret_nube_??.png assets/sprites/frames/secret_archie_??.png assets/sprites/frames/secret_hoja_??.png assets/sprites/frames/secret_basalto_??.png assets/sprites/frames/secret_nix_??.png assets/sprites/frames/secret_vivi_??.png
pack locals 8x2 assets/sprites/frames/secret_luma_??.png assets/sprites/frames/secret_pipo_??.png
