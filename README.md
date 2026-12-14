<div align="center">

# EasyVFX

Visual effects for Roblox Studio, made without code.

[![CI](https://github.com/VuxSussy/EasyVFX/actions/workflows/ci.yml/badge.svg)](https://github.com/VuxSussy/EasyVFX/actions/workflows/ci.yml)
[![Latest release](https://img.shields.io/github/v/release/VuxSussy/EasyVFX)](https://github.com/VuxSussy/EasyVFX/releases/latest)
[![License: MIT](https://img.shields.io/badge/license-MIT-green)](LICENSE)
[![Roblox Studio plugin](https://img.shields.io/badge/Roblox%20Studio-plugin-00A2FF)](#installation)
[![Luau](https://img.shields.io/badge/written%20in-Luau-2C2D72)](https://luau.org)

[Installation](#installation) · [Usage](#usage) · [Effects](#effect-library) · [HD textures](#hd-textures) · [Scripting](#scripting-api) · [Development](#development) · [Docs](#documentation)

![Six HD effects playing](docs/demo-hd.gif)

<sub>Six HD effects at half speed. The EasyVFX runtime played them in a simulated environment (Lune) and Blender Cycles re-rendered every frame, so this is an approximation, not a Roblox screen recording. The rocks are green because the simulated ground is grass.</sub>

</div>

## About

EasyVFX is a Roblox Studio plugin for people who don't write code. Select an object, click an effect, adjust its colors and sliders, and choose when it plays. Each effect is one invisible Part you can move, copy or delete like any other, and select again later to keep editing.

- 45 built-in effects: slashes, impacts, projectiles, auras, portals, elements and weather.
- A Create tab that builds new effects from blocks and shares them as short codes.
- HD textures rendered in Blender, uploaded and switched on by default.
- Effects play on each player's device. The server sends one small RemoteEvent per trigger.
- Six triggers: always on, repeat, touch, click, key E and script.
- A scripting API, attribute-driven animation and cues in Eclipse Animator's event format.
- Interface in English and Vietnamese that follows Studio's light or dark theme.

![EasyVFX in Roblox Studio](docs/studio-showcase.png)
<sub>A real Roblox Studio screenshot: Crescent Slash, Ground Slam, Explosion, Tornado, Lightning Strike and Charge Up playing at once.</sub>

<details>
<summary>Every preset at its busiest moment</summary>

![Every preset, rendered headless](docs/evfx-sheet.jpg)
<sub>Rendered from runtime data by `tools/evfx` (see [docs/agentic-loop.md](docs/agentic-loop.md)). An approximate preview, not a Roblox screenshot.</sub>

</details>

## Installation

Download `EasyVFX.rbxmx` from the [latest release](https://github.com/VuxSussy/EasyVFX/releases/latest), or use `build/EasyVFX.rbxmx` from this repo. Then install it one of two ways.

**Plugins folder (recommended)**

1. In Roblox Studio, open the **Plugins** tab and click **Plugins Folder**.
2. Copy `EasyVFX.rbxmx` into that folder.
3. Restart Studio. An **EasyVFX** button appears in the Plugins tab.

**Save as Local Plugin**

1. Drag `EasyVFX.rbxmx` into the Studio window.
2. Right-click the `EasyVFX` Script in the Explorer, choose **Save as Local Plugin…**, then delete the copy from your game.

The first time you open the plugin, a 3-step guide walks you through it. You can skip the guide and replay it later from **Help**.

## Usage

| Step | What to do |
|---|---|
| 1. Pick a spot | Click a Part, a Model (such as a character) or an Attachment. With nothing selected, the effect goes where the camera is looking. Selecting a Baseplate or any very large part counts as the ground. |
| 2. Add an effect | In the **Library** tab, search by name ("slash", "lightning") or filter by category, then click a card. The effect is added at once, and **Ctrl+Z** undoes it. |
| 3. Customize | The **Customize** tab opens. Set the **Main** and **Second** colors by clicking a swatch or typing a hex code such as `#FFAA00`, then drag **Size**, **Amount**, **Speed**, **Lifetime** and **Glow**. |
| 4. Choose a trigger | **Always on**, **Repeat**, **On touch**, **On click**, **On key E** (a ProximityPrompt) or **From a script**. |
| 5. Try it | **Preview** plays the effect in Studio. Press **Play (F5)** to run it in game. |

Each effect is a Part named `VFX_…`. The panel starts in English, and the **VI** button switches it to Vietnamese.

To keep an effect you use often, choose **Advanced → Save to Favorites**. Favorites sit at the top of the Library tab and can be re-added with one click.

### Effect library

Effects are grouped by what they're for. With **All** selected, each group gets its own section. A second row of chips filters by look, for example **Dark Fantasy**.

| Category | Effects |
|---|---|
| Slashes | Crescent Slash, Slash Flurry, Weapon Trail, Lightning Slash, Shadow Slash† |
| Impacts & Explosions | Hit Impact, Ground Slam, Explosion, Shockwave, Impact Frame, Blood Burst†, Soul Release† |
| Projectiles, Beams & Dashes | Fireball, Energy Blast, Laser Beam, Lightning Strike, Flash Step |
| Auras & Buffs | Power Aura, Charge Up, Energy Shield, Energy Orb, Heal, Level Up, Sparkles, Soft Glow, Glowing Outline, Necrotic Aura† |
| Circles & Portals | Magic Circle, Portal, Wind Vortex, Void Rift†, Cursed Sigil† |
| Elements | Fire, Smoke, Frost, Fountain, Tornado, Soul Flame† |
| Environment | Rain, Snow, Fireflies, Ground Fog, Confetti, Bubbles, Ash & Embers† |
| My Effects | Effects you build in the Create tab |

† Dark Fantasy style. [docs/dark-fantasy-vfx.md](docs/dark-fantasy-vfx.md) covers the research behind these and where to find more VFX material you're allowed to use.

### Building your own effects

The **Create** tab builds an effect from blocks: slash, ring, burst lines, spiral, flash orb, lightning, projectile, crater, flying rocks, sparks, smoke, embers, aura, light, camera shake and impact frame.

Each block takes a color (main, second, white or void), an optional dark style with a black body and a bright edge, a delay, a size and an amount.

**Save** adds the effect to the library under **My Effects**, where it's available in every place and tunes like any preset. **Save & add to game** also places it right away.

**Share** gives you a code (`EVFX1:…`) that a friend can paste into **Import**. Imported codes are checked: unknown blocks are rejected and every number is clamped.

Each placed effect stores its own definition in `VFX_CustomDef`, so it stays editable when the place is opened on another computer.

![A custom effect made in the Create tab](docs/custom-effect-studio.png)

## How the effects stay sharp

Roblox's built-in textures are soft, so EasyVFX draws the sharp parts of each effect with geometry instead of images.

| Piece | How it's made | Used in |
|---|---|---|
| Ring | 4 curved Bezier Beams (CurveSize = r·4/3·tan(π/8) ≈ 0.5523r), white core and colored rim, expanding and fading | shockwaves, ring tunnels, magic circles |
| Slash | A crescent ribbon of curved Beams, sharp at both ends, thick near the head, with a fading tail, sweeping an angle | slash, slash flurry |
| Lines | Needle streaks pointed at both ends, shooting out in a sphere, a ring, up or forward | impact, ground slam, aura |
| Bolt | Zig-zag lightning that reshapes about every 0.05 s and flickers | lightning |
| Orb | A Neon or ForceField part that grows and fades (balls, pillars, beam cores) | explosion, level up, energy blast |
| Crater / Debris | Rocks that burst up in a ring and sink, and rocks thrown on a ballistic path, colored and textured like the ground below | ground slam, explosion |
| Spiral | Helix strands that climb and twist, tapered at both ends | tornado, charge up |
| Projectile | A Neon or ForceField head flying along a Bezier arc with a tapered trail, firing its hit layers at the end. `Tail = "Trail"` swaps the beam chain for a Roblox `Trail` whose length follows its speed (`TrailTime`). `Halo = false` drops the ForceField shell around the head. | fireball |
| Shake | Smooth-noise camera shake with distance falloff, on clients only and never on the editor camera | fireball, ground slam, explosion, lightning, impact frame |
| Impact | An anime impact frame: a few frames of Flash, Mono or Invert color correction, never stacked | fireball, impact frame |
| Whirl | A tilted disc of tapered brush-stroke arcs spinning at different speeds. `Strands` splits each stroke into thin lines. | wind vortex |
| Streak | A straight dash line that wipes in and erodes from the tail, with an optional dark afterimage (Smear) | flash step |
| Crackle | Short electric zig-zags that jump along a crescent or around a point, reshaping and flickering | lightning slash, flash step |

Chained beams don't use `FaceCamera`, because each beam would turn on its own and leave a notch at every joint. The runtime turns the shared attachments toward the camera every frame instead, so a slash, ring, spiral or trail draws as one seamless ribbon. Sparks use a square texture stretched along their velocity (`VelocityParallel` + `Squash`) with `LightEmission = 1` for additive glow.

[docs/sharp-vfx.md](docs/sharp-vfx.md) has the full set of rules with Studio screenshots. [docs/vfx-studio-analysis.md](docs/vfx-studio-analysis.md) explains how the VFX Studio plugin works and which of its ideas EasyVFX re-implemented.

> [!TIP]
> Click **Add Bloom to Lighting** (in Advanced or Help) to make Neon parts and glowing streaks stand out.

## HD textures

The geometry-only effects (v1) are sharp but rough. Next to reference art (a yellow, red and purple slash trio, an energy blast and a ground slam), they fall short in five ways. The HD version (v2) adds that detail with textures rendered in Blender.

| Reference art has | v1 (geometry only) | v2 HD (Blender textures) |
|---|---|---|
| A slash body made of many thin strands with varied brightness | One flat-colored ribbon | Strand detail from stretched Noise in a Blender shader |
| A frayed, dissolving tail and a ragged inner edge | Smooth edges that disappear abruptly | Every strand ends at a different length, and a 16-frame flipbook dissolves with noise |
| A hot outer edge with a tight glow | No glow and an even core | Hot rim and soft glow baked into the texture, with additive LightEmission |
| A very fast white flash, then color, then nothing | A fixed color that lingers | Color over life from white to the main color to the second color in about 0.35 s |
| Sparkles scattered along the arc | Sparks from the center | Sharp 4-point stars along the arc, plus sparks |

![Nine effects compared](docs/compare-grid.png)

<details>
<summary>More comparisons</summary>

![Timeline comparison](docs/compare-slash-timeline.png)
![HD slash flurry](docs/hd-flurry.png)

</details>

<sub>These are Blender Cycles renders of the data the EasyVFX runtime produces (`tests/snapshot.luau` → `tools/blender_preview.py`). The script re-simulates particles from their Roblox properties: speed, drag, size and transparency over life, flipbooks and quad orientation. They are approximations, not Roblox screenshots.</sub>

### HD is on by default

The plugin ships with the HD pack already uploaded to Roblox as 13 public image IDs in `src/Plugin/Shared/DefaultAssets.luau`, so new effects are HD from the start. To upgrade effects made earlier, use **Library → HD quality → Apply to all effects**. The plugin remembers if you turn HD off, and **Turn on HD (built-in pack)** brings it back.

With HD on, 8 presets get dedicated HD layers: Crescent Slash, Slash Flurry, Hit Impact, Ground Slam, Explosion, Lightning Strike, Energy Blast and Shockwave. Every other preset swaps Roblox's soft built-in textures (star, glow, square streak) for the sharp ones. Turning HD off returns effects to the basic version without losing anything.

HD slashes are flat particles (`VelocityPerpendicular`). If the arc points the wrong way in Studio, adjust the **Rotation** slider in the Customize tab.

![v1 vs HD](docs/hd-default-compare.png)
<sub>Real Roblox Studio: basic (left) and HD (right) Crescent Slash, slowed 6x, and Smoke.</sub>

### Making hits feel heavy

Heavy hits freeze for a few hundredths of a second, kick the camera and punch the FOV, with a hard white hit spark held for 2–3 frames. [docs/impact.md](docs/impact.md) covers the research and the tools.

![v3 textures](docs/hd-pack-v3.png)

### What's in the pack

![HD texture pack](docs/hd-pack.png)

| Texture | Used for |
|---|---|
| `slash_arc` (1024², fibrous crescent) | HD slash body |
| `flip_slash` (4×4 flipbook) | Slash appearing, then dissolving |
| `flip_impact`, `flip_smoke`, `flip_electric` (4×4) | Spiky impact burst, dust and smoke, electric crackle |
| `ring_wave` | Noisy ground shockwave ring |
| `spark_star`, `spark_streak`, `glow_soft` | Twinkles, sparks, soft glow |
| `slash_fiber`, `slash_clean`, `slash_glow`, `slash_core` | Straight strip textures for Beams, Trails and meshes |
| Meshes `EVFX_Mesh_SlashWide`, `SlashThin`, `SpinRing` | UV-mapped 3D slashes for [Blender meshes](#using-blender-meshes) |

![Blender render of the slash layers](docs/hd-slash-colors.png)
<sub>Blender look-dev render: glow, strands, core and stars in three colors, matching the reference art.</sub>

### Using your own copy of the textures

This step is optional.

1. In Studio, choose **File → Import 3D**, pick `pack/EasyVFX_Pack.fbx` (also attached to each release) and click **Import**. Studio uploads the textures embedded in the file.
2. In the plugin, open the **Library** tab and click **Scan pack** on the **HD quality** card. The plugin finds the `EVFX_Tex_*` parts, reads their image IDs and updates every effect.
3. Delete the imported model if you like. The image IDs are saved in the plugin settings, so other places can use them right away.

Import 3D sometimes doesn't assign textures. If Scan pack finds no IDs, upload the `pack/textures/` folder with **Asset Manager → Bulk Import**, click **Paste IDs** and enter one pair per line, such as `slash_arc = 1234567890` (the name is the file name without `.png`). HD needs at least `slash_arc`.

### Regenerating the pack in Blender

The script is plain Python for Blender 4.2+ or 5.x, with no add-ons:

```bash
blender -b -P blender/make_vfx_pack.py -- --out ./pack            # render the whole pack + FBX
blender -b -P blender/make_vfx_pack.py -- --out ./pack --only slash_arc,flip_slash --samples 64
```

You can also open the file in Blender's **Scripting** tab and click **Run Script**. The look lives in `slash_shape()`: thickness, strand length (`fib_n`), tail fraying (`tail`) and the inner edge (`reach`). Change the numbers and re-run to get your own style.

### Using Blender meshes

Put a MeshPart, such as a slash exported from Blender, inside a `VFX_…` Part and give it the attribute `VFX_Mesh = true`. When the effect plays, the runtime copies the mesh, then scales, spins and fades it. Optional attributes are `Scale0` (default 0.6), `Scale1` (1.4), `SpinDeg` (Vector3, default 0,90,0), `AnimDuration` (0.5 s), `EmitDelay` and `BaseTransparency`. Set the source mesh's `Transparency = 1` so it stays hidden until it plays.

## Performance

These choices follow advice from the Roblox DevForum, linked under [References](#references).

- Effects run on each player's device. When the server triggers one (touch, click, key E), it sends one small RemoteEvent and each client builds and animates the effect itself. The server creates no instances, and no moving parts cross the network.
- Repeating effects run entirely on the client and use no bandwidth.
- When a player picks low graphics, particle, needle and rock counts drop (`EasyVFX.Quality`).
- Temporary pieces live in the Camera with `Archivable = false`, `CanCollide/CanTouch/CanQuery = false` and no shadows. They're never saved with the place and never block gameplay raycasts.
- One animation loop drives every effect, with no tweens or threads per piece. Flying rocks follow trajectories computed by hand instead of physics.
- Emitter Rate is capped at 400, with at most 64 rocks or needles per layer.
- Effects use the community attributes `EmitCount`, `EmitDelay` and `EmitDuration`, so EasyVFX effects work with other Emit plugins and theirs work here.

## Scripting API

The plugin installs three objects into your game once, when you add your first effect:

| Object | Location | Role |
|---|---|---|
| `EasyVFX` (ModuleScript) | ReplicatedStorage | Runtime that plays effects, plus the API |
| `EasyVFXServer` (Script) | ServerScriptService | Wires up touch, click and key E triggers |
| `EasyVFXClient` (LocalScript) | StarterPlayerScripts | Plays effects on each player's device and runs loops |

```lua
local EasyVFX = require(game.ReplicatedStorage.EasyVFX)

EasyVFX.Play(workspace.Sword.VFX_CrescentSlash)              -- play in place (server: plays for everyone)
EasyVFX.Play("VFX_Explosion", CFrame.new(0, 5, 0))           -- play a copy somewhere else
EasyVFX.SetEnabled(workspace.Torch.VFX_Fire, false)          -- turn always-on layers off
EasyVFX.BindAnimation(animationTrack, character)             -- play effects at animation markers
```

The **From a script** trigger shows a line with the correct path, ready to paste. Every effect setting is stored in the Part's `VFX_*` attributes, which you can edit in the Properties window.

### Animating properties with attributes

Any instance inside an effect can carry a `NumberSequence` attribute named `<Property>Sequence`, such as `TransparencySequence`, `BrightnessSequence`, `Width0Sequence` or `ScaleSequence` (part `Size` or `Model:ScaleTo`). When the effect plays, that property follows the curve over `EmitDuration` (or the emitter lifetime, `AnimDuration`, or 1 s), then returns to its value. Other Roblox emit tools use the same convention, so effects made with them play here too.

## Integrations

### Eclipse Animator

EasyVFX writes cues in Eclipse Animator's own event-track format. You or an AI agent can make an animation with effect cues, adjust the timing in Eclipse and export it as an asset. In game, `EasyVFX.BindAnimation(track, character)` plays the cues from `EasyVFX` and `EclipseVFX` keyframe markers, including shapes, shakes and impact frames. [docs/eclipse-animator.md](docs/eclipse-animator.md) covers the flow and the format.

### Claude Code

`claude/easyvfx` is a Claude Code plugin for making effects with these tools. `/easyvfx:effect` takes one effect from its story to the final picks, calling `easyvfx:story`, `easyvfx:components`, `easyvfx:preview` and `easyvfx:texture` along the way. [Its README](claude/easyvfx/README.md) explains how to load it.

## Interface

The panel was designed with the [UI UX Pro Max](https://github.com/nextlevelbuilder/ui-ux-pro-max-skill) skill, using the *Minimalism & Swiss Style* design system and the *Developer Tool / IDE* palette: slate surfaces, green action buttons and dense dashboard spacing.

- English and Vietnamese (the VI/EN button), following Studio's light or dark theme.
- Every input has a visible label and hint, and you can type an exact number next to each slider.
- **Advanced** starts collapsed so beginners see less at once, and the 3-step guide can be skipped.
- A message after every action, two clicks to confirm a delete, and Ctrl+Z for everything.
- No emoji icons, and 120–180 ms hover transitions.

## Development

### Code layout

```
src/Plugin/
  init.server.luau        plugin: toolbar, dock panel, inserting effects, undo, runtime install
  Shared/Presets.luau     45 presets (plain data), categories and styles
  Shared/Custom.luau      "My Effects": blocks, validation, share codes, registration
  Shared/EclipseBridge.luau  writes Eclipse Animator event tracks (EclipseEvents + markers)
  Shared/Builder.luau     preset + settings -> instances (updated in place, no flicker)
  Shared/Strings.luau     English / Vietnamese text
  Runtime/EasyVFX.luau    runtime: emit, Ring/Slash/Lines/Bolt/Orb/Debris/Crater, triggers
  Runtime/EasyVFXServer.server.luau, EasyVFXClient.client.luau   (disabled in the plugin, enabled when installed)
  UI/Theme.luau, Components.luau, App.luau
blender/    make_vfx_pack.py (builds the HD pack: textures, flipbooks, meshes, FBX)
pack/       pre-rendered HD pack: EasyVFX_Pack.fbx + textures/*.png
tests/      run.luau (builder+runtime), ui.luau (clicks through the whole GUI), snapshot.luau (exports runtime data),
            timeline.luau (records every frame of a play, for tools/evfx)
tools/      evfx/ (headless strips, audit, selftest), blender_preview.py, view_textures.py, check.sh
```

### Toolchain

Tools are pinned in `rokit.toml`: [Rojo](https://github.com/rojo-rbx/rojo) 7.7, [Lune](https://github.com/lune-org/lune) 0.8, [luau-lsp](https://github.com/JohnnyMorganz/luau-lsp) 1.69 and [selene](https://github.com/Kampfkarren/selene). Install them with [Rokit](https://github.com/rojo-rbx/rokit), then download the Roblox type definitions once for the type check:

```bash
rokit install
curl -fsSL -o globalTypes.d.luau https://raw.githubusercontent.com/JohnnyMorganz/luau-lsp/1.69.0/scripts/globalTypes.d.luau
```

### Building and testing

```bash
rojo build default.project.json -o build/EasyVFX.rbxmx   # build the plugin
lune run tests/run.luau        # 1752 checks: every preset (Basic and HD), shapes, custom effects and share codes
lune run tests/ui.luau         # 1204 checks: every button, tab, slider, trigger, the HD card and the Create tab
tools/check.sh                 # all of the above + strict type check (what CI runs)

# Headless previews and the audit (pip install -r tools/evfx/requirements.txt)
python3 tools/evfx strip slash                 # 11 moments, close and far
python3 tools/evfx diff slash@HEAD slash       # before and after, with scores
python3 tools/evfx audit --check               # gates against tools/evfx/baseline.json

# Blender previews from runtime data (pip install bpy, or run with blender -b -P)
lune run tests/snapshot.luau snap.json hd                       # or: basic / add "slash 2,4,6" for a timeline
python tools/blender_preview.py snap.json out/ pack/textures <Roblox built-in textures converted to png>
```

Tests run under Lune with real Roblox Instances from the reflection database, so a wrong property name or type fails. Engine functions (`Emit`, `Raycast`, GUI events) are mocked. Lighting and the real renderer still need a check in Studio.

### Releasing

1. Add a `## [x.y.z]` section to `CHANGELOG.md`. If the runtime changed, bump `Version` in `src/Plugin/Runtime/EasyVFX.luau`.
2. Run `tools/check.sh` and commit the rebuilt `build/EasyVFX.rbxmx`. CI fails if it's stale.
3. Tag and push with `git tag vx.y.z && git push origin vx.y.z`. The Release workflow re-runs every check and publishes `EasyVFX.rbxmx` and `EasyVFX_Pack.fbx`, using the changelog section as release notes.

## Documentation

| Document | Covers |
|---|---|
| [sharp-vfx.md](docs/sharp-vfx.md) | Rules for VFX that aren't blurry or pixelated, tested in Studio |
| [impact.md](docs/impact.md) | Hit-stop, camera kick, FOV punch and the v3 hit textures |
| [dark-fantasy-vfx.md](docs/dark-fantasy-vfx.md) | Research behind the Dark Fantasy presets |
| [eclipse-animator.md](docs/eclipse-animator.md) | Animations with effect cues, from prototype to asset |
| [agentic-loop.md](docs/agentic-loop.md) | Changing, measuring and comparing an effect from the terminal with `tools/evfx` |
| [vfx-grammar.md](docs/vfx-grammar.md) | Layers, roles and timing of a good effect, as numbers an agent can check |
| [texgen.md](docs/texgen.md) / [meshgen.md](docs/meshgen.md) | Textures and mesh shells generated from recipes |
| [cc0-library.md](docs/cc0-library.md) | The 327 CC0 textures in `pack/cc0` and where each came from |
| [plan-real-vfx.md](docs/plan-real-vfx.md) | Plan and status for the next round of VFX art |
| [vfx-studio-analysis.md](docs/vfx-studio-analysis.md) | How the VFX Studio plugin works and what EasyVFX re-implemented |
| [refs/](docs/refs/README.md) | Catalog of reference VFX, with licences |

## References

<details>
<summary>Sources used while building EasyVFX</summary>

- Roblox Creator Docs: [Particle emitters](https://github.com/Roblox/creator-docs/blob/main/content/en-us/effects/particle-emitters.md), [Beams (Bezier curve)](https://github.com/Roblox/creator-docs/blob/main/content/en-us/effects/beams.md), [Trails](https://github.com/Roblox/creator-docs/blob/main/content/en-us/effects/trails.md), [Explosion VFX tutorial](https://create.roblox.com/docs/tutorials/use-case-tutorials/vfx/use-particles-for-explosions)
- DevForum, client-side VFX: [Client-Sided VFX](https://devforum.roblox.com/t/client-sided-vfx/2792835), [VFX fire from client recommended?](https://devforum.roblox.com/t/vfx-fire-from-client-recommended-why-or-server-ok/3660009), [Remote events for effects](https://devforum.roblox.com/t/is-using-remote-events-to-play-effects-on-the-client-resource-efficient/3754781), [Optimize VFX at low graphics](https://devforum.roblox.com/t/how-to-optimize-vfx-and-retain-quality-at-low-graphics/2804870)
- DevForum, circles from Beams: [Creating a circular beam](https://devforum.roblox.com/t/creating-a-circular-beam/2436266), [Circle shape with Beam](https://devforum.roblox.com/t/circle-shape-with-beam/228156), [Beam ring tween](https://devforum.roblox.com/t/beam-ring-improvement/3980748)
- DevForum, EmitCount/EmitDelay convention: [Jad's Emit Plugin](https://devforum.roblox.com/t/dear-vfx-makers-i-present-to-you-jads-emit-plugin/1986838), [VFX Editor](https://devforum.roblox.com/t/vfx-editor-all-your-vfx-needs-in-one/3103467), [How can I emit particles properly](https://devforum.roblox.com/t/how-can-i-emit-particles-properly/3548786)
- DevForum, anime rocks and craters: [Rock Module](https://devforum.roblox.com/t/rock-module-v10-craters-explosions-and-more-effects/3041562), [Crater system](https://devforum.roblox.com/t/crater-system-by-frodev/2628508), [Anime VFX beginner guide](https://devforum.roblox.com/t/full-beginners-guide-on-scripting-animefighting-vfxvisual-effects-part-1/1610853)
- DevForum, mesh and Blender slashes: [Animated slash effects with Blender](https://devforum.roblox.com/t/how-to-make-animated-slash-effects-with-only-blender/1794034), [Animated Slashes 2.0](https://devforum.roblox.com/t/how-to-make-animated-slashes-20/1880010)
- Slash gradient, noise and dissolve: [Godot Slash Shader](https://godotshaders.com/shader/slash-shader/), [Unity VFX Stylized Ground Slash (Udemy)](https://www.udemy.com/course/unity-vfx-stylized-ground-slash/), [Realtime VFX – Sword Slash help](https://realtimevfx.com/t/sword-slash-help/9407)
- Flipbooks and textures in Roblox: [Create basic visual effects](https://create.roblox.com/docs/tutorials/curriculums/core/building/create-basic-visual-effects), [How to create VFX? (DevForum)](https://devforum.roblox.com/t/how-to-create-vfx/4029502), [LightEmission with black](https://devforum.roblox.com/t/when-coloring-particles-with-lightemission-1-to-black-they-become-transparent/2614320)
- Blender: [bpy on PyPI](https://pypi.org/project/bpy/)
- Design system: [UI UX Pro Max skill](https://github.com/nextlevelbuilder/ui-ux-pro-max-skill)

</details>

## License

EasyVFX is released under the [MIT License](LICENSE).
