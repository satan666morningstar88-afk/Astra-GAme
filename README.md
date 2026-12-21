# Relic Caravan

Explore a ruined highway and four abandoned towns in first person. Scavenge, fight, trade with other survivors and build a mobile refuge.

## Play

Open `project.godot` in Godot 4.8 and press **F5**. For a fresh checkout, you can also import once and launch from the project directory.

```sh
godot4 --headless --import --path .
godot4 --path .
```

The project includes all exported models and sound effects.

**First outing** — Turn right from the caravan until **E** is centered on the compass. Follow the highway past Nell to the blue cache. Stand beside it and press **E** to pick up the Relay pike, then **Q** to equip it. Press **J** to read Nell’s transmission and **M** to locate the next cache. The gold diamond points to your goal. The mint diamond points home.

| Input | Action |
| --- | --- |
| Mouse | Look around, aim and turn while driving |
| WASD | Walk or drive relative to the direction you face |
| Left click | Strike or gather outside the base. Hold to chain attacks or keep harvesting. |
| Shift + left click | Wind up a heavy sweep that interrupts enemies |
| Right click | Hold to block frontal attacks. Raise the shield just before impact to parry. |
| Left click while blocking | Bash and stun nearby enemies in front of you |
| Q | Cycle through owned weapons |
| J | Read radio jobs, check progress and track a target |
| R | Call the courier once all three traders are allies |
| Space | Dodge in the direction you’re moving, or brake while driving |
| E | Loot a satchel or cache, use a station, or speak to a trader |
| 1 / 2 / 3 | Use a medkit, stimulant or ration |
| B | Check inventory and open the Armory to compare or equip weapons |
| M | Open the field map |
| F | Pack up inside the safe zone after installing the drivetrain, or deploy while driving |
| Esc | Release the mouse and pause, read the guide, save and quit, or close a panel |

## Surviving the highway

Walk across the beacon ring in any direction. Follow the east road for timber bundles, scrap piles and the outfitter. Gather flowers for herbs and open supply crates for rations. Defeat monsters for gold and cores, then search their satchels.

Health regenerates inside the perimeter. On foot outside, food falls until you eat, and an empty food bar costs health. Coming home transfers raw materials to storage. If knocked out, you wake at your current base with the first half of your pack, rounded down. Gold, stored materials and carried supplies stay with you.

One full light cycle takes four minutes of active play. Your lamp comes on at dusk. Night makes monsters stronger, faster and more alert. You can stay out as long as you survive. Dawn renews salvage, repopulates monsters and changes trader routes. Sleep at the campfire to reach dawn and recover health. The clock shows the time of day without tracking days survived.

## Abandoned towns

The 192 × 160 m region has four towns connected by highways. Press **M** and select a town to pin the next entrance. Follow the compass, then walk north through the striped threshold on the south face of a building. Press **E** by the box at the back. Each of the two stores supplies a different fuse for the town vault. Fuses and relics are permanent. Supplies return at dawn. Park the caravan outside the orange town limits.

| Road | Town | Threat | Vault relic |
| --- | --- | --- | --- |
| East | Kiln Row | Slag crabs resist light attacks | Furnace plate reduces monster damage by 25% |
| North | Northstar | Flux wraiths delay the next dodge | Storm coil adds 30% heavy attack damage |
| South | Mossbank | Bloodwings heal on hits | Bloom heart restores 12 HP on perfect dodges |
| West | Dry Wells | Razorbacks charge from range | Dust runners increase walking speed by 20% |

Your first relic equips automatically. Open **B → Relics** to switch. Selecting a pinned town again clears its marker.

## Combat and loot

Aim with the crosshair. Land three light attacks in a row for a double-damage finisher that stuns. **Shift + left click** winds up a wider sweep that deals 2.5 times base damage and knocks enemies back. A light attack gathers the closest supply in reach if it misses all enemies.

**Defense** — Face the attacker and hold **right click** to absorb most of a hit. Click left while guarding to interrupt a nearby enemy with the buckler. Blocks cost stamina based on the incoming hit. If you run short, the hit breaks your guard. A dodge costs 18 stamina, a bash 23 and a heavy sweep 32. Lower your shield to recover faster. Monsters block your path, so dodge sideways or back to make room for a counter.

**Timing** — Hounds lunge, Blighted spit acid and iron brutes slam the ground. The bar under the compass fills as the enemy prepares an attack. Arcs around the crosshair point toward attackers and turn gold in the last 0.21 seconds. Raise the shield then to parry a frontal hit, or press **Space** in the danger area to dodge. Either move resets your heavy attack and adds one weapon hit’s worth of damage to your next strike within two seconds. A parry also stuns the attacker and restores 14 stamina. Release the shield to counterattack.

The map shows highway caches and nearby drops as squares. Mint marks common supplies, blue marks a rare weapon and gold marks a relic. A full pack leaves an unclaimed core on the ground. Dawn clears leftover satchels and refills the four highway caches. Previously collected weapons stay in the Armory through knockouts and dawns. Duplicates yield 10 gold for rare weapons or 25 for relics.

| Weapon | Fighting style | Where to look |
| --- | --- | --- |
| Road knife | Quick, broad cuts | Starting weapon |
| Relay pike | Long reach, narrow arc | East cache |
| Breaker maul | Slow, heavy blows | West cache |
| Arclight | Fast relic blade | Chance in north and south caches or any monster satchel, with better odds on monsters at night |

## Radio jobs

All three jobs progress together, even before you meet the traders. Use **J** to track a job. A white ring on **M** highlights the target. Hidden traders show a search area until discovered. Progress carries over when the traders move at dawn.

| Survivor | Job | Choice of training |
| --- | --- | --- |
| Nell, outfitter | Search two caches for call signs | Slow hunger by 30% or keep 75% of pack materials on rescue, rounded down |
| Imani, medic | Loot two Blighted satchels for samples | Heal 65 HP per medkit or recover 5 HP per kill |
| Otis, scrapper | Hand over a power cell | Recharge heavy attacks in 2.25 seconds or dodge every 0.65 seconds |

Speak to each survivor with **E** and choose a skill to make an ally. Each ally discounts purchases by 2 gold. Return to that trader to switch between their two skills for free. When all three join the network, press **R** outside the safe zone on foot to send your pack materials to the caravan. The courier is available again at dawn.

## Trading and upgrades

Use **M** to locate traders. Search the yellow circle when a signal is hidden. A nearby radio alert helps you find the trader. Their exact position appears once you get close.

| Trader | Offers | Buys |
| --- | --- | --- |
| Outfitter | Rations, timber | Power cells, blades |
| Medic | Medkits, stimulants, herbs | Monster cores from your pack |
| Scrapper | Scrap, timber | Blades, power cells |

Craft supplies, blades and power cells at the workbench. Spend stored materials at the upgrade board to expand pack capacity, improve tools, get more food from rations or widen the safe zone. All construction uses materials. Gold pays for goods on the road.

## Moving your base

1. Bring home **6 scrap, 4 timber and 2 cores**. Choose **Drivetrain** at the upgrade board.
2. Close the panel. Press **F** inside the beacons to enter the cab. Turn with the mouse and drive with **WASD**. The headlights reach farther than the light you use on foot.
3. Use **M** to find a parking spot inside the green outline and outside orange trader areas. The west highway is a good first route.
4. Brake with **Space** and press **F** to deploy. The facilities, inventory, upgrades, protective perimeter, map marker and rescue point move together.

## Saves

The game autosaves to `user://relic_caravan_save.json`, including the view direction, clock, discoveries, unsecured materials, base location, driving state, loot, weapons, radio progress, skills and courier availability. On Linux the default folder is `~/.local/share/godot/app_userdata/Relic Caravan/`.

On loading an original save, the game creates `relic_caravan_save.v1.json` as a backup. Items on display return to inventory. Ore becomes scrap, relics become cores, potions become medical supplies, and artifacts become power cells. Existing upgrade tiers carry over in order to the pack rack, tool grinder, kitchen and beacon array.

## Verification

Run the startup check, both shutdown paths, field systems, first-person combat and input tests from the project directory. The Linux tests use isolated temporary save directories. Each test should print PASS and exit without errors or warnings.

```sh
godot4 --headless --quit --path .
for mode in --save-and-quit --window-close; do
  RELIC_TEST=1 XDG_DATA_HOME="$(mktemp -d)" timeout 15 godot4 --headless --path . --script scripts/smoke_test.gd -- "$mode"
done
RELIC_TEST=1 XDG_DATA_HOME="$(mktemp -d)" timeout 20 godot4 --headless --path . --script scripts/town_test.gd
RELIC_TEST=1 XDG_DATA_HOME="$(mktemp -d)" timeout 15 godot4 --headless --path . --script scripts/field_test.gd
RELIC_TEST=1 XDG_DATA_HOME="$(mktemp -d)" timeout 20 godot4 --headless --fixed-fps 60 --path . --script scripts/first_person_test.gd
RELIC_TEST=1 XDG_DATA_HOME="$(mktemp -d)" timeout 15 godot4 --headless --fixed-fps 60 --path . --script scripts/input_test.gd
```

## Regenerating assets

Use Blender 5.3 and Python 3 to rebuild the included assets.

```sh
blender --background --python-exit-code 1 --python blender_src/build.py
blender --background --python-exit-code 1 --python blender_src/field_gear.py
blender --background --python-exit-code 1 --python blender_src/towns.py
blender --background --python-exit-code 1 --python blender_src/mutants.py
blender --background --python-exit-code 1 --python blender_src/first_person.py
python3 tools/audio.py
godot4 --headless --import --path .
godot4 --headless --quit --path .
```
