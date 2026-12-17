<p align="center"><img src="docs/icon.svg" width="112" alt="bocage icon"></p>

# bocage

Trees, bushes and rocks for your game, from a few lines of text. One small native binary writes low-poly `.glb` models with three
levels of detail, vertex colours and a wind weight per vertex. No textures. Same text, same bytes.

**[Website](https://javimosch.github.io/bocage/)**

**Experimental (0.1).** Built for Godot 4 (the viewer and the shader); the `.glb` files are plain glTF 2.0 and open anywhere. Tested by
rendering in Godot 4.7 only, on one machine.

![Six trees](docs/trees.jpg)

![Rocks and bushes](docs/small.jpg)

## Use

```sh
printf 'tree oak\ntree pine\nrock mossy\nbush shrub\n' > grove.bg
bocage make grove.bg --out models --variants 4
```

`bocage make` prints JSON: each model's files, size, triangles per level and a suggested `lod_distance_m`. Write your own variants:

```
tree autumn            # any name: start from a preset and change what you like
  preset oak
  height 11
  color 0.7 0.3 0.1    # foliage (or stone for a rock), sRGB 0..1
  bark 0.3 0.2 0.15
  seed 5
```

`bocage presets` lists what is built in: rocks `boulder slab pebble spire mossy`, trees `oak birch poplar pine spruce dead`,
bushes `shrub thorn`. `bocage guide` has every key (height, spread, density, lean, kids, depth, trunk, tiers, size, sx sy sz, amp, flat,
strata, smooth, moss, lvl, lods). Agents: `guide` and `help-json` are JSON and embedded in the binary.

## What is in the files

- `NAME.glb` full detail, `NAME.lod1.glb` about a quarter of the triangles, `NAME.lod2.glb` a handful. Metres, Y up, base on y = 0.
- `COLOR_0` is the albedo (linear). `TEXCOORD_0.x` is a **wind weight**: 0 at the root, 1 at the tips. `TEXCOORD_0.y` is a random number
  per leaf cluster, so neighbours do not sway in step.
- One mesh and one material per file. Flat shaded on purpose.

![Three levels of detail](docs/lods.jpg)

## Godot

Godot does not use vertex colours as albedo by itself. Give the model's material `godot/bocage.gdshader`: it reads the colour and
sways each vertex by its weight (`wind_strength`, `wind_speed`, `wind_dir`). To look at a folder of models:

```sh
godot --path godot --write-movie out.png --fixed-fps 10 --quit-after 4 -- MODELS_DIR 3 0.35   # 3 levels side by side, wind 0.35 m
```

## Limits

- Stylised low poly. Foliage is clusters of faceted blobs, not leaves; there are no textures and no alpha cards.
- The poplar is a column of leaf clusters and still rough; the lowest level of detail is deliberately crude.
- Triangle counts (full / lod1 / lod2): oak 3.6k / 0.8k / 70, poplar 5.1k / 1.6k / 72, pine 110 / 56 / 36, boulder 112 / 28 / 8. Not benchmarked in a game yet.
- Wind is only the weight and a sample shader; nothing here has been measured for frame cost.

## Build and test

```sh
./build.sh            # needs machin; writes ./bocage
tests/cli.sh          # 32 checks, including a glTF validator and telemetry
```

Anonymous usage counts (version, OS, which verb ran) are sent unless you run `bocage telemetry --off` or set `BOCAGE_TELEMETRY=0`;
`bocage telemetry` prints exactly what would be sent.

## Licence

MIT, like [OpenGrass](https://github.com/javimosch/opengrass) (the grass that goes with it). See [LICENSE](LICENSE). The models you make are yours.
