# What can be built where

*ran*: built there, and the result was started on the system it is for. *built*: built there; the result was looked at and not started. *open*: the code is there and nobody has written down here that it worked. *no*: it cannot be done.

Only what was seen gets into this table, with a line below that says how. The app is Gallery of the framework, built with `--release`, unless something else is said.

| Target | on macOS (Apple Silicon) | on Linux | on Windows | What it makes |
| --- | --- | --- | --- | --- |
| macos-arm64 | built | ran | no | .app, .dmg |
| ios-arm64 | open | built | no | .app, .ipa |
| ios-sim-arm64 | built | ran | no | .app |
| android-arm64 | open | open | open | .apk, .aab |
| linux-x64 | built, without windows | built on x64, without windows | open | .tar.gz, .deb |
| linux-arm64 | open | built on arm64 | open | .tar.gz, .deb |
| windows-x64 | open | open | built, without windows | .zip |
| windows-arm64 | open | open | open | .zip |
| macos-x64 | only servers | only servers | no | |
| android-x64 | no: Blood has no such target | no | no | |

## What each needs

| Target | on macOS | on Linux | on Windows |
| --- | --- | --- | --- |
| macOS, iOS | Xcode | Apple's SDKs from a private repository of your own (`templates/apple-sdks`), LLVM 19 or newer; for iOS `llvm-libtool-darwin` as `/usr/bin/libtool` | |
| Android | `verx sdk install android`, a JDK | the same | the same |
| Linux, with windows | a folder with the libraries of that Linux in `VERX_LINUX_SYSROOT` | on the same processor the packages for developing with GTK 4, libadwaita and WebKitGTK; for the other processor a folder as on macOS | a folder as on macOS |
| Linux, without windows | zig | zig, or nothing on the same processor | a folder as on macOS |
| Windows | `verx sdk install windows` | the same | the C++ build tools of Visual Studio |

`verx doctor -t TARGET` says which of it is missing.

An app for Linux with windows needs a Linux at least as new as the one it was built on. zig would make it run on older ones, but zig has no GTK.

## What was seen

| When | What | How |
| --- | --- | --- |
| 2026-12-29 | macos-arm64 on Linux arm64 | Ubuntu 24.04 in a container, LLVM 20, SDKs of Xcode 26.6. On macOS 27.2 `codesign --verify --deep --strict` accepted the .app and it stayed open for 6 s; its window was not looked at |
| 2026-12-29 | ios-sim-arm64 on Linux arm64 | the same container. Installed and started in the simulator of iOS 27.2, and its first page was right on a screenshot |
| 2026-12-29 | ios-arm64 on Linux arm64 | the same container. `codesign --verify --strict` accepted it, signed ad hoc; not on a device |
| 2026-12-29 | linux-arm64 on Linux arm64 | the same container, .tar.gz |
| 2026-12-29 | linux-x64, linux-arm64 on Linux x64 | `trial/ci`, a program without windows, on GitHub's ubuntu-24.04 |
| 2026-12-29 | windows-x64 on Windows x64 | `trial/ci` on GitHub's windows-2025, with the Visual Studio that is there |
| 2026-12-29 | macos-arm64 on macOS | `trial/ci` on GitHub's macos-15; Gallery on macOS 27.2 |