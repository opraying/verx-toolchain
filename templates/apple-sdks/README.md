# Apple's SDKs for builds on Linux

With these, `verx` builds and signs apps for macOS and iOS on Linux, without a Mac. Apple's license does not let the SDKs be given to others, so they lie in a **private** repository of your own; the workflow refuses to run in a public one. Read Apple's license yourself: whether it allows you to use the SDKs on a machine that is no Mac is for you to judge.

1. Make a private repository, for instance `apple-sdks`, with what is in this folder.
2. Run its workflow `publish`. It takes the SDKs for macOS, iPhone and the simulator from the Xcode on GitHub's Mac, leaves out what no build needs, and makes the release `xcode-VERSION`, about 140 MB.
3. Make a fine-grained token that may only read the contents of this one repository, and put it into the secrets of your app's repository as `VERX_DARWIN_SDK_TOKEN`.
4. Name the release in the workflow of the app: `apple-sdks: you/apple-sdks@xcode-26.6`.

By hand, on your own Mac: `bash slim-sdk.sh --xcode /Applications/Xcode.app --tag xcode-26.6 --out dist`, and `gh release create xcode-26.6 dist/*`. On a Linux of your own: `verx sdk install darwin --repository you/apple-sdks --tag xcode-26.6`, with the token in `VERX_DARWIN_SDK_TOKEN`.
