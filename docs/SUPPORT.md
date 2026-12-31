# What can be built where

*ran*: built there, and the result was started on the system it is for. *built*: built there; the result was looked at and not started. *open*: the code is there and nobody has written down here that it worked. *no*: it cannot be done.

Only what was seen gets into this table, with a line below that says how. The app is Gallery of the framework, built with `--release`, unless something else is said.

| Target | on macOS (Apple Silicon) | on Linux | on Windows | What it makes |
| --- | --- | --- | --- | --- |
| macos-arm64 | ran | ran | no | .app, .dmg, .pkg |
| macos-x64 | ran, under Rosetta | open | no | .app, .dmg, .pkg |
| ios-arm64 | built | built | no | .app, .ipa |
| ios-sim-arm64 | built | ran | no | .app |
| android-arm64 | built | ran, built on x64 | ran | .apk, .aab |
| linux-x64 | built | ran on x64 | ran | .tar.gz, .deb, .rpm, .AppImage |
| linux-arm64 | ran | ran on arm64 | open | .tar.gz, .deb, .rpm, .AppImage |
| windows-x64 | built | built on arm64 | ran | .zip, .msix |
| windows-arm64 | built | built on arm64 | built on x64 | .zip, .msix |
| web | ran | ran on x64, built on arm64 | ran | a folder of files; `--for cloudflare` adds what Cloudflare reads |
| android-x64 | no: Blood has no such target | no | no | |

## What each needs

| Target | on macOS | on Linux | on Windows |
| --- | --- | --- | --- |
| macOS, iOS | Xcode 26 or newer | Apple's SDKs from a private repository of your own (`templates/apple-sdks`), LLVM 19 or newer; for iOS `llvm-libtool-darwin` as `/usr/bin/libtool` | |
| web | `wasm-ld` of LLVM 23 or newer: `brew install lld` | `clang` and `wasm-ld` of LLVM 20 or newer | `winget install LLVM.LLVM`, 23 or newer |
| Android | `verx sdk install android`, a JDK | the same | the same |
| Linux | `verx sdk install linux` | the same | the same |
| Windows | `verx sdk install windows` | the same | the C++ build tools of Visual Studio; `verx sdk install winappsdk` for an app with WinUI, as `verx new` makes it |

`verx doctor -t TARGET` says which of it is missing.

For Linux verx uses zig, which has the C library of every Linux in it. What an app needs of GTK, libadwaita and WebKitGTK are only names while it is built, and those verx takes from the packages of the framework: no Linux and no GTK is needed on the machine that builds. On a Linux that has the packages for developing with GTK its own libraries are used, and then the app needs one at least as new. `VERX_LINUX_SYSROOT` names a folder with other libraries.

## What was seen

| When | What | How |
| --- | --- | --- |
| 2027-01-01 | the first day of somebody new, with verx 0.17.0 before it was released | `new.yml` on GitHub's macos-26, ubuntu-24.04 and windows-2025, with the framework's tag v0.16.3 and with what became 0.17.0: `verx new`, `verx dev`, a word changed while the app was open, and on every picture the app was right. What each of them packed for Linux opened on Debian 12, and what Linux and Windows packed for Android in an emulator. An older verx refuses the framework of 0.17.0 and says which one it needs |
| 2027-01-01 | guests packed by verx 0.17.0 | 26 guests, with the tables of the interpreters of 0.16 and 0.17.0: byte by byte what the framework's own packer writes |
| 2026-12-31 | a film in `app.resources`, 0.16.0, on macOS | what `verx new` makes with a film of 20 seconds, packed for six targets. It played in the app for the Mac, in one for the iPhone simulator and in Chrome. On Windows 11, on Linux and in an Android emulator the app opened, and the place of the film was empty, as the framework has no films by name there yet. For the Mac this was read from what the app says of itself, not from a picture |
| 2026-12-31 | `verx release` of a guest, 0.16.0, on macOS | from a server on this Mac, with the key of the trials. An app of 0.16.0 took the packed copy, and one made with the framework of 0.15.1 the file itself. If the packed copy was missing or spoiled, the file itself was taken; if both were wrong, or the text was changed after it was signed, the app stayed with the version it had. `--least` kept older apps from it |
| 2026-12-31 | old and new together, on macOS | `verx` 0.15.1 made and packed an app with the framework of 0.16.0, and 0.16.0 one with that of 0.15.0, for the Mac and for browsers. Neither was opened |
| 2026-12-30 | verx 0.15.0 as everybody gets it | `released.yml` on GitHub's macos-15, ubuntu-24.04, ubuntu-24.04-arm and windows-2025, with the framework's tag v0.14.1 and again with v0.15.0: installed from verx.app, a new app opened and was right on all four screenshots, and `app.yml` packed it for Linux and Windows |
| 2026-12-30 | the website of verx, with `--after https://verx.app` | 682 pages in 10 minutes on a busy Mac, and 28 files of the version that was online. In `wrangler dev` Chrome opened all 680 of its map, and the tests of the framework for that site passed; they count the 404 of three addresses that are not there as words on the console. Not put online |
| 2026-12-30 | `"push"` in `capabilities.allow` | the entitlements for iPhone and Mac with throwaway certificates and profiles made for the tests. What `verx new` makes opened on this Mac with it, ad hoc and so without the right. No profile of Apple was there, so no message was ever received |
| 2026-12-30 | `--after` and `web.worker` on macOS | what `verx new` makes, packed three times after a site on this Mac: the Wasm of the version from before was in the next two, a site that does not answer ends it before the work, and one without an app is a first time. Not tried in CI or with a deployment |
| 2026-12-30 | web divided and with its pages as HTML, on macOS | the website of verx with `web.split`, `web.files` and `entry.ssg`: 681 pages in 7 minutes. In `wrangler dev` on this Mac Chrome opened all 679 of its map, and each began with the parts that it needs; an address without a page is 404. Not put online, and not tried on Linux and Windows, where Chrome and node are looked for in other places |
| 2026-12-30 | `verx dev -t web` on macOS | what `verx new` makes, in Chrome: a changed word was on the page after 9 and 15 s, a mistake left the page from before, Ctrl-C ended it. It does not keep what the app had in it |
| 2026-12-30 | verx 0.14.1 as everybody gets it | `released.yml` on GitHub's macos-15, ubuntu-24.04, ubuntu-24.04-arm and windows-2025, as for 0.14.0, with the framework's tag v0.14.1; the screenshots of all four were right |
| 2026-12-30 | web on Cloudflare | what `verx new` makes, with `--for cloudflare` of 0.14.1 and `wrangler deploy`: opened in Chrome at the front page and at a deep address, and clicked; files in `f/` are kept, `f/marks.json` is not, and a file that is not there is 404. With 0.14.0 the folder `.wrangler`, which names the account, went online too |
| 2026-12-30 | verx 0.14.0 as everybody gets it | `released.yml` on GitHub's macos-15, ubuntu-24.04, ubuntu-24.04-arm and windows-2025, none with Blood before: the line that verx.app names, `verx new` with the framework's tag v0.14.0, `verx pack`, `verx run`; the open window was right on the screenshots of all four |
| 2026-12-30 | web on macOS, 0.14.0 | the program of the release on this Mac, with `--release` too: opened in Chrome and clicked, the numbers were right and the console was empty. Not put online |
| 2026-12-30 | web on Linux and Windows | what `verx new` makes, with `verx pack -t web --for cloudflare` on GitHub's ubuntu-24.04, ubuntu-24.04-arm and windows-2025. On the two for x64 it was then opened in Chrome without a window, and the app drew its page; nobody clicked. Windows has the linker of LLVM 23.1.7 from `setup` |
| 2026-12-30 | verx 0.13.1 as everybody gets it | `released.yml` on GitHub's macos-15 with Xcode 26.3, ubuntu-24.04, ubuntu-24.04-arm and windows-2025, none with Blood before: the installer of the release, `verx new`, `verx pack`, `verx run`; the open window was right on screenshots of the Mac, Linux arm64 and Windows, and on Linux x64 with 0.13.0 |
| 2026-12-30 | web on macOS | the website of verx with `verx pack -t web`, without its pages as HTML; its first page was right in Chrome on a screenshot |
| 2026-12-30 | web on macOS | what `verx new` makes, with a framework that has its scripts finished: opened in Chrome, clicked, the numbers were right and the console was empty. The same with `--for cloudflare` in `wrangler dev` on this Mac, which also gave out the headers as they are meant; not put online |
| 2026-12-29 | linux-arm64, linux-x64 on macOS | what `verx new` makes, with zig and no library of GTK. The one for arm64 was opened on Ubuntu 24.04 and on Debian 12, and its window was right on screenshots |
| 2026-12-29 | android-arm64 on Windows x64 and Linux x64 | what `verx new` makes, as .apk with the debug key, on GitHub's windows-2025 and ubuntu-24.04; both opened in an emulator with Android 11 (x64, which translates arm64), and the screen was right. Not on a real phone |
| 2026-12-29 | linux-x64 on Windows x64 | what `verx new` makes, on GitHub's windows-2025 with zig; opened on Debian 12, its window was right on a screenshot |
| 2026-12-29 | linux-arm64 on macOS | Gallery with `--release`; opened on Debian 12, its first page was right on a screenshot |
| 2026-12-29 | `verx new` and `verx dev` | `new.yml` on GitHub's ubuntu-24.04 and windows-2025: installed verx, made an app, worked on it, changed a word; the new window was right on screenshots. `trial/ci` with `scripts/try_dev.sh` also on macos-15 and ubuntu-24.04-arm |
| 2026-12-29 | Gallery on GitHub | one run of `gallery.yml` packed it for all nine targets: those of Apple on macos-26, linux-x64 and android-arm64 on ubuntu-24.04, linux-arm64 on ubuntu-24.04-arm, both of Windows on windows-2025. The ones for windows-x64 and linux-x64 were then opened on fresh machines, and their first pages were right on screenshots; Windows opened no console. The others were not started |
| 2026-12-29 | `verx run` | `trial/ci` on GitHub's macos-15, ubuntu-24.04, ubuntu-24.04-arm and windows-2025 |
| 2026-12-29 | windows-x64, windows-arm64 on Linux arm64 | what `verx new` makes, as .zip, in a container of Ubuntu 24.04; not started |
| 2026-12-29 | `app.yml` | `trial/ci` packed for linux-x64, linux-arm64, windows-x64 and windows-arm64 in one run on GitHub. macOS on Linux stopped at the token for Apple's SDKs |
| 2026-12-29 | macos-x64 on macOS | Gallery with `--release`, opened under Rosetta on macOS 27.2: its first page was right on a screenshot. Not on a Mac with Intel |
| 2026-12-29 | what `verx new` makes | on macOS built for macos-arm64, macos-x64, ios-sim-arm64, android-arm64, windows-x64 and windows-arm64, and only looked at as files; on Linux arm64 as .tar.gz and .AppImage, and its window was right on a screenshot |
| 2026-12-29 | .pkg | `trial/ci` on GitHub's macos-15: `installer` put it into /Applications, `codesign` accepted it and it ran. A signed one with a certificate of our own: `pkgutil` reads the signature. It has no time stamp of Apple, so notarization may refuse it: not tried |
| 2026-12-29 | .rpm, .AppImage, .deb | `trial/ci`: the .rpm installed, verified and ran on Fedora 41 arm64; the .AppImage ran on Ubuntu 24.04, unpacked, as a container and GitHub's machines are asked to |
| 2026-12-29 | .msix | `trial/ci` on GitHub's windows-2025: `makeappx` unpacked it, `signtool` signed it, Windows installed it and took it away. verx does not sign it |
| 2026-12-29 | macos-arm64 on Linux arm64 | Ubuntu 24.04 in a container, LLVM 20, SDKs of Xcode 26.6. On macOS 27.2 `codesign --verify --deep --strict` accepted the .app and it stayed open for 6 s; its window was not looked at |
| 2026-12-29 | ios-sim-arm64 on Linux arm64 | the same container. Installed and started in the simulator of iOS 27.2, and its first page was right on a screenshot |
| 2026-12-29 | ios-arm64 on Linux arm64 | the same container. `codesign --verify --strict` accepted it, signed ad hoc; not on a device |
| 2026-12-29 | linux-arm64 on Linux arm64 | the same container, .tar.gz |
| 2026-12-29 | linux-x64, linux-arm64 on Linux x64 | `trial/ci`, a program without windows, on GitHub's ubuntu-24.04 |
| 2026-12-29 | windows-x64 on Windows x64 | `trial/ci` on GitHub's windows-2025, with the Visual Studio that is there |
| 2026-12-29 | macos-arm64 on macOS | `trial/ci` on GitHub's macos-15; Gallery on macOS 27.2 |
