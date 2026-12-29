#!/bin/sh
# Installs verx, and Blood if it is not there and you agree.
#
#   curl -fsSL https://verx.app/install.sh | sh
#
#   VERX_VERSION=0.13.0    this version instead of the newest
#   VERX_HOME=DIR          instead of ~/.verx
#   VERX_YES=1             yes to every question, for a machine that nobody sits at
#   VERX_FROM=DIR|URL      the archives and SHA256SUMS from there instead of the releases on GitHub
set -eu

REPO=opraying/verx-toolchain
BLOOD=0.0.25

say() { printf '%s\n' "$*"; }
die() { printf 'verx: %s\n' "$*" >&2; exit 1; }

# The script itself comes on the input, so the answers have to come from the terminal.
agreed() {
  [ "$VERX_YES" = 1 ] && return 0
  (: </dev/tty) 2>/dev/null || return 1
  printf '%s [Y/n] ' "$1" >/dev/tty
  read -r answer </dev/tty || return 1
  case "$answer" in ""|y|Y|yes|Yes|YES) return 0 ;; *) return 1 ;; esac
}

fetch() { curl -fsSL --proto '=https,file' --proto-redir '=https' --retry 3 --connect-timeout 20 -o "$2" "$1"; }

sum_of() {
  if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1"; else shasum -a 256 "$1"; fi | awk '{print $1}'
}

# All of it is in a function, so that half a download does nothing.
main() {
  VERX_YES="$(printf %s "${VERX_YES:-}")"
  home="${VERX_HOME:-$HOME/.verx}"
  case "$(uname -sm)" in
    "Darwin arm64") host=macos-arm64 ;;
    "Linux x86_64") host=linux-x64 ;;
    "Linux aarch64" | "Linux arm64") host=linux-arm64 ;;
    "Darwin x86_64") die "there is no verx for a Mac with Intel, because Blood has none" ;;
    *) die "there is no verx for $(uname -sm) yet: it runs on a Mac with Apple Silicon and on Linux" ;;
  esac
  for tool in curl tar git awk; do command -v "$tool" >/dev/null 2>&1 || die "$tool is needed first"; done

  work="$(mktemp -d)"
  trap 'rm -rf "$work"' EXIT
  trap 'exit 1' INT TERM

  from="${VERX_FROM:-}"
  case "$from" in /*) from="file://$from" ;; esac
  if [ -z "$from" ]; then
    if [ -n "${VERX_VERSION:-}" ]; then from="https://github.com/$REPO/releases/download/v${VERX_VERSION#v}"
    else from="https://github.com/$REPO/releases/latest/download"; fi
  fi
  archive="verx-$host.tar.gz"
  say "fetching verx for $host"
  fetch "$from/SHA256SUMS" "$work/SHA256SUMS" || die "$from has no SHA256SUMS: is there such a release?"
  fetch "$from/$archive" "$work/$archive" || die "$from has no $archive"
  want="$(awk -v n="$archive" '$2 == n { print $1 }' "$work/SHA256SUMS")"
  [ -n "$want" ] || die "SHA256SUMS does not name $archive"
  [ "$want" = "$(sum_of "$work/$archive")" ] || die "$archive is not what SHA256SUMS says: nothing was installed"
  mkdir "$work/out"
  tar -xzf "$work/$archive" -C "$work/out" verx
  version="$("$work/out/verx" --version)" || die "verx does not run on this machine: nothing was installed"
  mkdir -p "$home/bin"
  # Moved, not written over: one that runs keeps its own.
  mv "$work/out/verx" "$home/bin/.verx.new"
  mv "$home/bin/.verx.new" "$home/bin/verx"
  say "verx $version is in $home/bin"

  if command -v blood >/dev/null 2>&1 || [ -x "$HOME/.blood/bin/blood" ]; then :
  elif agreed "verx compiles with Blood, which is not here. Install Blood $BLOOD to ~/.blood?"; then
    fetch "https://raw.githubusercontent.com/anomalyco/blood/v$BLOOD/tools/install/install.sh" "$work/blood.sh" || die "Blood's installer cannot be fetched; verx itself is installed"
    sh "$work/blood.sh" --version "$BLOOD" || die "Blood could not be installed; verx itself is"
  else
    say "Blood is still missing. How to install it: https://github.com/anomalyco/blood#get-started"
  fi

  case ":$PATH:" in
    *":$home/bin:"*) ;;
    *)
      case "${SHELL:-}" in
        */zsh) rc="${ZDOTDIR:-$HOME}/.zshrc" ;;
        */bash) if [ "$(uname -s)" = Darwin ]; then rc="$HOME/.bash_profile"; else rc="$HOME/.bashrc"; fi ;;
        *) rc="$HOME/.profile" ;;
      esac
      line="export PATH=\"$home/bin:\$HOME/.blood/bin:\$PATH\""
      if [ -f "$rc" ] && grep -qF "$line" "$rc"; then :
      # Some keep that file where nobody may write, as Nix does.
      elif agreed "Put verx on your PATH in $rc?" && (printf '\n# verx\n%s\n' "$line" >>"$rc") 2>/dev/null; then :
      else say "Add this to $rc:"; fi
      say "  $line"
      say "Run that line in this terminal too, or open a new one."
      ;;
  esac
  say ""
  say "What is still missing for building apps:  verx doctor"
  say "A first app:                              verx new hello && verx run -C hello"
}

main
