# Project OPA handoff

## Product direction

Project OPA (Over Powered Arena; the code name was Briarwake) is a project code name. The long-term goal is a standalone Windows 5v5 jungle-first MOBA for Steam. The immediate priority is a responsive, stable local match. The player risks time spent clearing a dangerous camp while the rival can defend, invade or push. Test the opportunity cost of giving up lane XP in exchange for jungle drops and scroll ingredients. Keep the high-angle low-poly 3D presentation and legible RTS interface.

Phase 4 runs in Godot 4.7.2 Standard with GDScript. The standalone HTML is a convenient offline preview. No network server, accounts, matchmaking, Steamworks connection or persistent progression exist yet. The private reference is the supplied X3 v3.99K map by Wooj and VidoQ. Review the map-derived data, names, art and all licenses before commercial distribution. Do not assume clearance for Steam.

## Code and data

- `project.godot` launches `Arena.tscn`. The Arena node exports the tuning fields. `scripts/arena.gd` owns input, camera, match lifecycle and audio cues.
- `scripts/rules.gd` owns combat, loot, stats, waves, objectives, bots, win conditions and time. Team 0 is the Alliance and team 1 the Horde (`TEAM_NAMES`). Each side plays one hero, `TEAM_HEROES` = Brass Deacon (0, formerly Sky Assist) and Chieftain (5), for humans and bots alike. Heroes 1–4 and the old rival (6) are hidden but their data remains, and the `selected` option still lets tests try them. Neutral units use team 2. Every unit and ground item has a permanent `id`. Find the local hero with `player_hero()` or `is_player(u)` and other heroes with `team_heroes(team)` and `enemy_heroes(team)`. Never index `heroes[0]` or `heroes[1]` in game code. Options `team_size` (1–5), `bots` and `picks` set the roster. Call `release_targets()` when discarding a simulation.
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
godot --headless -s tests/multiplayer.gd
godot --headless -s tests/sight.gd
godot --headless --export-pack "Windows Desktop" ../ProjectOPA.pck
godot --headless --main-pack ../ProjectOPA.pck --quit-after 6
```

The rules test runs 190 checks including unit selection, income, skill points, stock, scroll combinations, inventory, stats, auras, placement, routes, projectiles and timeout. Controls cover 27 native input checks. The orders suite covers 73 checks for sight, spell validation, staff use, tower attacks and all six hero layouts. Roster simulates the opening Ogre Warrior hunt for each hero. Scene exercises the native UI and actor pool over multiple frames, including 5v5 matches. Multiplayer runs 36 checks for unit ids, rosters with and without bots, orders, seeded repeatability, missiles and data-driven ranges. Sight runs 21 checks for tree line of sight, solid forests, day and night ranges, troop collision and waves that never stall. Inspect console output for script errors as well as exit codes.

For optional asset changes and the portable preview use Python 3.10+ with the standard library. The preview test uses Node 24 and `@napi-rs/canvas`. Install that package in a separate development directory above the extracted folder if needed. Only run the first two commands when rebaking art.

```sh
python tools/forge.py
python tools/chart.py
python tools/sight.py
python tools/web/build.py
node tools/web/check.cjs
```

Set BRIAR_FRAMES=1 before the Node check to save rendered frames beside the HTML (the variable keeps its old name). The harness exercises the embedded preview via software rendering. It does not verify desktop WebGL, input latency, real audio or Windows display scaling.

## Phase 4 data and priorities

- The map's ability hotkeys determine ROWS. The four skills use Z, X, C and V. O opens learning. The B key only trains attributes in that panel. Shops open from a merchant. Keep direct pickup, unit selection and cast targeting separate.
- The rules use pending for cursor selection and queued for out-of-range casts. Check visibility and validity before spending mana. Images for fog are built by scripts/fog.gd and tools/web/fog.js. Both use the 64-unit walk grid, a cached mask for structures, a memory layer and dynamic allied sight. Trees in `art/sight.bin` block line of sight: each brush cell has a parent one step toward the viewer and is lit only if the parent is lit and not a tree. Sight reaches two trees deep so forest edges show, corner-to-corner trees seal diagonals, and forests start explored (dimmed, not black). `tools/sight.py` also closes forest gaps narrower than three cells: it plants trees under `fill` in `tools/valley.json` and closes those cells in `art/walk.bin`, never cutting off a region or camp. Rerun forge.py and chart.py after it. Sight ranges come from `SIGHT` by unit kind, with an 8-minute day/night cycle starting at dawn, so new heroes get the same rules automatically. Lane troops and heroes have collision radii (`body_size`, `separate()`). Update both fog implementations together.
- Targeted staff casts follow the live unit across the four-second channel. The 15-second cooldown matches the original map. Radial sight is a prototype setting. Every hero starts with `START_ITEMS` (Medallion of Courage and Staff of Teleportation). Pass `"start_items":[]` for an empty bag in tests. Ranged hero attacks are missiles at 900 units per second. Always call `merge(dict,true)` in rules.gd: without `true`, Godot keeps old keys, while the web build overwrites them. Compare visual timing with footage when available.

- The in-game card reads ITEMS, STOCK, VENDORS and RECIPES in scripts/rules.gd. An item row stores name, atlas tile, Strength, Agility, Intelligence, armor, damage, description, price, HP, mana, haste, HP regeneration, mana regeneration, evasion, type and source key. Type 1 applies immediately and type 2 marks scrolls. Update RECIPES.md when changing stock or costs.
- The hero uses a live native SubViewport with its own camera. The portable preview uses a separate mesh pass. Keep selection and attack focus independent. A click for inspection must preserve the current order. Inventory always belongs to the player.
- The original map supplied 137 neutral coordinates. Keep them fixed. Implement the missing access mechanics for the 31 sealed spawns before adjusting the navigation mesh. Ordinary neutrals do not give XP. Lane kills award proximity XP and hero last hits earn gold.
- Compare visual scale, command timing, combat animations and shop flow against playable footage when available. Verify item effects, inherited statistics, actual desktop WebGL, Windows audio and display scaling. Time the first lane wave, first drop and first scroll combination in a normal match.
- Shared rules apply to every hero by kind, never by hero choice: sight, line of sight, collision, starting items, ranged missiles, bots and orders. A new hero only needs rows in the per-hero tables (NAMES, ATTR, GROWTH, BAT, REACH, MAIN, TALENTS and the rest) plus its skill code. Keep it that way.
- Player actions go through `order(kind, data, hero)`, which logs plain data (ids, numbers, points) and calls `apply_order()`. Kinds are move, patrol, pickup, stop, cast, learn, buy, sell and item. `apply_order()` re-validates targets, shop distance and skill rules. Painter code may change UI state (pending, inspected, mode) directly, but anything that changes a hero must be an order. Keep the simulation deterministic for a given seed and order list. tests/multiplayer.gd checks this.
- Next steps toward online play: make fog, visibility and notices follow each player's own team instead of team 0 (`update_sight`, `visible_unit`, `tell`, sounds), move UI-only state (pending, aimed_item, inspected, mode, vendor, notice) out of rules.gd into a per-player client object, run `step()` on a fixed tick, then add a server that collects orders from every player and test simultaneous last hits and pickups.
- Brass Deacon (hero 0, formerly Sky Assist) is the art test bed and has a real skeleton: `sky_assist()` in `tools/forge.py` bakes one mesh per bone (`sky_hips`, `sky_chest`, `sky_head`, `sky_cloak`, `sky_upper±1`, `sky_fore±1`, `sky_thigh±1`, `sky_shin±1`, `sky_staff`) around the pivots in `SKY_PIVOTS`, plus `pose0` for the portrait, from its own random stream so other meshes stay byte-identical. `pose_sky_assist()` in `painter.gd` chains the bones with 3 x 3 matrices and `place_basis()` (Godot and `tools/web/stage.js`). Poses are 19-number arrays (`SKY_*`) blended by keyframes; the pivots there must match `SKY_PIVOTS`. `stride` is UI-only memory. `scene3d.gd` multiplies a procedural brushed texture over the `sky_` meshes (native only). Art direction: the Alliance is a church with steampunk touches, the Horde eldritch horrors.
- Brass Deacon's kit: Censure (slot 0, area damage plus a 4 s mark for +20% damage from the other side), Litany of Haste (passive aura, the old Endurance numbers), Last Rites (slot 2, heal an ally or strike an enemy, 2.5x below 30% health), Bell of Judgment (ultimate, area damage, stun and hero silence). Units carry `stun`, `silence` and `censure` timers; stunned units skip movement and attacks, silenced heroes cannot cast. Numbers are guesses (`CENSURE_*`, `RITES_*`, `BELL_*`).
- Imported hero models: `HERO_MODELS` in `scripts/scene3d.gd` maps a hero choice to a rigged .glb (scale, props to hide, clips for idle, walk, attack, cast and death, looping clips, playback rates). `painter.gd` `pose_model()` picks the state; `scene3d.gd` keeps one model per unit id, lit by its own light on layer 2, and the portrait plays the idle. Remove an entry to fall back to the baked skeleton. The web preview has no models (`has_model()` is false) and uses the baked skeleton. Hero 0 currently uses the CC0 KayKit Adventurers Mage (`art/heroes/mage`, license beside it) as a stand-in.
