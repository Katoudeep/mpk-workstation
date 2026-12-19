#!/bin/sh
set -eu

repo_root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
target_dir=${1:-"$HOME/Applications"}
cover_root="$repo_root/../cover-tools"
replace=${2:-}
only=${3:-}
case "$only" in
  ""|"MPK Workstation"|CoverForge) ;;
  *) echo "Unknown launcher: $only" >&2; exit 1 ;;
esac

if [ ! -x "$cover_root/.venv/bin/cover" ]; then
  echo "CoverForge executable missing: $cover_root/.venv/bin/cover" >&2
  exit 1
fi

mkdir -p "$target_dir"
build_dir=$(mktemp -d)
trap 'rm -rf "$build_dir"' EXIT

/usr/bin/osacompile -o "$build_dir/MPK Workstation.app" \
  -e 'do shell script "/usr/bin/open -b org.hammerspoon.Hammerspoon hammerspoon://mpk-workstation"'

/usr/bin/osacompile -o "$build_dir/CoverForge.app" \
  -e 'on run' \
  -e 'set serverURL to "http://127.0.0.1:8765/"' \
  -e 'set coverRoot to (POSIX path of (path to home folder)) & "Developer/cover-tools"' \
  -e 'set logPath to (POSIX path of (path to library folder from user domain)) & "Logs/CoverForge.log"' \
  -e 'set probe to "/usr/bin/curl -fsS --max-time 1 " & quoted form of serverURL & " | /usr/bin/grep -q " & quoted form of "<title>CoverForge</title>"' \
  -e 'try' \
  -e 'do shell script probe' \
  -e 'on error' \
  -e 'set commandLine to "cd " & quoted form of coverRoot & " && exec /usr/bin/env PATH=/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin PYTHONUNBUFFERED=1 .venv/bin/cover gui --no-browser"' \
  -e 'try' \
  -e 'do shell script "/bin/launchctl submit -l local.coverforge.dashboard -o " & quoted form of logPath & " -e " & quoted form of logPath & " -- /bin/sh -c " & quoted form of commandLine' \
  -e 'end try' \
  -e 'repeat 30 times' \
  -e 'delay 0.3' \
  -e 'try' \
  -e 'do shell script probe' \
  -e 'my showDashboard(serverURL)' \
  -e 'return' \
  -e 'end try' \
  -e 'end repeat' \
  -e 'display alert "CoverForge could not start" message ("Check " & logPath)' \
  -e 'return' \
  -e 'end try' \
  -e 'my showDashboard(serverURL)' \
  -e 'end run' \
  -e 'on showDashboard(serverURL)' \
  -e 'try' \
  -e 'do shell script "/usr/bin/open -b com.google.Chrome " & quoted form of serverURL' \
  -e 'on error' \
  -e 'do shell script "/usr/bin/open " & quoted form of serverURL' \
  -e 'end try' \
  -e 'end showDashboard'

install_icon() {
  app=$1
  source=$2
  class=$3
  box=$4
  svg="$build_dir/icon.svg"
  iconset="$build_dir/App.iconset"
  mkdir -p "$iconset"
  /usr/bin/perl -0777 -ne '
    if (/<svg class="\Q$ARGV[0]\E"[^>]*>(.*?)<\/svg>/s) {
      print qq{<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024" viewBox="$ARGV[1]">$1</svg>};
    } else { die "Logo not found\n"; }
    exit;
  ' "$source" "$class" "$box" > "$svg"
  /usr/bin/sips -s format png "$svg" --out "$build_dir/icon.png" >/dev/null
  for size in 16 32 128 256 512; do
    /usr/bin/sips -z "$size" "$size" "$build_dir/icon.png" --out "$iconset/icon_${size}x${size}.png" >/dev/null
    double=$((size * 2))
    /usr/bin/sips -z "$double" "$double" "$build_dir/icon.png" --out "$iconset/icon_${size}x${size}@2x.png" >/dev/null
  done
  /usr/bin/iconutil -c icns "$iconset" -o "$app/Contents/Resources/Workstation.icns"
  /usr/libexec/PlistBuddy -c "Set :CFBundleIconFile Workstation.icns" "$app/Contents/Info.plist"
  /usr/libexec/PlistBuddy -c "Delete :CFBundleIconName" "$app/Contents/Info.plist"
  /usr/bin/codesign --force --sign - "$app"
}

install_icon "$build_dir/MPK Workstation.app" "$repo_root/hammerspoon/shortcut_dashboard.html" "brand-mark" "0 0 48 48"
install_icon "$build_dir/CoverForge.app" "$cover_root/cover/services/gui_page.py" "brand-logo" "0 -5 64 64"

for name in "MPK Workstation" "CoverForge"; do
  [ -z "$only" ] || [ "$only" = "$name" ] || continue
  destination="$target_dir/$name.app"
  if [ -e "$destination" ] || [ -L "$destination" ]; then
    if [ "$replace" != "--replace" ] || [ -L "$destination" ] ||
        [ ! -f "$destination/Contents/Resources/Scripts/main.scpt" ]; then
      echo "Launcher already exists: $destination" >&2
      exit 1
    fi
  fi
done
for name in "MPK Workstation" "CoverForge"; do
  [ -z "$only" ] || [ "$only" = "$name" ] || continue
  /usr/bin/ditto "$build_dir/$name.app" "$target_dir/$name.app"
  echo "Installed $target_dir/$name.app"
done
