#!/usr/bin/env bash
set -euo pipefail
root=$(cd "$(dirname "$0")" && pwd)
base=$(cd "${1:?Pass the compiled original DeX directory}" && pwd)
[ -s "$base/out.lua" ] && [ -f "$base/.sire-touch-backup/main.lua" ] || { echo 'Build the patched original first.' >&2; exit 1; }
repo=$(mktemp -d "$HOME/dex-publish.XXXXXX")
git clone https://github.com/RAILIS13/DeX-Studio-Lab.git "$repo"
cd "$repo"
cp "$base/main.lua" ./main.lua
mkdir -p modules
for f in Lib.lua Explorer.lua ScriptViewer.lua Properties.lua SaveInstance.lua ModelViewer.lua; do cp "$base/modules/$f" "modules/$f"; done
cp "$base/out.lua" ./out.lua
# Replace only the previously published integration source, in the fresh clone.
git rm -r --ignore-unmatch SIRE
mkdir -p SIRE
cp -r "$root/." SIRE/
find SIRE -type d -name __pycache__ -prune -exec rm -rf {} +
git add main.lua modules/Lib.lua modules/Explorer.lua modules/ScriptViewer.lua modules/Properties.lua modules/SaveInstance.lua modules/ModelViewer.lua SIRE
git add -f out.lua
git status --short
printf 'Publish these changes to GitHub? [y/N] '
read -r answer
case "$answer" in y|Y|yes|YES) ;; *) echo "Not published. Clone: $repo"; exit 0;; esac
git commit -m 'Mobile copy batches and expanded localization'
git push origin HEAD:main
printf '\nPublished source: https://github.com/RAILIS13/DeX-Studio-Lab/blob/main/out.lua\n'
