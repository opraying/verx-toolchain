#!/bin/sh
# scripts/version.sh [TAG]: the version is written in several places, because Blood wants it as a text there. Says whether all are the same, and the tag too.
set -eu
cd "$(dirname "$0")/.."
version="$(sed -n 's/^pub const VERSION: str = "\(.*\)"$/\1/p' verx/framework.blood)"
[ -n "$version" ] || { echo "version.sh: verx/framework.blood names no version" >&2; exit 1; }
grep -q "version: \"$version\", about" verx/main.blood || { echo "version.sh: verx/main.blood is not $version" >&2; exit 1; }
for p in bundles plist signing verx verx_config verx_guest verx_toolchain; do
  grep -q "^    version: \"$version\"$" "$p/package.blood" || { echo "version.sh: $p/package.blood is not $version" >&2; exit 1; }
done
[ -z "${1:-}" ] || [ "$1" = "v$version" ] || { echo "version.sh: the tag is $1 and the version $version" >&2; exit 1; }
blood="$(sed -n 's/^    toolchain: "\(.*\)"$/\1/p' workspace.blood)"
grep -q "^BLOOD=$blood$" install.sh || { echo "version.sh: install.sh does not install Blood $blood" >&2; exit 1; }
grep -q "blood = \"$blood\"" install.ps1 || { echo "version.sh: install.ps1 does not install Blood $blood" >&2; exit 1; }
echo "$version"
