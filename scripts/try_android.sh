#!/usr/bin/env bash
# Opens an .apk for arm64 in an emulator on a Linux of GitHub, which has the SDK of Android and KVM. The image of Android 11 for x64 runs programs for arm64 too.
#     scripts/try_android.sh APK PICTURE
set -euo pipefail
apk=$1 picture=$2
image="system-images;android-30;google_apis;x86_64"
tools="$ANDROID_HOME/cmdline-tools/latest/bin"
export ANDROID_AVD_HOME="$PWD/avd"
mkdir -p "$ANDROID_AVD_HOME"
export PATH="$ANDROID_HOME/platform-tools:$ANDROID_HOME/emulator:$PATH"
sudo chmod 666 /dev/kvm
yes | "$tools/sdkmanager" --licenses >/dev/null 2>&1 || true
"$tools/sdkmanager" emulator platform-tools "$image" >/dev/null
echo no | "$tools/avdmanager" create avd -n look -k "$image" -d pixel_4 --force >/dev/null
emulator -avd look -no-window -no-audio -no-boot-anim -no-snapshot -gpu swiftshader_indirect -memory 4096 >emulator.txt 2>&1 &
trap 'adb emu kill >/dev/null 2>&1 || true' EXIT
timeout 300 adb wait-for-device shell 'while [ "$(getprop sys.boot_completed)" != 1 ]; do sleep 2; done' || { tail -20 emulator.txt; exit 1; }
aapt2="$(ls "$ANDROID_HOME"/build-tools/*/aapt2 | tail -1)"
id="$("$aapt2" dump packagename "$apk")"
adb install "$apk"
adb logcat -c
adb shell monkey -p "$id" -c android.intent.category.LAUNCHER 1 >/dev/null
sleep 25
adb exec-out screencap -p >"$picture"
if ! adb shell pidof "$id"; then echo "$id ended" >&2; adb logcat -d | grep -E "AndroidRuntime|DEBUG|linker|$id" | tail -60 >&2; exit 1; fi
