#!/usr/bin/env python3
"""Whether the guests that verx makes run in the interpreter of the framework: trial/guests, in a workspace of both repositories below .scratch/.

    scripts/trial.py VERX [WORD]    VERX is a checkout of the framework; with a word only the cases that have it in their names
"""
import json
import os
import re
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BOTH = os.path.join(ROOT, ".scratch", "both")


def files(repository, *paths):
    """What git knows and what is new, but not what it leaves out."""
    said = subprocess.run(["git", "-C", repository, "ls-files", "-z", "--cached", "--others", "--exclude-standard", "--", *paths], check=True, capture_output=True).stdout
    return b"\0".join(n for n in said.split(b"\0") if n and os.path.exists(os.path.join(os.fsencode(repository), n)))


def main():
    if len(sys.argv) not in (2, 3):
        sys.exit(__doc__.strip())
    verx = os.path.abspath(sys.argv[1])
    with open(os.path.join(verx, "framework.json")) as f:
        framework = json.load(f)
    with open(os.path.join(ROOT, "workspace.blood")) as f:
        ours = f.read()
    mine = [m for m in re.findall(r'"([^"]+)"', re.search(r"members: \[(.*?)\]", ours)[1]) if not m.startswith("shared/")] + ["trial/guests"]
    # Neither the bindings nor what is made of them: the interpreter needs none, and reading them takes minutes.
    theirs = [m for m in framework["members"] if not m.startswith(("bindings/", "hosts/apple"))]
    os.makedirs(BOTH, exist_ok=True)
    for home, paths in ((verx, [m.split("*")[0].rstrip("/") for m in theirs]), (ROOT, mine)):
        subprocess.run(["rsync", "-a", "--from0", "--files-from=-", home + "/", BOTH + "/"], input=files(home, *paths), check=True)
    text = re.sub(r"members: \[.*?\]", lambda _: "members: " + json.dumps(theirs + mine + ["gen/android/hostgen"]), ours, count=1)
    subprocess.run(["rsync", "-a", "--from0", "--files-from=-", verx + "/", BOTH + "/"], input=files(verx, "gen/android/hostgen"), check=True)
    # Which grants there have to be depends on who else is there: those of the framework, and that for watching files, which only verx does.
    grants = "".join(f'        Grant {{ via: {json.dumps(g["via"])}, caps: [{", ".join("." + c for c in g["caps"])}] }}\n' for g in framework["grants"])
    watch = next(line for line in ours.split("\n") if '"watch", "walk"' in line)
    text = re.sub(r"(?s)grants: \[\n.*\n    \]", lambda _: f"grants: [\n{watch}\n{grants}    ]", text, count=1)
    with open(os.path.join(BOTH, "workspace.blood"), "w") as f:
        f.write(text)
    env = dict(os.environ, PATH=os.path.expanduser("~/.blood/bin") + os.pathsep + os.environ["PATH"])
    for command in (["blood", "pkg", "lock"], ["blood", "pkg", "fetch"], ["blood", "build", "verx_guest_trial.main", "-o", "trial.out"]):
        if subprocess.run(command, cwd=BOTH, env=env).returncode:
            sys.exit("trial.py: " + " ".join(command) + " went wrong")
    sys.exit(subprocess.run([os.path.join(BOTH, "trial.out"), *sys.argv[2:]], cwd=BOTH, env=env).returncode)


if __name__ == "__main__":
    main()
