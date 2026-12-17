#!/bin/sh
# usage: tests/cli.sh [binary]
export BOCAGE_TELEMETRY=0
HERE=$(realpath "$(dirname "$0")")
B=$(realpath "${1:-./bocage}"); T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; cd "$T"; fail=0
ok() { if eval "$2"; then echo "ok   $1"; else echo "FAIL $1"; fail=1; fi; }
code() { "$B" "$@" >o 2>&1; echo $?; }
for k in boulder slab pebble spire mossy; do printf 'rock %s\n' $k; done > rocks.bg
for k in oak birch poplar pine spruce dead; do printf 'tree %s\n' $k; done > trees.bg
for k in shrub thorn; do printf 'bush %s\n' $k; done > bushes.bg
cat rocks.bg trees.bg bushes.bg > all.bg
"$B" make all.bg --out a >o
ok "every preset makes three glb files" '[ $(ls a/*.glb | wc -l) = 39 ] && grep -q "\"ok\":true" o'
ok "every glb is valid glTF (header, chunks, accessors, bounds, normals, wind weights)" 'python3 "$HERE/check_glb.py" a/*.glb'
ok "models stand on the ground" 'python3 -c "
import sys;sys.path.insert(0,\"$HERE\")
import check_glb,glob
for p in glob.glob(\"a/*.glb\"):
    t,mn,mx=check_glb.check(p); assert -0.1<mn[1]<0.02,(p,mn)   # a leaning trunk may sink a hair; nothing floats"'
ok "levels of detail get coarser" 'python3 -c "
import json;d=json.load(open(\"o\"))[\"data\"]
for e in d:
    t=[l[\"triangles\"] for l in e[\"lods\"]]
    assert t[0]>=t[1]>=t[2] and t[2]>0 and len(t)==3,(e[\"name\"],t)"'
ok "json has size and lod distances" 'python3 -c "
import json;e=json.load(open(\"o\"))[\"data\"][5];assert e[\"height\"]>3 and len(e[\"lod_distance_m\"])==2 and len(e[\"files\"])==3"'
"$B" make all.bg --out b >/dev/null
ok "deterministic" 'cmp -s a/oak.glb b/oak.glb && cmp -s a/boulder.lod1.glb b/boulder.lod1.glb'
printf 'tree oak\n  seed 99\n' > s.bg; "$B" make s.bg --out c >/dev/null
ok "seed changes the tree" '! cmp -s a/oak.glb c/oak.glb'
"$B" make trees.bg --only pine --variants 3 --out v >o
ok "variants write N models with other seeds" '[ $(ls v/*.glb | wc -l) = 9 ] && ! cmp -s v/pine_1.glb v/pine_2.glb'
printf 'tree giant\n  preset oak\n  height 14\n  color 0.5 0.1 0.1\n  lods 1\n' > g.bg; "$B" make g.bg --out d >o
ok "spec overrides a preset" 'python3 -c "
import json;e=json.load(open(\"o\"))[\"data\"][0];assert e[\"preset\"]==\"oak\" and e[\"height\"]>12 and len(e[\"files\"])==1,e"'
printf '# a rock\nrock boulder   # trailing comment\n  size 3\n' > cm.bg; "$B" make cm.bg --out e >o
ok "comments and blank lines" 'grep -q "\"ok\":true" o'
ok "presets lists all" '"$B" presets | python3 -c "import json,sys;assert len(json.load(sys.stdin)[\"data\"])==13"'
ok "unknown verb" '[ $(code frob) = 80 ]'
ok "make without a file" '[ $(code make) = 80 ]'
ok "unknown flag" '[ $(code make all.bg --nope) = 80 ]'
ok "bad variants" '[ $(code make all.bg --variants 0) = 80 ]'
ok "missing file" '[ $(code make nothing.bg) = 92 ]'
ok "nothing to make" '[ $(code make all.bg --only zzz) = 92 ]'
printf 'tree oak\n  wobble 3\n' > k.bg;  ok "unknown key" '[ $(code make k.bg) = 85 ]'
printf 'tree gum\n' > p.bg; ok "unknown preset" '[ $(code make p.bg) = 85 ]'
printf 'tree oak\n  color 2 0 0\n' > c2.bg; ok "colour out of range" '[ $(code make c2.bg) = 85 ]'
printf 'tree oak\n  lods 4\n' > l4.bg; ok "lods out of range" '[ $(code make l4.bg) = 85 ]'
printf 'height 3\n' > nb.bg; ok "key before any block" '[ $(code make nb.bg) = 85 ]'
printf 'tree oak\n  height abc\n' > na.bg; ok "not a number" '[ $(code make na.bg) = 85 ]'
ok "guide and help-json are JSON" '"$B" guide | python3 -m json.tool >/dev/null && "$B" help-json | python3 -m json.tool >/dev/null && "$B" guide --human | grep -q "bocage make"'
ok "version is JSON" '"$B" version | python3 -c "import json,sys;assert json.load(sys.stdin)[\"tool\"]==\"bocage\""'
python3 "$HERE/telemetry.py" "$B" || fail=1
exit $fail
