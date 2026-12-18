#!/usr/bin/env bash
# Exporta la version web (debug, sin hilos) a build/web y la copia a docs/ para GitHub Pages.
# Uso: GODOT=/ruta/a/Godot_v4.7.2-stable_win64_console.exe ./publicar.sh
set -euo pipefail
cd "$(dirname "$0")"
GODOT="${GODOT:-godot}"
mkdir -p build/web
"$GODOT" --headless --path . --export-debug "Web" build/web/index.html
find docs -maxdepth 1 -type f -name 'index*' -exec rm -f {} +
cp build/web/* docs/
touch docs/.nojekyll docs/.gdignore
echo "Listo: docs/ actualizado. Falta git add, commit y push."
