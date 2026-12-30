# Building apps on GitHub

One workflow in the repository of your app builds it for all systems at once, each on a machine that suits it. Copy [`templates/app/release.yml`](../templates/app/release.yml) to `.github/workflows/`, name your targets, and push a tag: the packages and their checksums are in a release a while later.

| Targets | Machine |
| --- | --- |
| macos-arm64, macos-x64, ios-arm64, ios-sim-arm64 | macos-26, or ubuntu-24.04 if `apple-sdks` is given |
| linux-x64, android-arm64, web | ubuntu-24.04 |
| linux-arm64 | ubuntu-24.04-arm |
| windows-x64, windows-arm64 | windows-2025 |

[SUPPORT.md](SUPPORT.md) says which of these were tried.

## Inputs

| Name | |
| --- | --- |
| `targets` | with commas between |
| `project` | the folder with `verx.jsonc`, if it is not the root |
| `variant` | one of the variants of `verx.jsonc` |
| `version` | of verx; the newest if it is left out |
| `release` | `false` for a quick build |
| `accept-licenses` | `true` once you have read and accepted Google's license for the Android SDK, and Microsoft's if `winappsdk` is on or something for Windows is built elsewhere. verx does not accept them for you |
| `winappsdk` | `true` for an app with WinUI |
| `apple-sdks` | `OWNER/NAME@TAG`: builds for macOS and iOS on Linux. [How to make that repository](../templates/apple-sdks/README.md) |
| `publish` | `true`: a tag makes a release |

## Secrets

None is needed to try it: apps are then signed ad hoc, or with Android's debug key. To give an app to others:

| Name | |
| --- | --- |
| `VERX_APPLE_CERT_PEM`, `VERX_APPLE_KEY_PEM` | the certificate and its key, as text |
| `VERX_APPLE_INSTALLER_CERT_PEM`, `VERX_APPLE_INSTALLER_KEY_PEM` | for a .pkg: the certificate for installers and its key, as text |
| `VERX_APPLE_MOBILEPROVISION` | for iPhones: the profile, in base64 |
| `VERX_ANDROID_KEY`, `VERX_ANDROID_KEY_PASSWORD`, `VERX_ANDROID_KEY_ALIAS` | the keystore in base64, its password and the name of the key |
| `VERX_DARWIN_SDK_TOKEN` | may read the repository with Apple's SDKs, and nothing else |
| `CHECKOUT_TOKEN` | only if a submodule is private |

Each machine gets only the keys for its own target.

## A workflow of your own

`opraying/verx-toolchain/setup` prepares a machine, and then `verx` is there:

```yaml
- uses: actions/checkout@v7
  with: { submodules: recursive }
- uses: opraying/verx-toolchain/setup@v0.14.0
  with: { targets: linux-x64 }
- run: verx pack -t linux-x64 --release -o dist
```
