#!/bin/sh
# scripts/try_web.sh VERX DIR: makes a new app in DIR, packs it for browsers, works on it with verx dev, opens it in Chrome where CHROME names one,
# and gives it out as Cloudflare does where WRANGLER names a version of wrangler. That needs no account, and nothing is put online.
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
bad() { echo "try_web.sh: $*" >&2; exit 1; }
trap 'kill ${worked:-} ${server:-} 2>/dev/null || true' EXIT

# A change is on the page without a word.
"$verx" dev -t web --no-run --port 8946 >dev.log 2>&1 &
worked=$!
is_now() { [ "$(curl -s http://127.0.0.1:8946/.verx/now)" = "$1" ]; }
for _ in $(seq 1 300); do if is_now 1; then break; fi; sleep 1; done
is_now 1 || { cat dev.log >&2; bad "verx dev -t web did not get ready"; }
sed 's/"More"/"Further"/' app/app.blood >app.changed && cp app/app.blood app.before && cat app.changed >app/app.blood
for _ in $(seq 1 300); do if is_now 2; then break; fi; sleep 1; done
is_now 2 || { cat dev.log >&2; bad "verx dev -t web did not take the change"; }
curl -s http://127.0.0.1:8946/some/page | grep -q "now !== '2'" || bad "the page of verx dev does not ask for the newest"
cat app.before >app/app.blood
kill $worked 2>/dev/null || true
echo "try_web.sh: verx dev took a change"

if [ -n "${WRANGLER:-}" ]; then
  # Such files are there after wrangler was used once, or because people keep them so. Each has a word in it that must not come out.
  mkdir -p "$out/.wrangler/cache"
  for f in .wrangler/cache/wrangler-account.json .env .dev.vars; do echo '{"account":"not-for-others"}' >"$out/$f"; done
  (cd "$out" && WRANGLER_SEND_METRICS=false exec npx --yes "wrangler@$WRANGLER" dev --port 8948 --ip 127.0.0.1) >wrangler.log 2>&1 </dev/null &
  server=$!
  at=http://127.0.0.1:8948
  for _ in $(seq 1 120); do if curl -s -o /dev/null $at/; then break; fi; sleep 1; done
  for f in .wrangler/cache/wrangler-account.json .env .dev.vars wrangler.jsonc for_files.js .assetsignore; do
    curl -s "$at/$f" >given || { cat wrangler.log >&2; bad "wrangler does not answer"; }
    if ! grep -qi '<!doctype html>' given; then bad "$f would be put online"; fi
  done
  head_of() { curl -s -D - -o /dev/null "$at/$1" | tr -d '\r' | tr 'A-Z' 'a-z'; }
  wasm="$(cd "$out" && ls f/*/app.wasm)"
  head_of "$wasm" | grep -q '^cache-control:.*immutable' || bad "$wasm is not kept"
  head_of f/marks.json | grep -q '^cache-control: no-cache$' || bad "f/marks.json is kept"
  head_of f/0000/app.wasm >given
  if ! grep -q '^http/1.1 404' given || ! grep -q '^cache-control: no-store$' given; then bad "a missing file is not 404: $(cat given)"; fi
  head_of some/page | grep -q '^http/1.1 200' || bad "an address inside of the app has no page"
  pkill -P $server 2>/dev/null || true
  kill $server 2>/dev/null || true
  echo "try_web.sh: Cloudflare would give out what it should, and nothing else"
fi

[ -n "${CHROME:-}" ] || exit 0
port=8947
python3 -I -m http.server "$port" --bind 127.0.0.1 --directory "$out" >/dev/null 2>&1 &
server=$!
sleep 2
"$CHROME" --headless=new --no-sandbox --disable-gpu --user-data-dir="$PWD/chrome" --timeout=15000 --virtual-time-budget=15000 --dump-dom "http://127.0.0.1:$port/" >page.html 2>chrome.log || { cat chrome.log >&2; exit 1; }
# The button is drawn by the app itself, so it is there only when the app ran.
grep -q ">More<" page.html || { echo "try_web.sh: the app did not draw its page" >&2; cat chrome.log page.html >&2; exit 1; }
echo "try_web.sh: the app drew its page in Chrome"

# The same with pages that are written beforehand, and divided by them.
[ -n "${WRANGLER:-}" ] || exit 0
mkdir -p cmd/pages site
echo 'User-agent: *' >site/robots.txt
cat >cmd/pages/package.blood <<'END'
/// Writes the page of the app as HTML.
Package {
    name: "hello_pages"
    version: "0.1.0"
    entry: "hello_pages.main"
    caps: [.Env, .Fs, .Random, .Stdio]
    deps: [
        Dep { name: "hello" }
        Dep { name: "ui" }
        Dep { name: "ui_host" }
        Dep { name: "ui_html" }
        Dep { name: "ui_site" }
    ]
}
END
cat >cmd/pages/main.blood <<'END'
namespace hello_pages

pub fn main() -> u8 {
    provide { std.sys.Host } {
        let out = std.os.args()[0].clone()
        let files = ui_html.Files.read((try std.sys.Fs.read_text("$out/f/marks.json")).ok() ?? "") ?? ui_html.Files {}
        for (url, name) in [("/", "index.html"), ("/about", "about.html")] {
            let made = ui_site.write<hello.Model, hello.Msg, (), ()>(hello.start(), url, ui_site.Visitor {}, "/", { _act => .None }, .None, "", ui_html.Languages {}, files.clone())
            let .Some(page) = move made else { return 1 }
            std.sys.Fs.write("$out/$name", std.bytes.of_str(page.html)) catch { _ => return 1 }
        }
        0
    }
}
END
sed 's|"web": "cmd/web"|"web": "cmd/web", "ssg": "cmd/pages"|; s|  "windows": {|  "web": { "files": "site", "split": ["/", "/about"] },\n  "windows": {|' verx.jsonc >changed && cat changed >verx.jsonc
sed 's|"cmd/web"\]|"cmd/web", "cmd/pages"]|' workspace.blood >changed && cat changed >workspace.blood
"$verx" check && "$verx" pack -t web
grep -q '>More<' "$out/about.html" || bad "the page that was written beforehand has nothing in it"
[ -s "$out/robots.txt" ] && ls "$out"/f/*/app.0.wasm >/dev/null || bad "a file is missing: $(find "$out" -type f)"
echo "try_web.sh: pages are written beforehand, and the app is divided by them"
