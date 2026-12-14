# Briarwake project handoff

## Product direction

The long-term goal is a standalone Windows 5v5 jungle-first MOBA for Steam. The immediate priority is a responsive, stable local match. The player risks time spent clearing a dangerous camp while the rival can defend, invade or push. Test the opportunity cost of giving up lane XP in exchange for jungle drops and scroll ingredients. Keep the high-angle low-poly 3D presentation and legible RTS interface.

Phase 4 runs in Godot 4.7.2 Standard with GDScript. The standalone HTML is a convenient offline preview. No network server, accounts, matchmaking, Steamworks connection or persistent progression exist yet. The private reference is the supplied X3 v3.99K map by Wooj and VidoQ. Review the map-derived data, names, art and all licenses before commercial distribution. Do not assume clearance for Steam.

## Code and data

- `project.godot` launches `Arena.tscn`. The Arena node exports the tuning fields. `scripts/arena.gd` owns input, camera, match lifecycle and audio cues.
- `scripts/rules.gd` owns combat, loot, stats, waves, objectives, bot, win conditions and time. The six hero choices use indices 0–5, the rival uses 6, and neutral units use team 2. `heroes[0]` and `heroes[1]` are hardcoded in many places. Call `release_targets()` when discarding a simulation.
- `scripts/nav.gd` runs AStarGrid2D on the 384 × 384 cells of `art/walk.bin`. The grid starts at (−14336, −12288). The camera crop starts at (−12288, −9856). `FORTS` and `CAMP_SPOTS` in the rules are in world coordinates. See README.md for map scale.
- `scripts/painter.gd` projects the map into a 1440 × 810 interface and places articulated mesh parts. `scripts/scene3d.gd` manages native meshes, a reusable actor pool and an orthographic camera. `scripts/sound.gd` synthesizes audio. Current poses use procedural transforms on separate limb meshes.
- `tools/forge.py` creates `art/arena.bin`. `tools/chart.py` creates `art/chart.png`. Both work offline using the included data. Keep terrain, walkability, minimap and structure positions aligned when editing the layout. The source archive and extraction process are outside this project.
- `tools/web/build.py` translates the limited GDScript subset used in rules and painter. It regenerates two ignored JS files and embeds data into a single HTML file one directory above the project. Edit the .gd sources, then rebuild. Native-only GDScript constructs may need translator support. The WebGL and software renderers, controls, pathfinding, audio and RNG have separate JS implementations. A seed does not guarantee identical results across runtimes.

## Reproduce the checks

Run these commands from the extracted folder. Substitute the Godot executable's full path if needed.

```sh
godot --headless --import
godot --headless -s tests/check.gd
godot --headless -s tests/controls.gd
godot --headless -s tests/orders.gd
godot --headless -s tests/roster.gd
godot --headless -s tests/scene.gd
godot --headless --export-pack "Windows Desktop" ../Briarwake.pck
godot --headless --main-pack ../Briarwake.pck --quit-after 6
```

The rules test runs 187 checks including unit selection, income, skill points, stock, scroll combinations, inventory, stats, auras, placement, routes, projectiles and timeout. Controls cover 27 native input checks. The orders suite covers 73 checks for sight, spell validation, staff use, tower attacks and all six hero layouts. Roster simulates the opening Ogre Warrior hunt for each hero. Scene exercises the native UI and actor pool over multiple frames. Inspect console output for script errors as well as exit codes.

For optional asset changes and the portable preview use Python 3.10+ with the standard library. The preview test uses Node 24 and `@napi-rs/canvas`. Install that package in a separate development directory above the extracted folder if needed. Only run the first two commands when rebaking art.

```sh
python tools/forge.py
python tools/chart.py
python tools/web/build.py
node tools/web/check.cjs
```

Set BRIAR_FRAMES=1 before the Node check to save rendered frames beside the HTML. The harness exercises the embedded preview via software rendering. It does not verify desktop WebGL, input latency, real audio or Windows display scaling.

## Phase 4 data and priorities

- The map's ability hotkeys determine ROWS. The four skills use Z, X, C and V. O opens learning. The B key only trains attributes in that panel. Shops open from a merchant. Keep direct pickup, unit selection and cast targeting separate.
- The rules use pending for cursor selection and queued for out-of-range casts. Check visibility and validity before spending mana. Images for fog are built by scripts/fog.gd and tools/web/fog.js. Both use the 64-unit walk grid, a cached mask for structures, a memory layer and dynamic allied sight. Update both implementations together.
- Targeted staff casts follow the live unit across the four-second channel. The 90-second cooldown and radial sight are prototype settings. Compare visual timing with footage when available.

- The in-game card reads ITEMS, STOCK, VENDORS and RECIPES in scripts/rules.gd. An item row stores name, atlas tile, Strength, Agility, Intelligence, armor, damage, description, price, HP, mana, haste, HP regeneration, mana regeneration, evasion, type and source key. Type 1 applies immediately and type 2 marks scrolls. Update RECIPES.md when changing stock or costs.
- The hero uses a live native SubViewport with its own camera. The portable preview uses a separate mesh pass. Keep selection and attack focus independent. A click for inspection must preserve the current order. Inventory always belongs to the player.
- The original map supplied 137 neutral coordinates. Keep them fixed. Implement the missing access mechanics for the 31 sealed spawns before adjusting the navigation mesh. Ordinary neutrals do not give XP. Lane kills award proximity XP and hero last hits earn gold.
- Compare visual scale, command timing, combat animations and shop flow against playable footage when available. Verify item effects, inherited statistics, actual desktop WebGL, Windows audio and display scaling. Time the first lane wave, first drop and first scroll combination in a normal match.
- Before adding multiplayer, replace hardcoded hero array references with stable entity IDs, separate player commands from the simulation and test simultaneous last hits and pickups with server authority. The present rival match runs locally.
