# The VFX grammar

What a good effect is, written as numbers an agent can read, tune and check against the code it writes. It covers
how many layers an effect has, what each one does, and how each one moves, lives and fades. The art in the textures
comes second. Phát, 2026-10-24: "focus less on the individual art itself and based on code".

```bash
python3 tools/evfx grammar [preset ...]   # every layer: its role and numbers, and what breaks the grammar
python3 tools/evfx study [--write]        # what openly published Roblox effects do, per role
python3 tools/evfx serve                  # the local studio: http://127.0.0.1:8765
```

## The studio

`evfx serve` runs a local page (127.0.0.1 only) for each effect that has a beat sheet. It shows:
- the effect looping, at real speed or 4× slower;
- its layers in the grammar's numbers, with every out-of-range value marked;
- the knobs from `tools/evfx/variants.py`: `vary`, `drag`, `size`, `life`, `count` and `exits`.

Move the knobs and press Render to see a variant beside the effect as built, with the changed numbers highlighted.
Keep or Drop appends the pick, with its knobs and the measures they moved, to `tools/evfx/picks/<preset>.json`.
Those files are the calibration evidence that sets the ranges. The studio never edits a preset. Its pages are the
templates in `tools/evfx/web`, for anyone to extend.

## Layers and roles

Every emitter or shell is a layer with one role. A role comes from the first of these that applies:

1. the beat sheet's `roles`;
2. the layer's name (`grammar.json` `names`; presets name emitters by role);
3. its numbers.

| Role | Job | Blend |
|---|---|---|
| core | the white-hot centre of the hit, on for 2 to 6 frames, on top | additive |
| glint | a crisp flare, star or ray fan on the hit, or a telegraph before it | additive |
| glow | a soft additive disc around the core or behind a shape: light, not mass | additive |
| base | the one readable silhouette of the beat: a flipbook, a ring, a shell | either |
| volume | fullness behind the base: smoke, a wider spread | normal |
| dark | value contrast: a dark halo, ink, a shadow behind the bright layers | normal, dark |
| shards | direction and snap: stretched sparks that explode and stop | additive |
| dust | tiny points over everything for scale and sparkle; calm, lingering | additive |
| debris | heavy chunks thrown by the hit: gravity, they land | normal |
| ground | ties the beat to the floor: rings, decals, dust rings | either |

These are plan §4a's roles plus glow. §4a's sparks are split three ways, because their numbers differ: shards stop
in a fraction of a second, dust drifts for seconds, and debris falls. Ground comes from the Lotus layer map.

## The measures

Each layer is read from what the builder actually built and the runtime played (the timeline), not from the preset
source. So every helper, default and multiplier is already applied.

| Measure | What it is |
|---|---|
| `count` | particles emitted |
| `delay` | seconds after the effect starts |
| `life` | mean lifetime, seconds |
| `vary` | longest lifetime over the shortest |
| `stop` | seconds until drag cuts the speed to a tenth (Roblox's `Drag` halves it every 1/`Drag` s) |
| `reach` | how far a particle travels in its life, in bodies (a character is 5 studs) |
| `spread` | spread angle, degrees |
| `size` | its largest size, in bodies |
| `grow` | end size over start size (0 shrinks to nothing) |
| `fade` | share of its life before it is half transparent |
| `solid` | how opaque it gets at most |
| `light` | `LightEmission` (1 is additive, 0 normal) |
| `z` | `ZOffset` |
| `exit` | how it leaves: `cut` (gone while still seen), `fade`, `shrink`, `dissolve` (a one-shot flipbook eroding away, read from the texture's own frames) or `disperse` (fades while it grows: smoke, an air gust) |
| `tail` | share of its life spent leaving |
| `leave` | seconds it takes to leave |
| `pop` | how much of it is still visible on its last frame (0 clean, 1 vanishes whole) |
| `end` | seconds after the start that its last particle is gone |

**Exits** (Phát, 2026-10-24: "they just disappear so abruptly ... a flash and quick, an air gust and slowly"). Each
role lists the ways it may leave (`exits`) and ranges for `leave`, `tail`, `pop` and `end`:
- a core cuts or fades in a frame or two;
- shards shrink;
- base shapes dissolve over at least 0.12 s;
- dust lingers to 0.8 s or later and fades;
- volume and ground disperse over 0.4–2 s.

The v4 hits broke these rules: their rings, base and smoke dissolved in about 4 frames, then sat blank for the last
30% of their life, and everything was gone by 0.65 s.

Sizes are in bodies rather than relative to the effect, because effects are made to sit on a character. It also
lets an effect with no base layer compare with one that has.

## Curves and exits

A layer's `size`, `transparency` and `squash` (and a trail's width) can be a **named-ease curve** instead of
hand-written keypoints (`src/Plugin/Shared/Curves.luau`):

```lua
transparency = { from = 0, to = 1, ease = "inCubic", hold = 0.5, envelope = 0.05 }
```

- **`hold`:** the share of the life before the curve starts moving. "Hold, then fade" is one line.
- **Eases:** `linear`; `in`, `out` and `inOut` × `Sine`, `Quad`, `Cubic`, `Quart`, `Expo`, `Circ`, `Back`; `steps4` to
  `steps12` for the on-twos look.
- **How it builds:** the builder samples a curve into at most 20 keypoints, Roblox's limit. Raw keypoint lists and
  numbers still work, so every existing preset builds exactly as before.

A layer's **`exit`** picks how it leaves, by role:

| Exit | For | What it does |
|---|---|---|
| `flashCut` | core | holds, then gone fast in its last 40% |
| `snapShrink` | shards | holds its peak size, then shrinks to nothing |
| `holdFade` | base, glint, dark, dust | holds half its life, then fades (`inCubic`) |
| `gustDisperse` | volume, ground | thins slowly from 30% while it grows 1.35×, and lives 1.5× longer |
| `sinkFade` | debris | solid until its last 15%, then fades |

## Curve files

A curve editor writes `curves/<kit>.json` beside the kit (the plugin reads `ServerStorage.EasyVFX_Curves`, the evfx
tools `curves/` in each `EVFX_KITS` directory):

```json
{ "kit": "fire", "preset": "fire_pit", "length": 3,
  "tracks": { "SmokeBurst/SootPlume": {
    "pacing": { "keys": [{ "t": 0.45, "v": 0, "ease": "outQuad" }, { "t": 0.6, "v": 1, "ease": "hold" }, { "t": 1, "v": 0 }] },
    "lifetime": { "value": [1.1, 1.5] } } } }
```

- A track is a kit layer and a part's `name` (or the layer alone for all its parts); a property is the part's own
  field name, or `pacing`. It holds `keys` or `value`; `reference` is a guide line the editor draws and EasyVFX
  ignores.
- A key's `ease` shapes the segment to the next key: `hold`, `linear` or a named ease above.
- `pacing` is in seconds of effect time and 0 to 1 of the part's peak (a stream's `rate`, a burst's count spread
  over the window). The part streams from where the curve leaves 0 to where it returns: `delay` and `streamFor`
  come from the curve, its rate over the window is a `RateSequence`. A curve that never leaves 0 leaves the part out.
- Other properties are over the particle's life (0 to 1) or a number, and replace the kit's. A string `value`
  (a texture key in `pack`) is copied as it is. `color` may hold `stops`: `[{ "t": 0, "color": "#FFE1A0" },
  { "t": 1, "color": "#B9211C" }]` over the particle's life, built into a ColorSequence at those times (the first
  pulled to 0 and the last to 1, at most 20). A colour anywhere may be `"#RRGGBB"`; the tokens `p`, `s`, `w`
  and the rest keep their meaning.

## One clock per effect

Every delayed emit, light or beam pulse, shell and shape of a play now runs on the runtime's effect driver. A
hit-stop pauses all of it together and also freezes the live particles (`TimeScale` 0), then gives back each
emitter's own time scale. This fixes the old desync, where a hit-stop paused shells but not particle delays. An
effect's root may carry `VFX_TimeScale` (0.05–4) to play the whole effect slower or faster.

## Where the ranges come from

`tools/evfx/grammar.json` gives each role a range for each measure, a `source` saying why, and `open`: the middle 70%
of what open effects do. The three sources are weighed this way:

1. **References for taste:**
   - Lotus and Frigid Rush ([dissection](refs/dissection-lotus-frigid.md), [layers](refs/lotus-layers.md));
   - Genshin ([study](refs/genshin-vfx.md)).

   They set the core's 2–6 frames, the lingering dust and the lifetime spread of about 2×.
2. **Open Roblox effects for craft:** `evfx study` reads the emitter settings of 50 openly published effects
   (`grammar.json` `openSources`: Roblox's own kits, the DevForum's ImpactVFX and others). The numbers only, never a
   texture. It sets the physics the references can't show: how long smoke and debris live, how hard drag stops
   sparks, gravity, `LightEmission` on smoke. These effects are common practice, not the target. So where they differ
   from the references, as when their glows hold 0.2–0.9 s, the references win. Their emit counts come from scripts,
   so `count` comes from plan §4a instead. The dataset stays in `.cache/vfxstudy`.
3. **Phát's picks:** variants he keeps or drops become ranges that win over both (to come).

## Structure

- **Depth order:** `ZOffset` should not decrease from dark through volume, glow, base, debris, shards and dust to
  glint and core. Ground and shells lie on their own surfaces.
- **Layers per beat:** 3 to 6 for a short hit. Lotus stacks 4 to 9.

Pacing is the [beat judge](agentic-loop.md#beats)'s job: beats, flashes and the move's timing from the motion bible.
The grammar is each layer's numbers.

## What it says today

| Preset | Out of the grammar |
|---|---|
| `impact_v4` | 4: embers' lifetimes too even, an opaque ink, shards drawn over embers, a one-layer tail |
| `slash_v4` | 3: embers too even, shards over embers, a two-layer scatter beat |
| `ground_slam_v4` | 4: embers too even, a slightly oversized flare, an opaque volume, shards over embers |
| `bloom_strike` | 20, among them a 0.2 s core on the seed, an opaque dark halo, grass with no role of its own |

No preset is changed here.
