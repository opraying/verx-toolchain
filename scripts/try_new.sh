#!/usr/bin/env bash
# The first day of somebody new: verx new, verx dev, and a change of one word. Leaves a picture of the screen before and after it in OUT.
# Then the app is packed for Linux too, wherever this is.
#     scripts/try_new.sh FRAMEWORK VERSION OUT
set -euo pipefail
framework=$1 version=$2 out=$3
mkdir -p "$out" && out="$(cd "$out" && pwd)"
said="$out/said.txt"
shot() {
  case "$(uname -s)" in
    MINGW* | MSYS*) SHOT="$(cygpath -w "$out/$1.png")" powershell -NoProfile -Command 'Add-Type -AssemblyName System.Windows.Forms, System.Drawing; $b = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds; $i = New-Object System.Drawing.Bitmap $b.Width, $b.Height; [System.Drawing.Graphics]::FromImage($i).CopyFromScreen(0, 0, 0, 0, $i.Size); $i.Save($env:SHOT)' ;;
    Darwin) screencapture -x "$out/$1.png" ;;
    *) import -window root "$out/$1.png" ;;
  esac
}
ready() {
  for _ in $(seq 1 "$2"); do
    if [ "$(grep -c "ready in" "$said")" -ge "$1" ]; then return; fi
    kill -0 "$dev" 2>/dev/null || break
    sleep 1
  done
  echo "verx dev was not ready for the time $1" >&2; cat "$said" >&2; exit 1
}
cd "$(mktemp -d)"
verx new hello --framework "$framework" --framework-version "$version"
cd hello
verx dev > >(while IFS= read -r line; do echo "$(date +%T) $line"; done >"$said") 2>&1 &
dev=$!
trap 'kill $dev 2>/dev/null || true' EXIT
ready 1 900
sleep 10
shot before
sed 's/label: "More"/label: "Much more"/' app/app.blood >"$out/new" && ! cmp -s "$out/new" app/app.blood && cat "$out/new" >app/app.blood && rm "$out/new"
ready 2 300
sleep 10
shot after
if grep -q "the app was closed" "$said"; then echo "the app ended by itself" >&2; cat "$said" >&2; exit 1; fi
cat "$said"
kill $dev 2>/dev/null || true
sleep 3
verx pack -t linux-x64 -f tar.gz -o "$out/packed"
if [ -n "${PHONE:-}" ]; then verx pack -t android-arm64 -f apk -o "$out/packed"; fi
