#!/usr/bin/env sh
set -eu

repo_root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
source_dir="$repo_root/hammerspoon"
target_dir="$HOME/.hammerspoon"

mkdir -p "$target_dir"

for file in "$source_dir"/*.lua; do
  name=$(basename "$file")
  target="$target_dir/$name"

  if [ -e "$target" ] && [ ! -L "$target" ]; then
    echo "Refusing to replace non-symlink: $target" >&2
    exit 1
  fi

  ln -sfn "$file" "$target"
  echo "Linked $target -> $file"
done

echo "Hammerspoon files are linked. Reload Hammerspoon to start MPK Workstation."

