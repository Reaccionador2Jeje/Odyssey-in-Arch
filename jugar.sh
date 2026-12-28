#!/bin/sh
set -eu
cd "$(dirname "$0")"
if command -v godot4 >/dev/null 2>&1; then GODOT=godot4
elif command -v godot >/dev/null 2>&1; then GODOT=godot
else echo "Instala Godot 4.3 o posterior y añádelo al PATH." >&2;exit 1
fi
case "$("$GODOT" --version)" in
    4.*) ;;
    *) echo "Se requiere Godot 4, no Godot 3." >&2; exit 1 ;;
esac
exec "$GODOT" --path . --rendering-method gl_compatibility "$@"
