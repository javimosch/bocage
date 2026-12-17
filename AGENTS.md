# AGENTS.md

bocage: trees, bushes and rocks as `.glb`, from text. Written in machin (MFL), one static binary, no dependencies.

## Layout
- `geom.src` vectors, noise, the raw-memory mesh buffer, `blob` / `limb` / `cone` shapes. Meshes are `alloc` pointers (structs are passed by value in machin, pointers are shared).
- `glb.src` writes one mesh as binary glTF (44-byte interleaved vertices: pos, normal, colour, uv).
- `gen.src` presets (text recipes in `preset_text`) and the rock / tree / bush generators.
- `main.src` the CLI: `make`, `presets`, `guide`, `help-json`, `version`, plus `telemetry.src` and `update.src` (same modules as refrain and etincelle, renamed).
- `godot/` the shader (`bocage.gdshader`) and a viewer project that renders a folder of models to PNG frames.
- `docs/` the GitHub Pages site; `tools/site.py STATS.json OAK.json` rebuilds `docs/index.html` from real `bocage make` output (stats: name -> kind, h, w, t, lod_m). Images come from the Godot viewer (`square` for the gallery tiles).
- `tests/cli.sh` all tests; `tests/check_glb.py` validates a glTF file.

## Build and verify
```sh
./build.sh && tests/cli.sh
~/ai/cli-spec-conformance/cli-spec-conformance check ./bocage --specs output,guide   # 19/19 at 0.1.0
godot --path godot --write-movie /tmp/x.png --fixed-fps 10 --quit-after 4 -- DIR 3 0   # look at the result: do not trust numbers alone
```
Always set `BOCAGE_TELEMETRY=0` when testing.

## Gotchas
- machin: no three-part `for`, no closures, `} else if` on one line, `exec` returns three values, `:=` is function scoped. See the create-machin-app skill.
- Authored colours are sRGB; `write_glb` converts them to linear in place. Do not convert twice.
- Wind weight lives in `TEXCOORD_0.x`; do not move it to COLOR_0 alpha (Godot would make the model transparent).
- Add a preset: a line in `preset_text` and `presets_of`, a row in `examples/all.bg`, and update the count in tests/cli.sh.
- Release: `NOTES="..." ./release.sh` (tests, static build, push, GitHub release with binary, sha256 and `bocage-extras.tar.gz`). MIT, single public repo `javimosch/bocage` (no private twin).
