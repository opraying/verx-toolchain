#!/bin/sh
# scripts/try_web.sh VERX DIR: makes a new app in DIR, packs it for browsers, and opens it in Chrome where CHROME names one.
set -eu
verx="$1"
mkdir -p "$2" && cd "$2"
"$verx" new hello
cd hello
"$verx" pack -t web --for cloudflare
out=dist/web/hello
for f in index.html app.wasm web_kit.wasm ui_web.js work.js _headers wrangler.jsonc f/marks.json; do
  [ -s "$out/$f" ] || { echo "try_web.sh: $out/$f is missing" >&2; exit 1; }
done
[ -n "${CHROME:-}" ] || exit 0
port=8947
python3 -I -m http.server "$port" --bind 127.0.0.1 --directory "$out" >/dev/null 2>&1 &
server=$!
trap 'kill $server 2>/dev/null || true' EXIT
sleep 2
"$CHROME" --headless=new --no-sandbox --disable-gpu --user-data-dir="$PWD/chrome" --timeout=15000 --virtual-time-budget=15000 --dump-dom "http://127.0.0.1:$port/" >page.html 2>chrome.log || { cat chrome.log >&2; exit 1; }
# The button is drawn by the app itself, so it is there only when the app ran.
grep -q ">More<" page.html || { echo "try_web.sh: the app did not draw its page" >&2; cat chrome.log page.html >&2; exit 1; }
echo "try_web.sh: the app drew its page in Chrome"
