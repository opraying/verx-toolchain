#!/usr/bin/env bash
# What the targets in TARGETS need on a machine of GitHub. action.yml calls it; it goes by the environment that is written there.
set -euo pipefail
LLVM=20
ZIG=0.16.0
wants() { case "$TARGETS" in *,"$1"*) return 0 ;; *) return 1 ;; esac; }
archs() { local a=""; if wants "$1-x64"; then a=x64; fi; if wants "$1-arm64"; then a="${a:+$a,}arm64"; fi; echo "${a:-x64}"; }
accepted() { [ "$ACCEPTED" = true ] || { echo "::error::$1 is under a license. Read it, and if you accept it say accept-licenses: true"; exit 1; }; }

if [ "$SYSTEM" = Linux ]; then
  # Ubuntu 24.04 has LLVM 18 otherwise, and verx needs 19.
  sudo apt-get update -qq
  sudo apt-get install -qqy "clang-$LLVM" "lld-$LLVM" "llvm-$LLVM" >/dev/null
  echo "VERX_LLVM_BIN=/usr/lib/llvm-$LLVM/bin" >>"$GITHUB_ENV"
  export VERX_LLVM_BIN="/usr/lib/llvm-$LLVM/bin"
  own="linux-$(case "$(uname -m)" in x86_64) echo x64 ;; *) echo arm64 ;; esac)"
  if wants "$own"; then
    # What the windows of the framework are made with. There is no GTK for another processor than this one.
    sudo apt-get install -qqy libgtk-4-dev libadwaita-1-dev libwebkitgtk-6.0-dev >/dev/null
  fi
  if wants linux || wants server; then
    # With it a program without windows runs on the other processor too, and a server on every Linux.
    case "$(uname -m)" in x86_64) sum=70e49664a74374b48b51e6f3fdfbf437f6395d42509050588bd49abe52ba3d00 ;; aarch64) sum=ea4b09bfb22ec6f6c6ceac57ab63efb6b46e17ab08d21f69f3a48b38e1534f17 ;; esac
    curl -fsSL --retry 3 -o "$RUNNER_TEMP/zig.tar.xz" "https://ziglang.org/download/$ZIG/zig-$(uname -m)-linux-$ZIG.tar.xz"
    echo "$sum  $RUNNER_TEMP/zig.tar.xz" | sha256sum -c -
    mkdir -p "$HOME/.verx/zig" && tar -xJf "$RUNNER_TEMP/zig.tar.xz" -C "$HOME/.verx/zig" --strip-components 1
    echo "$HOME/.verx/zig" >>"$GITHUB_PATH"
  fi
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
if wants linux; then verx sdk install appimage >/dev/null; fi
if [ "$WINAPPSDK" = true ] && wants windows; then
  accepted "the Windows App SDK"
  verx sdk install winappsdk --arch "$(archs windows)" --accept-license
fi
verx --version
