#!/usr/bin/env bash
# Bootstrap an instantiated therapy workspace: fill placeholders, set up the memory
# config, and check the remote is not public.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

echo "Therapy workspace bootstrap — $ROOT"
echo

# --- 1. Refuse to run on a public remote -------------------------------------
if remote_url=$(git remote get-url origin 2>/dev/null); then
  if command -v gh >/dev/null 2>&1; then
    slug=$(printf '%s' "$remote_url" | sed -E 's#(git@github.com:|https://github.com/)##; s#\.git$##')
    vis=$(gh repo view "$slug" --json visibility --jq .visibility 2>/dev/null || echo UNKNOWN)
    if [ "$vis" = "PUBLIC" ]; then
      echo "STOP: origin ($slug) is a PUBLIC repository."
      echo "This workspace is for personal material. Make it private first:"
      echo "  gh repo edit $slug --visibility private --accept-visibility-change-consequences"
      exit 1
    fi
    echo "Remote: $slug ($vis)"
  else
    echo "Remote: $remote_url (visibility unchecked — gh not installed)"
  fi
else
  echo "No git remote. Fine — local-only is a valid choice."
fi
echo

# --- 2. Framing questions ----------------------------------------------------
read -rp "Short name for this issue (e.g. 'work — the reorg'): " ISSUE_NAME
read -rp "One line: what this workspace is about: " ISSUE_ONE_LINER
TODAY=$(date +%F)

# --- 3. Fill placeholders ----------------------------------------------------
files=$(grep -rl --exclude-dir=.git --exclude-dir=scripts -e '<ISSUE_NAME>' -e '<ISSUE_ONE_LINER>' -e '<DATE>' . || true)
for f in $files; do
  python3 - "$f" "$ISSUE_NAME" "$ISSUE_ONE_LINER" "$TODAY" <<'PY'
import sys, pathlib
path, name, one_liner, today = sys.argv[1:5]
p = pathlib.Path(path)
t = p.read_text(encoding="utf-8")
t = t.replace("<ISSUE_NAME>", name).replace("<ISSUE_ONE_LINER>", one_liner).replace("<DATE>", today)
p.write_text(t, encoding="utf-8")
PY
  echo "  filled: $f"
done
echo

# --- 4. Memory config --------------------------------------------------------
if [ ! -f memory/config.yaml ]; then
  cp memory/config.example.yaml memory/config.yaml
  echo "Created memory/config.yaml (gitignored). Edit it to point at your context store."
  echo "  Default store path: ~/.claude-user-data/personal-context"
  echo "  Set read.scopes to the slices this workspace should see."
  echo "  Build the store with: https://github.com/danielrosehill/Claude-Personal-Context-Plugin"
else
  echo "memory/config.yaml already exists — left alone."
fi
echo

# --- 5. Support numbers ------------------------------------------------------
echo "Open SUPPORT.md and fill in the numbers for where you live, now rather than later."
echo "Directory by country: https://findahelpline.com"
echo
echo "Then: claude — and say 'let's start'."
