#!/usr/bin/env sh
set -eu

if ! command -v luac >/dev/null 2>&1; then
  echo "luac not found. Install Lua with: brew install lua" >&2
  exit 127
fi

repo_root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)

for file in "$repo_root"/hammerspoon/*.lua; do
  echo "Checking $file"
  luac -p "$file"
done

echo "Lua syntax checks passed."

