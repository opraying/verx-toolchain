#!/usr/bin/env bash
# What the targets in TARGETS need on a machine of GitHub. action.yml calls it; it goes by the environment that is written there.
set -euo pipefail
LLVM=20
wants() { case "$TARGETS" in *,"$1"*) return 0 ;; *) return 1 ;; esac; }
archs() { local a=""; if wants "$1-x64"; then a=x64; fi; if wants "$1-arm64"; then a="${a:+$a,}arm64"; fi; echo "${a:-x64}"; }
accepted() { [ "$ACCEPTED" = true ] || { echo "::error::$1 is under a license. Read it, and if you accept it say accept-licenses: true"; exit 1; }; }

if [ "$SYSTEM" = Linux ]; then
  # Ubuntu 24.04 has LLVM 18 otherwise, and verx needs 19.
  sudo apt-get update -qq
  sudo apt-get install -qqy "clang-$LLVM" "lld-$LLVM" "llvm-$LLVM" >/dev/null
  echo "VERX_LLVM_BIN=/usr/lib/llvm-$LLVM/bin" >>"$GITHUB_ENV"
  export VERX_LLVM_BIN="/usr/lib/llvm-$LLVM/bin"
  if wants macos || wants ios; then
    [ -n "$APPLE_SDKS" ] || { echo "::error::for macOS and iOS on Linux say where Apple's SDKs are, with apple-sdks, or build on a Mac"; exit 1; }
    # Blood calls it by this path.
    sudo ln -sf "/usr/lib/llvm-$LLVM/bin/llvm-libtool-darwin" /usr/bin/libtool
    verx sdk install darwin --repository "${APPLE_SDKS%@*}" --tag "${APPLE_SDKS#*@}"
  fi
fi
if wants android; then
  accepted "the Android SDK"
  # That of the machine has other versions.
  printf '%s\n' ANDROID_HOME= ANDROID_SDK_ROOT= ANDROID_NDK= ANDROID_NDK_HOME= ANDROID_NDK_ROOT= ANDROID_NDK_LATEST_HOME= >>"$GITHUB_ENV"
  ANDROID_HOME= ANDROID_SDK_ROOT= ANDROID_NDK= ANDROID_NDK_HOME= ANDROID_NDK_ROOT= ANDROID_NDK_LATEST_HOME= verx sdk install android --accept-license
fi
if [ "$SYSTEM" != Windows ] && wants windows; then
  accepted "what builds for Windows"
  verx sdk install windows --arch "$(archs windows)" --accept-license
fi
# With zig an app also runs on Linuxes that are older than this one, and the packages of GTK for developers are not needed.
if wants linux || wants server; then verx sdk install linux >/dev/null; fi
if wants linux; then verx sdk install appimage >/dev/null; fi
if [ "$WINAPPSDK" = true ] && wants windows; then
  accepted "the Windows App SDK"
  verx sdk install winappsdk --arch "$(archs windows)" --accept-license
fi
# What Blood writes for browsers on a Mac and on Windows wants a newer linker than these machines have. Linux has it above.
if wants web && [ "$SYSTEM" = macOS ]; then
  brew install --quiet lld
  echo "BLOOD_WASM_LD=$(brew --prefix lld)/bin/wasm-ld" >>"$GITHUB_ENV"
  "$(brew --prefix lld)/bin/wasm-ld" --version
fi
if wants web && [ "$SYSTEM" = Windows ]; then
  lld=23.1.7
  name="clang+llvm-$lld-x86_64-pc-windows-msvc.tar.zst"
  at="$(cygpath -u "$RUNNER_TEMP")/verx-lld"
  mkdir -p "$at"
  curl -fsSL --retry 3 -o "$at/llvm.tar.zst" "https://github.com/llvm/llvm-project/releases/download/llvmorg-$lld/${name/+/%2B}"
  echo "525654af41500b4ead89a02f1657d23fc1351ffb3950a936155fd19bf77c5322  $at/llvm.tar.zst" | sha256sum -c -
  # Only the linker: the clang of the machine stays the one that is used.
  # Its frames look back further than the tar of Windows lets them.
  zstd -dc --long=31 "$at/llvm.tar.zst" | /c/Windows/System32/tar.exe -xf - -C "$(cygpath -w "$at")" --strip-components 2 '*/bin/wasm-ld.exe'
  rm "$at/llvm.tar.zst"
  "$at/wasm-ld.exe" --version
  echo "BLOOD_WASM_LD=$(cygpath -m "$at/wasm-ld.exe")" >>"$GITHUB_ENV"
fi
verx --version
