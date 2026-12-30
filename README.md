# verx-toolchain

`verx` is the command that makes, runs and packs apps written with [verx](https://github.com/opraying/verx), the framework for apps in [Blood](https://github.com/anomalyco/blood). It is one program. You install it once, and it works with every app you have.

```sh
curl -fsSL https://verx.app/install.sh | sh
```

On Windows, in PowerShell: `irm https://verx.app/install.ps1 | iex`.

If Blood is not on your machine, the installer offers to install that too. Then:

```sh
verx new hello          # a repository with a new app and the framework in it
cd hello
verx run                # opens it
verx dev                # opens it, and again after every change
verx dev -t web         # the same in a browser
verx pack               # makes what you give to others
verx pack -t web        # the same app for browsers, a folder to put online
```

`verx doctor` says what a system still needs before you can build for it, and `verx --help` lists the rest.

It runs on Macs with Apple Silicon, on Linux (x86-64 and arm64) and on Windows x86-64.

- [Building on GitHub](docs/CI.md): one workflow that packs an app for all systems
- [What can be built where](docs/SUPPORT.md)

## Working on it

```sh
blood pkg fetch
blood check && blood test
blood build verx.main -o out/verx
```

The packages in `shared/` come from the framework: change them there, then run `scripts/shared.py take ../verx`. `scripts/trial.py ../verx` tries the guests that `verx` makes in the framework's interpreter; it takes some minutes. A release is a tag, `v` and the version that `scripts/version.sh` prints.

Apache 2.0, see [LICENSE](LICENSE).
