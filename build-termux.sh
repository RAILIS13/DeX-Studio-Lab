#!/data/data/com.termux/files/usr/bin/bash
set -eu
cd "$(dirname "$0")"
python build.py
DEST="$HOME/storage/shared/Download/DeXStudioLab"
if [ ! -d "$HOME/storage/shared/Download" ]; then
  printf '%s\n' 'Execute termux-setup-storage e permita acesso aos arquivos primeiro.' >&2
  exit 1
fi
mkdir -p "$DEST"
cp dist/* "$DEST/"
python - "$DEST" <<'PY'
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED
import sys
p=Path(sys.argv[1]); z=p/'DeXStudioLab-release.zip'
with ZipFile(z,'w',ZIP_DEFLATED) as f:
    for x in sorted(p.iterdir()):
        if x.is_file() and x.name in {'Studio.luau','Mobile.luau','DeXStudioLab.rbxmx','DeXStudioLab-Mobile.rbxmx','manifest.json','SIRE.luau'}: f.write(x,x.name)
print(z)
PY
printf 'Arquivos em %s\n' "$DEST"
