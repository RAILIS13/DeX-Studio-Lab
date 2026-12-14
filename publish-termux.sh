#!/data/data/com.termux/files/usr/bin/bash
# Explicit local publishing to a new repository you own. Never collects credentials.
set -eu
cd "$(dirname "$0")"
name=${1:-}
visibility=${2:-private}
if [[ ! "$name" =~ ^[A-Za-z0-9_.-]+$ ]] || [[ "$name" == "." || "$name" == ".." ]]; then
  echo 'Usage: bash publish-termux.sh REPOSITORY [private|public]' >&2; exit 1
fi
case "$visibility" in public|private) ;; *) echo 'Visibility must be private or public' >&2; exit 1;; esac
command -v gh >/dev/null || { echo 'Install gh: pkg install gh'; exit 1; }
command -v git >/dev/null || { echo 'Install git: pkg install git'; exit 1; }
gh auth status >/dev/null 2>&1 || { echo 'Run: gh auth login --hostname github.com --web'; exit 1; }
python build.py
if [ -e .git ]; then echo 'Existing Git repository: refusing to replace its remote. Publish changes manually.' >&2; exit 1; fi
# Only known project files, not unrelated files or environment secrets.
git init -b main
git add README.md LICENSE-upstream.txt LICENSE-api-catalog.txt build.py build-termux.sh run-tests.py publish-termux.sh .gitignore src tests docs tools examples dist
git commit -m 'DeX Studio Lab 1.5 - SIRE V6'
gh repo create "$name" --"$visibility" --source=. --remote=origin --push
printf '\nRepository: '; gh repo view --json url --jq .url
if [ "$visibility" = public ]; then
  owner=$(gh repo view --json owner --jq .owner.login)
  printf 'Standalone source (review before use): https://raw.githubusercontent.com/%s/%s/main/dist/SIRE.luau\n' "$owner" "$name"
fi
