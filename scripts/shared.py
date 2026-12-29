#!/usr/bin/env python3
"""The packages in shared/ belong to verx, the framework: an app and the tool that packs it read the same with them. They are changed there and taken from there.

    scripts/shared.py take VERX [COMMIT]    copies them from a checkout of verx (default: its HEAD)
    scripts/shared.py check VERX [COMMIT]   says whether they are the same there (default: the commit they were taken from)
"""
import io
import os
import shutil
import subprocess
import sys
import tarfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FROM = os.path.join(ROOT, "shared", "FROM")
PACKAGES = {"crossing": "core/crossing", "updates": "core/updates", "guest_release": "guest/release", "android_hostgen": "gen/android/hostgen"}


def git(verx, *words):
    return subprocess.run(["git", "-C", verx, *words], check=True, capture_output=True).stdout


def files_of(verx, commit, path):
    """What git has below a folder, so that nothing uncommitted comes along."""
    with tarfile.open(fileobj=io.BytesIO(git(verx, "archive", commit + ":" + path))) as t:
        return {m.name: t.extractfile(m).read() for m in t.getmembers() if m.isfile()}


def here(name):
    home = os.path.join(ROOT, "shared", name)
    out = {}
    for folder, _, names in os.walk(home):
        for n in names:
            with open(os.path.join(folder, n), "rb") as f:
                out[os.path.relpath(os.path.join(folder, n), home).replace(os.sep, "/")] = f.read()
    return out


def main():
    if len(sys.argv) not in (3, 4) or sys.argv[1] not in ("take", "check"):
        sys.exit(__doc__.strip())
    verx = sys.argv[2]
    if sys.argv[1] == "take":
        commit = git(verx, "rev-parse", sys.argv[3] if len(sys.argv) == 4 else "HEAD").decode().strip()
        for name, path in PACKAGES.items():
            home = os.path.join(ROOT, "shared", name)
            shutil.rmtree(home, ignore_errors=True)
            for file, body in files_of(verx, commit, path).items():
                at = os.path.join(home, file)
                os.makedirs(os.path.dirname(at), exist_ok=True)
                with open(at, "wb") as f:
                    f.write(body)
        with open(FROM, "w") as f:
            f.write(commit + "\n")
        print("shared: as in " + commit)
        return
    with open(FROM) as f:
        commit = sys.argv[3] if len(sys.argv) == 4 else f.read().strip()
    wrong = [name for name, path in PACKAGES.items() if here(name) != files_of(verx, commit, path)]
    if wrong:
        sys.exit("shared: not as in " + commit + ": " + ", ".join(wrong))
    print("shared: as in " + commit)


if __name__ == "__main__":
    main()
