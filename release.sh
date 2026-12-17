#!/bin/sh
# builds the static binary, tests it and publishes the release of the version it reports to the public repo
# NOTES="..." ./release.sh      (not run yet: the owner decides the licence and the repo first)
set -e
cd "$(dirname "$0")"
./build.sh --static >/dev/null 2>&1
strip bocage
file bocage | grep -q 'statically linked'
tests/cli.sh
V=$(./bocage version | grep -oE '[0-9]+\.[0-9]+\.[0-9]+')
[ -z "$(git status --porcelain)" ] || { echo "commit first" >&2; exit 1; }
d=$(mktemp -d)
cp bocage "$d/bocage-linux-x86_64"
tar czf "$d/bocage-extras.tar.gz" godot/bocage.gdshader godot/project.godot godot/viewer.tscn godot/viewer.gd examples/all.bg
(cd "$d" && sha256sum bocage-linux-x86_64 > bocage-linux-x86_64.sha256)
git push -q
gh release create "v$V" "$d/bocage-linux-x86_64" "$d/bocage-linux-x86_64.sha256" "$d/bocage-extras.tar.gz" \
  --repo javimosch/bocage --title "bocage $V" \
  --notes "${NOTES:-}Static linux-x86_64 binary, plus the Godot shader and viewer. Licence: see the repository."
rm -rf "$d"
