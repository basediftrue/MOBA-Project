# Project OPA (Over Powered Arena) • Phase 4

An offline, low-poly 3D MOBA for one player. You play Brass Deacon, a battle priest of the Alliance church, against Chieftain and the Horde. Push with allied troops to earn levels, or leave the lane to hunt for a rare drop. Break the Horde keep before they take yours.

## Play

**Quick play** — Download ProjectOPA-Phase4.html, open the file in a desktop browser with JavaScript enabled and click inside the game. Everything needed for the match is embedded. The browser may reserve some function keys. The on-screen controls offer another way to use them.

**Godot** — Extract the entire source ZIP into its own folder. In Godot 4.7.2 Standard import project.godot, wait for the art to import, then press F5. F8 stops the game. All baked art is included.

**Windows export** — Install the matching export templates from the Editor menu. Choose Project → Export → Windows Desktop → Export Project. An x86-64 preset with an embedded data pack is included. The Windows executable has yet to be tested.

## First match

1. You play **Brass Deacon** for the Alliance. Press **T** for solo practice or leave the Horde bot enabled. Press **Enter** to spawn.
2. Press **O**, then **X** to learn Censure. You get one point to start and one per level. A skill appears on the bottom row once learned. A dim icon with a blue underline means you need more mana.
3. Every hero starts with a **Medallion of Courage** (+12 to all attributes) and a **Staff of Teleportation**, like the original map. More staffs are sold at the striped **Market** stall for **150 gold**. The first purchase or movement order starts the clock.
4. Left-click the staff in your inventory. Pan with the screen edges, arrow keys or minimap. Left-click a blue Footman, tower or keep in the main view. The staff channels for **four seconds** and lands beside the target at its current location. The staff recharges in 15 seconds, as in the original map. A new movement order, a stop command, losing the staff or losing the target interrupts the channel.
5. Follow the Footmen. To inspect a visible enemy, left-click it. To cast, press **X** and then left-click an enemy. Your hero moves into range if necessary. Right-click or press **Esc** to cancel the targeting cursor. Your auto-attack order stays independent of inspection.
6. Once the lane wave is clear, surviving troops seek a nearby enemy tower. Explore south of the crossing for the Ogre Warriors. Right-click a dropped item to approach and pick it up. A drop remains on the ground for up to 160 seconds.
7. To shop again, walk back or use the staff on a tower near home. Hover a scroll to check the components. See [RECIPES.md](RECIPES.md) for all 16 combinations.

## Controls

| Action | Input |
| --- | --- |
| Move, attack or pick up a drop | Right-click ground, enemy or item |
| Inspect | Left-click a visible unit or structure |
| Issue a command | M moves, S stops, H holds position, A attacks, P patrols |
| Direct movement | Hold Shift with WASD |
| Pan or scout | Edge scrolling, arrow keys, click or drag the minimap |
| Move across the map | Right-click the minimap |
| Follow your hero, zoom | F1, mouse wheel |
| Learn skills | O or K, then click a skill or press Z, X, C, V or B. Numbers 1–5 follow the displayed order. |
| Use learned skills | Z, X, C and V in order. V is always the ultimate. |
| Complete a targeted cast | Left-click a valid unit or point in the world |
| Cancel targeting | Right-click or Esc |
| Open a shop and buy | Left-click the merchant, then stock. R buys the staff while browsing the Market. |
| Use an item | Left-click a slot or press numpad 7/8, 4/5, 1/2 by row |
| Sell or drop | Right-click the slot in a shop to sell, or outside it to drop |
| Practice tools | G adds 50,000 gold and L adds one level |
| Pause or resume | F10, Esc when no panel or targeting cursor is active |
| Restart, draft, change mode | R, C, T during pause or results |
| Sound, fullscreen | Click Sound on the top bar, F11 in Godot |

## Ability positions

| Hero | Z | X | C | V |
| --- | --- | --- | --- | --- |
| Brass Deacon | Litany of Haste | Censure | Last Rites | Bell of Judgment |
| Frost Mage | Frost Nova | Breath of Frost | Brilliance Aura | Frost Wave |
| Paladin | Holy Light | Crusader Strike | Steadfast Presence | Call to Arms |
| Dreadlord | Carrion Swarm | Sleep | Vampiric Aura | Inferno |
| Alchemist | Healing Spray | Chemical Rage | Acid Bomb | Transmute |
| Chieftain | Shockwave | War Stomp | Endurance Aura | Reincarnation |

B trains attributes only in the learning panel. There is no free recall. Passives activate on learning. In this prototype Chemical Rage and Steadfast Presence are passive. Holy Light and Last Rites can heal another allied unit; Last Rites also strikes an enemy for 2.5 times the damage below 30% health. Censure marks enemies so your side deals 20% more to them for 4 seconds. Bell of Judgment damages, stuns and silences enemies in a wide area. Healing Spray and summons take a destination. War Stomp activates immediately. Reincarnation triggers on lethal damage.

## Vision

Your hero, allied waves and friendly structures reveal the terrain. Unvisited ground is dark. Previously scouted ground remains dim after allies leave. Live enemy positions, neutral creeps and loot are hidden outside current vision, including on the minimap. Sight uses a radial mask with soft edges. Trees and cliffs block movement but do not individually block sight in this version.

## Progression and pacing

Income is 35 gold per second after play starts. Each side sends seven melee troops down each of its two routes in the first wave. A new wave leaves every 45 seconds. A level-three opening troop pays 50 gold on a hero last hit. A living allied hero within 1,400 units gets 396 XP even if another ally lands the final blow. Ordinary jungle kills give no XP in this build. Their value comes from gold and loot. Level two takes 200 XP, then the next levels take 300, 400 and so on.

The five learning choices are four hero skills and primary attribute training. Regular ranks require two more hero levels each. Ultimate ranks unlock every ten levels. Brass Deacon starts with 18 Strength, 27 Agility, 30 Intelligence, 550 HP and 451 mana. Bell of Judgment costs 150, 200 and 250 mana with a 100, 85 and 70 second cooldown. The Brass Deacon numbers are first guesses to tune in play.

Click a visible merchant to inspect stock. Purchases and sales require a friendly counter within 1,200 units. Home is in range of the six merchants. Each scroll combines automatically on acquiring the last ingredient. A failed purchase leaves your gold untouched. A full inventory can still accept the finishing ingredient.

Destroy the opposing keep or lead on keep HP at the 45-minute limit. If keep health is tied, camp clears decide the winner. Equal clears produce a draw.

## Reference and limits

This private prototype adapts the supplied Horde vs Alliance X3 v3.99K map by Wooj and VidoQ. Terrain spans 192 × 192 tiles at 128 units per tile. The camera covers a 170 × 154 tile region. Godot preserves source X and reverses source Y on the ground plane. The build uses map data for 114 towers, two keeps, 12 merchant sites and 137 neutral spawns. The current 64-unit navigation grid reaches 106 spawns. The other 31 are in sealed areas. Their access events are unfinished.

The map script and object data informed shop stock, recipes, rewards and stats. The demo uses the final item description where the source descriptions disagree. For stock XP values see [Blizzard’s hero reference](https://classic.battle.net/war3/basics/heroes.shtml). Some inherited values, triggered effects, hero abilities, hit timing, navigation, drop pools and the interface are approximations. The match length and first-order start are demo choices. Video playback was unavailable for a frame comparison. No shared team XP split or online multiplayer is implemented.

The included modeling code builds the low-poly meshes. The live portrait uses the selected actor's 3D model. The draft art and icon sheets were generated for Project OPA. Noto Sans and Liberation Serif licenses are included in art. Review adaptation rights before distributing commercially. No map file or game installation is needed to run this build.

To tune a match, select Arena in Arena.tscn. The Inspector exposes boss respawn, wave interval, rival, heroes per team, bots and seed. Set Heroes Per Team to 5 to watch a 5v5. Only the first hero on your team is yours. See CLAUDE.md for code structure, tests and rebuilds.
