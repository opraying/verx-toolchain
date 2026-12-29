#!/bin/sh
# Works on trial/ci with verx dev, made to stay open: changes its words, and waits until the new ones are said by an app in the place of the one before.
# A mistake in between must not end it, and with verx the app ends.
#     sh scripts/try_dev.sh [VERX]
set -eu
cd "$(dirname "$0")/.."
verx=${1:-verx}
work=.scratch/try-dev
rm -rf "$work"; mkdir -p "$work"
cp -R trial/ci "$work/app"; rm -rf "$work/app/.verx" "$work/app/dist"
# It is open when the next one is made, as an app with windows is.
sed 's/^    0$/    provide { std.sys.Host } { std.sys.Clock.sleep(std.time.millis(900000)) }\
    0/' trial/ci/cmd/main.blood >"$work/app/cmd/main.blood"
sed 's/caps: \[.Stdio\]/caps: [.Clock, .Stdio]/' trial/ci/cmd/package.blood >"$work/app/cmd/package.blood"
grep -q sleep "$work/app/cmd/main.blood" && grep -q Clock "$work/app/cmd/package.blood"
said="$PWD/$work/said"; : >"$said"
source="$work/app/cmd/main.blood"
(cd "$work/app" && exec "$verx" dev) >"$said" 2>&1 &
dev=$!
open() { case "$(uname -s)" in MINGW* | MSYS*) tasklist //NH //FI "IMAGENAME eq trial.exe" | grep -ci trial.exe || true ;; *) pgrep -f "$PWD/$work/app/.verx/dev/" | wc -l | tr -d ' ' ;; esac; }
# Ctrl-C is for all that the terminal has in front. Here the app is told by itself, but on Windows, where it ends with verx.
finish() { kill $dev 2>/dev/null || true; case "$(uname -s)" in MINGW* | MSYS*) ;; *) pkill -f "$PWD/$work/app/.verx/dev/" || true ;; esac; }
trap finish EXIT
waits() {
  i=0
  until grep -q "$1" "$said"; do
    i=$((i + 1))
    if [ $i -gt "$2" ] || ! kill -0 $dev 2>/dev/null; then echo "verx dev did not say \"$1\"" >&2; cat "$said" >&2; exit 1; fi
    sleep 1
  done
}
one() { n=$(open); if [ "$n" != 1 ]; then echo "$n apps are open, not 1" >&2; cat "$said" >&2; exit 1; fi; }
change() { sed "s/$1/$2/" "$source" >"$work/new" && cat "$work/new" >"$source"; }
waits "made by verx" 300
waits "ready in" 60
sleep 1
one
change "made by verx" "made again by verx"
waits "made again by verx" 120
sleep 1
one
change "made again by verx\")" "made again by verx\" oh"
waits "error" 120
sleep 1
one
change "made again by verx\" oh" "made a third time\")"
waits "made a third time" 120
sleep 1
one
finish
sleep 3
n=$(open); if [ "$n" != 0 ]; then echo "the app is open without verx" >&2; exit 1; fi
trap - EXIT
cat "$said"
echo "verx dev follows what is written"