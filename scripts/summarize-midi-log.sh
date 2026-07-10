#!/usr/bin/env sh
set -eu

repo_root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
log_file="${1:-$repo_root/.local/logs/midi-events.jsonl}"

if [ ! -f "$log_file" ]; then
  echo "MIDI log not found: $log_file" >&2
  echo "Reload Hammerspoon, use pads/knobs, then try again." >&2
  exit 1
fi

echo "Unique controls in $log_file:"
sed -n 's/.*"control":"\([^"]*\)".*/\1/p' "$log_file" | sort | uniq -c

