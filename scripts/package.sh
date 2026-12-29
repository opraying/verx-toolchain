#!/bin/sh
# scripts/package.sh HOST: builds verx for giving out, as out/dist/verx-HOST.tar.gz. HOST is macos-arm64, linux-x64, linux-arm64 or windows-x64, and this machine is one.
set -eu
cd "$(dirname "$0")/.."
host="$1"
rm -rf out/dist && mkdir -p out/dist out/package
case "$host" in
  macos-arm64) blood build verx.main --release -o out/package/verx ;;
  # With musl it is one file that needs nothing of the system, so it runs on old and new ones alike.
  linux-x64) blood build verx.main --release --target x86_64-unknown-linux-musl -o out/package/verx ;;
  linux-arm64) blood build verx.main --release --target aarch64-unknown-linux-musl -o out/package/verx ;;
  windows-x64) blood build verx.main --release -o out/package/verx.exe ;;
  *) echo "package.sh: no such host: $host" >&2; exit 1 ;;
esac
cp LICENSE out/package/
program=verx
[ "$host" != windows-x64 ] || program=verx.exe
"out/package/$program" --version
tar -czf "out/dist/verx-$host.tar.gz" -C out/package "$program" LICENSE
ls -l out/dist
