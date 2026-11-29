# M1 — Playable Core Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A full 20-minute run on the Sangue map, from start to boss, is playable in the web build at 60 fps with 300 enemies.

**Architecture:** Pure game rules (PV, SAN, XP, Element multipliers, loadout, upgrade roll) are small `RefCounted` classes in `scripts/` with GUT tests. Content (weapons, rituals, passives, creatures, map waves, run config) is custom `Resource` classes saved as `.tres` in `data/`. One `Run` scene is the composition root: it owns the player, the pools (enemies, projectiles, XP drops), the spawner, the weapon nodes and the UI, and everything else reaches shared state through it. All visuals are shapes drawn in code with Resurrect 64 colors; there are no image assets in M1.

**Tech Stack:** Godot 4.7.2-stable (GDScript, static typing, GL Compatibility), GUT v9.7.1.

**Spec:** `docs/superpowers/specs/2026-11-28-projeto-membrana-design.md` (§2, §3, §4, §5, §6 M1)

## Global Constraints

- Work on branch `dev`. Never commit to `main`. Never push: the controller asks Kowa first.
- Godot **4.7.2-stable**. Headless only (`godot --headless ...`); never open the editor.
- GDScript with static typing (typed vars, params and returns).
- After adding any script with `class_name`, or any `.tres`/`.tscn`, run `godot --headless --import` before running tests, so Godot registers the new classes.
- Test command (all tests): `godot --headless -s addons/gut/gut_cmdln.gd -gexit` (exit 0 = all pass). One file: add `-gtest=res://tests/<file>.gd`.
- Commit every `*.uid` file Godot generates next to new scripts. Never commit `.godot/` or `build/`.
- No player-facing string is hardcoded: keys in `locale/strings.csv` (`keys,pt_BR,en`). Labels/Buttons showing a key auto-translate; text built in code uses `tr()` and sets `auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED` (`2` in `.tscn`). Dev-only debug text (stress test, fps counter) is exempt.
- In `locale/strings.csv`, a value containing a comma must be wrapped in double quotes.
- Every color in code (`scripts/palette.gd`) or in `data/*.tres` must be one of the 64 colors in `docs/art/resurrect-64.hex` (a test enforces it).
- Names: original only. No "Ordem Paranormal", no canon proper names, no official rituals (spec §2). Allowed general terms: Ordo Realitas, Sangue, Morte, Conhecimento, Energia, Medo, Outro Lado, Membrana, NEX, PV, PE, Sanidade/SAN, classes.
- Element enum order is fixed (`.tres` files store the int): `NONE=0, SANGUE=1, MORTE=2, CONHECIMENTO=3, ENERGIA=4, MEDO=5`.
- Element cycle (spec §3.4): Morte oppresses Sangue, Sangue oppresses Conhecimento, Conhecimento oppresses Energia, Energia oppresses Morte.
- Physics layers: layer 1 = `player`, layer 2 = `enemies` (bit value 2). Enemies sit on layer 2 with `monitoring = false`; everything that detects enemies (player hurtbox, projectiles, knife, zones) masks layer 2.
- Commits: `type: description`, small, ending with:
  ```
  Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
  ```
- Tests that pause the tree (level-up, end of run) must unpause before returning; GUT's own timers stop while paused.
- After each task the controller (Opus) updates `docs/tracker/roadmap.html` and republishes it (CLAUDE.md). Implementers don't touch the tracker.

## File Structure

| File | Responsibility |
|---|---|
| `docs/art-guide.md`, `docs/art/resurrect-64.hex` | Art rules for contributors, the palette |
| `project.godot` | + display (640×360, integer scale), nearest filter, layer names |
| `scripts/palette.gd` | Colors used from code |
| `scripts/health.gd`, `scripts/sanity.gd`, `scripts/experience.gd` | PV, SAN, XP/level rules |
| `scripts/element.gd`, `scripts/element_chart.gd` | Element enum + cycle; multiplier values (Resource) |
| `scripts/data/*.gd` | Resource classes: `UpgradeData`, `WeaponData`, `PassiveData`, `EnemyData`, `SpawnPhase`, `MapData`, `RunConfig` |
| `scripts/loadout.gd`, `scripts/upgrade_roller.gd` | Owned items/levels/evolutions; pick-3 roll |
| `scripts/pool.gd`, `scripts/targeting.gd` | Node reuse; nearest-enemy search |
| `scripts/game_input.gd`, `scripts/launch_flags.gd` | Input actions; `?stress`/`?speed`/`?fps` flags |
| `scenes/main/boot.tscn/.gd` | Title + Play button, dev flags |
| `scenes/main/run.tscn/.gd`, `scenes/main/ground.gd` | The run (composition root); infinite floor |
| `scenes/main/stress_test.tscn/.gd` | 300-enemy fps measurement |
| `scenes/player/player.tscn/.gd` | Movement, camera, PV/SAN, passives → stats, contact damage |
| `scenes/enemies/enemy.tscn/.gd`, `spawner.gd`, `residue.tscn/.gd` | Creature, wave spawner, XP drop |
| `scenes/weapons/weapon.gd` + `projectile_weapon.gd`, `knife.gd`, `hourglass.gd` | Weapon base and behaviors |
| `scenes/weapons/projectile.tscn/.gd`, `zone.tscn/.gd` | Pooled projectile, ritual damage zone |
| `scenes/weapons/{pistol,knife,ash,hourglass,final_hour}.tscn` | One scene per weapon |
| `scenes/ui/hud.tscn/.gd`, `level_up_panel.tscn/.gd`, `results_panel.tscn/.gd` | HUD, level-up choice, end screen |
| `data/element_chart.tres`, `data/runs/default_run.tres`, `data/maps/sangue.tres` | Multipliers, run config, map + waves |
| `data/enemies/*.tres`, `data/weapons/*.tres`, `data/passives/*.tres` | Content |
| `docs/milestones/m1-notes.md`, `docs/playtest-checklist.md` | fps numbers, manual checks |
| `tests/data_files.gd` | Test helper: loads every `.tres` in `data/` |
| `tests/test_*.gd` | GUT tests |

---

### Task 1: Art guide, display settings and palette

**Files:**
- Create: `docs/art-guide.md`, `docs/art/resurrect-64.hex`, `scripts/palette.gd`, `tests/data_files.gd`, `tests/test_display.gd`, `tests/test_palette.gd`
- Modify: `project.godot`

**Interfaces:**
- Produces: `Palette` constants `PLAYER, RESIDUE, HP, SAN, XP, BOSS, BAR_BACKGROUND` (all `Color`). `tests/data_files.gd` with `static func all_resources() -> Array[Resource]` (every `.tres` under `res://data`, recursive), used as `const DataFiles := preload("res://tests/data_files.gd")`.

- [ ] **Step 1: Write the palette file `docs/art/resurrect-64.hex`** (one color per line, no `#`)

```text
2e222f
3e3546
625565
966c6c
ab947a
694f62
7f708a
9babb2
c7dcd0
ffffff
6e2727
b33831
ea4f36
f57d4a
ae2334
e83b3b
fb6b1d
f79617
f9c22b
7a3045
9e4539
cd683d
e6904e
fbb954
4c3e24
676633
a2a947
d5e04b
fbff86
165a4c
239063
1ebc73
91db69
cddf6c
313638
374e4a
547e64
92a984
b2ba90
0b5e65
0b8a8f
0eaf9b
30e1b9
8ff8e2
323353
484a77
4d65b4
4d9be6
8fd3ff
45293f
6b3e75
905ea9
a884f3
eaaded
753c54
a24b6f
cf657f
ed8099
831c5d
c32454
f04f78
f68181
fca790
fdcbb0
```

- [ ] **Step 2: Check it against Lospec**

```bash
curl -sSL https://lospec.com/palette-list/resurrect-64.hex | tr -d '\r' | diff - docs/art/resurrect-64.hex && echo SAME
```
Expected: `SAME`. If there's a diff, replace the file with Lospec's version (it is the source of truth) and report it.

- [ ] **Step 3: Write `docs/art-guide.md`**

```markdown
# Art guide

Decided 2026-11-29 (M1). Every contributor follows these rules so art from different people fits together.

## Resolution
- The game renders at **640×360** and scales only by whole numbers (2× at 1280×720, 3× at 1920×1080). No smoothing.
- Base sprite size: **16×16 px**. Small creatures can be smaller, big creatures 32×32, bosses up to 64×64.
- Draw at 1×. Never upscale before exporting.

## Palette
- **Resurrect 64** by Kerrie Lake: https://lospec.com/palette-list/resurrect-64 (copy in `docs/art/resurrect-64.hex`).
- Use only these 64 colors. Tests fail if code or data uses any other color.
- Element hues so far: Sangue uses the reds (`b33831 e83b3b ae2334 cf657f f68181 831c5d`); Morte uses greys and sand (`9babb2 625565 ab947a`) with `a884f3` for its evolution glow. The other Elements get their hues in M4.

## Export
- PNG with transparent background. One sheet per creature or effect, frames left to right, all frames the same size.
- File names in lowercase kebab-case, e.g. `assets/sprites/enemies/clot-walk.png`.
- Every file gets a row in `assets/manifest.csv` (author, license, ai yes/no, authorization) in the same commit.

## Engine settings (already set in `project.godot`)
- Stretch mode `viewport`, aspect `keep`, scale mode `integer`.
- Default canvas texture filter: **Nearest**.

## M1 placeholders
- M1 draws circles and polygons in code with palette colors. No image assets ship in M1.
- M1 uses Godot's default font. A pixel font is chosen in M2.
```

- [ ] **Step 4: Write the failing tests**

`tests/data_files.gd`:
```gdscript
## Test helper, not a test (GUT only runs files starting with "test_").
## Loads every .tres under res://data so tests can check all game data at once.
extends RefCounted

const DATA_DIR := "res://data"


static func all_resources() -> Array[Resource]:
	var result: Array[Resource] = []
	for path in _tres_paths(DATA_DIR):
		result.append(load(path))
	return result


static func _tres_paths(dir_path: String) -> Array[String]:
	var paths: Array[String] = []
	for file_name in DirAccess.get_files_at(dir_path):
		if file_name.get_extension() == "tres":
			paths.append(dir_path.path_join(file_name))
	for sub_dir in DirAccess.get_directories_at(dir_path):
		paths.append_array(_tres_paths(dir_path.path_join(sub_dir)))
	return paths
```

`tests/test_display.gd`:
```gdscript
extends GutTest


func test_base_resolution_is_640x360() -> void:
	assert_eq(ProjectSettings.get_setting("display/window/size/viewport_width"), 640)
	assert_eq(ProjectSettings.get_setting("display/window/size/viewport_height"), 360)


func test_stretch_is_viewport_with_integer_scale() -> void:
	assert_eq(ProjectSettings.get_setting("display/window/stretch/mode"), "viewport")
	assert_eq(ProjectSettings.get_setting("display/window/stretch/aspect"), "keep")
	assert_eq(ProjectSettings.get_setting("display/window/stretch/scale_mode"), "integer")


func test_canvas_textures_use_nearest_filter() -> void:
	assert_eq(ProjectSettings.get_setting("rendering/textures/canvas_textures/default_texture_filter"), 0)
```

`tests/test_palette.gd`:
```gdscript
extends GutTest

const DataFiles := preload("res://tests/data_files.gd")
const HEX_PATH := "res://docs/art/resurrect-64.hex"


func _allowed() -> Dictionary:
	var allowed := {}
	var file := FileAccess.open(HEX_PATH, FileAccess.READ)
	assert_not_null(file, "docs/art/resurrect-64.hex must exist")
	if file == null:
		return allowed
	while not file.eof_reached():
		var line := file.get_line().strip_edges()
		if line != "":
			allowed[Color(line).to_html(false)] = true
	return allowed


func test_palette_file_has_64_colors() -> void:
	assert_eq(_allowed().size(), 64)


func test_palette_constants_come_from_resurrect_64() -> void:
	var allowed := _allowed()
	var constants: Dictionary = (load("res://scripts/palette.gd") as GDScript).get_script_constant_map()
	assert_gt(constants.size(), 0, "scripts/palette.gd must define colors")
	for const_name in constants:
		var value: Variant = constants[const_name]
		if value is Color:
			assert_true(allowed.has((value as Color).to_html(false)), "Palette.%s is not in Resurrect 64" % const_name)


func test_data_colors_come_from_resurrect_64() -> void:
	var allowed := _allowed()
	for res in DataFiles.all_resources():
		for prop in res.get_property_list():
			if prop["type"] == TYPE_COLOR and prop["usage"] & PROPERTY_USAGE_STORAGE:
				var color: Color = res.get(prop["name"])
				assert_true(allowed.has(color.to_html(false)), "%s: %s = #%s is not in Resurrect 64" % [res.resource_path, prop["name"], color.to_html(false)])
```

- [ ] **Step 5: Run and verify they fail**

```bash
godot --headless --import
godot --headless -s addons/gut/gut_cmdln.gd -gexit; echo "exit=$?"
```
Expected: the display tests fail (got 1152/648, `disabled`, `1`) and `test_palette_constants_come_from_resurrect_64` fails (script missing). `exit` is non-zero.

- [ ] **Step 6: Write `scripts/palette.gd`**

```gdscript
class_name Palette
extends RefCounted
## Colors used from code. Every value must come from Resurrect 64
## (docs/art/resurrect-64.hex); tests/test_palette.gd enforces it.
## Data files (.tres) pick their colors from the same palette.

const PLAYER := Color("c7dcd0")
const RESIDUE := Color("30e1b9")
const HP := Color("e83b3b")
const SAN := Color("4d9be6")
const XP := Color("30e1b9")
const BOSS := Color("831c5d")
const BAR_BACKGROUND := Color("313638")
```

- [ ] **Step 7: Update `project.godot`**

Add these two sections (anywhere after `[application]`):

```ini
[display]

window/size/viewport_width=640
window/size/viewport_height=360
window/size/window_width_override=1280
window/size/window_height_override=720
window/stretch/mode="viewport"
window/stretch/aspect="keep"
window/stretch/scale_mode="integer"

[layer_names]

2d_physics/layer_1="player"
2d_physics/layer_2="enemies"
```

And add this line to the existing `[rendering]` section:

```ini
textures/canvas_textures/default_texture_filter=0
```

- [ ] **Step 8: Run all tests and verify they pass**

```bash
godot --headless --import
godot --headless -s addons/gut/gut_cmdln.gd -gexit; echo "exit=$?"
```
Expected: all pass, `exit=0`.

- [ ] **Step 9: Commit**

```bash
git add docs/art-guide.md docs/art/resurrect-64.hex scripts/palette.gd scripts/palette.gd.uid tests/ project.godot
git commit -m "feat: set 640x360 pixel display and Resurrect 64 palette

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"
```

---

### Task 2: PV, SAN and XP rules (TDD)

**Files:**
- Create: `scripts/health.gd`, `scripts/sanity.gd`, `scripts/experience.gd`, `tests/test_health.gd`, `tests/test_sanity.gd`, `tests/test_experience.gd`

**Interfaces:**
- Produces:
  - `Health.new(max_value: float)`; vars `maximum: float`, `current: float`; `take_damage(amount: float)`, `set_maximum(value: float)` (raising heals by the gain; lowering clamps), `is_dead() -> bool`; `signal died` (emitted once).
  - `Sanity.new(max_value: float, regen: float)`; vars `maximum`, `current`, `regen_per_second: float`; `try_spend(cost: float) -> bool`, `tick(delta: float)`.
  - `Experience.new()`; vars `level: int = 1`, `xp: int = 0`; `static xp_to_next(for_level: int) -> int` (= `5 + 10 * (for_level - 1)`); `add(amount: int) -> int` (levels gained).

- [ ] **Step 1: Write the failing tests**

`tests/test_health.gd`:
```gdscript
extends GutTest


func test_starts_full() -> void:
	var health := Health.new(100.0)
	assert_eq(health.current, 100.0)
	assert_false(health.is_dead())


func test_take_damage_reduces_and_clamps_at_zero() -> void:
	var health := Health.new(100.0)
	health.take_damage(30.0)
	assert_eq(health.current, 70.0)
	health.take_damage(500.0)
	assert_eq(health.current, 0.0)
	assert_true(health.is_dead())


func test_died_is_emitted_once() -> void:
	var health := Health.new(10.0)
	watch_signals(health)
	health.take_damage(10.0)
	health.take_damage(10.0)
	assert_signal_emit_count(health, "died", 1)


func test_raising_maximum_heals_by_the_gain() -> void:
	var health := Health.new(100.0)
	health.take_damage(50.0)
	health.set_maximum(120.0)
	assert_eq(health.maximum, 120.0)
	assert_eq(health.current, 70.0)


func test_lowering_maximum_clamps_current() -> void:
	var health := Health.new(100.0)
	health.set_maximum(60.0)
	assert_eq(health.current, 60.0)
```

`tests/test_sanity.gd`:
```gdscript
extends GutTest


func test_spend_when_enough() -> void:
	var san := Sanity.new(100.0, 2.0)
	assert_true(san.try_spend(30.0))
	assert_eq(san.current, 70.0)


func test_refuses_when_not_enough_and_keeps_value() -> void:
	var san := Sanity.new(100.0, 2.0)
	san.try_spend(30.0)
	assert_false(san.try_spend(80.0))
	assert_eq(san.current, 70.0)


func test_regenerates_over_time() -> void:
	var san := Sanity.new(100.0, 2.0)
	san.try_spend(30.0)
	san.tick(1.0)
	assert_almost_eq(san.current, 72.0, 0.001)


func test_regeneration_stops_at_maximum() -> void:
	var san := Sanity.new(100.0, 2.0)
	san.try_spend(1.0)
	san.tick(10.0)
	assert_eq(san.current, 100.0)
```

`tests/test_experience.gd`:
```gdscript
extends GutTest


func test_curve() -> void:
	assert_eq(Experience.xp_to_next(1), 5)
	assert_eq(Experience.xp_to_next(2), 15)
	assert_eq(Experience.xp_to_next(10), 95)


func test_add_below_threshold_keeps_level() -> void:
	var progress := Experience.new()
	assert_eq(progress.add(4), 0)
	assert_eq(progress.level, 1)
	assert_eq(progress.xp, 4)


func test_add_carries_over_multiple_levels() -> void:
	var progress := Experience.new()
	assert_eq(progress.add(5), 1)
	assert_eq(progress.level, 2)
	assert_eq(progress.xp, 0)
	# Level 2 needs 15, level 3 needs 25: 40 XP is exactly two levels.
	assert_eq(progress.add(40), 2)
	assert_eq(progress.level, 4)
	assert_eq(progress.xp, 0)
```

- [ ] **Step 2: Run and verify they fail**

```bash
godot --headless -s addons/gut/gut_cmdln.gd -gexit; echo "exit=$?"
```
Expected: the three new files fail to load (`Health`/`Sanity`/`Experience` not declared). `exit` non-zero.

- [ ] **Step 3: Write `scripts/health.gd`**

```gdscript
class_name Health
extends RefCounted
## PV. Emits died once when it reaches 0.

signal died

var maximum: float
var current: float


func _init(max_value: float) -> void:
	maximum = max_value
	current = max_value


func is_dead() -> bool:
	return current <= 0.0


func take_damage(amount: float) -> void:
	if is_dead() or amount <= 0.0:
		return
	current = maxf(current - amount, 0.0)
	if is_dead():
		died.emit()


## Raising the maximum also heals by the amount gained; lowering it clamps current.
func set_maximum(value: float) -> void:
	current = clampf(current + maxf(value - maximum, 0.0), 0.0, value)
	maximum = value
```

- [ ] **Step 4: Write `scripts/sanity.gd`**

```gdscript
class_name Sanity
extends RefCounted
## SAN, used as mana (spec §3.3). Rituals spend it; it regenerates over time.

var maximum: float
var current: float
var regen_per_second: float


func _init(max_value: float, regen: float) -> void:
	maximum = max_value
	current = max_value
	regen_per_second = regen


func try_spend(cost: float) -> bool:
	if current < cost:
		return false
	current -= cost
	return true


func tick(delta: float) -> void:
	current = minf(current + regen_per_second * delta, maximum)
```

- [ ] **Step 5: Write `scripts/experience.gd`**

```gdscript
class_name Experience
extends RefCounted
## Resíduo paranormal collected (XP) and the current level.

var level := 1
var xp := 0


## XP needed to go from for_level to for_level + 1.
static func xp_to_next(for_level: int) -> int:
	return 5 + 10 * (for_level - 1)  # ponytail: linear curve, retune in playtests


## Adds XP and returns how many levels were gained.
func add(amount: int) -> int:
	xp += amount
	var gained := 0
	while xp >= xp_to_next(level):
		xp -= xp_to_next(level)
		level += 1
		gained += 1
	return gained
```

- [ ] **Step 6: Import, run, verify pass**

```bash
godot --headless --import
godot --headless -s addons/gut/gut_cmdln.gd -gexit; echo "exit=$?"
```
Expected: all pass, `exit=0`.

- [ ] **Step 7: Commit**

```bash
git add scripts/health.gd scripts/sanity.gd scripts/experience.gd scripts/*.uid tests/
git commit -m "feat: add PV, SAN and XP rules

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"
```

---

### Task 3: Elements and damage multipliers (TDD)

**Files:**
- Create: `scripts/element.gd`, `scripts/element_chart.gd`, `data/element_chart.tres`, `tests/test_element_chart.gd`
- Delete: `data/.gitkeep`

**Interfaces:**
- Produces:
  - `Element.Type` enum `{ NONE, SANGUE, MORTE, CONHECIMENTO, ENERGIA, MEDO }`; `static Element.oppresses(attacker: Element.Type, defender: Element.Type) -> bool`.
  - `ElementChart` (Resource): `@export oppressor_multiplier: float = 1.5`, `@export oppressed_multiplier: float = 0.75`; `multiplier(attacker, defender) -> float`; `damage(base: float, bonus_multiplier: float, attacker: Element.Type, defender: Element.Type) -> float`.
  - `res://data/element_chart.tres`.

- [ ] **Step 1: Write the failing test `tests/test_element_chart.gd`**

```gdscript
extends GutTest

var chart: ElementChart


func before_each() -> void:
	chart = load("res://data/element_chart.tres")


func test_cycle() -> void:
	assert_true(Element.oppresses(Element.Type.MORTE, Element.Type.SANGUE))
	assert_true(Element.oppresses(Element.Type.SANGUE, Element.Type.CONHECIMENTO))
	assert_true(Element.oppresses(Element.Type.CONHECIMENTO, Element.Type.ENERGIA))
	assert_true(Element.oppresses(Element.Type.ENERGIA, Element.Type.MORTE))
	assert_false(Element.oppresses(Element.Type.SANGUE, Element.Type.MORTE))
	assert_false(Element.oppresses(Element.Type.MEDO, Element.Type.SANGUE))


func test_multipliers() -> void:
	assert_eq(chart.multiplier(Element.Type.MORTE, Element.Type.SANGUE), 1.5)
	assert_eq(chart.multiplier(Element.Type.SANGUE, Element.Type.MORTE), 0.75)
	assert_eq(chart.multiplier(Element.Type.NONE, Element.Type.SANGUE), 1.0)
	assert_eq(chart.multiplier(Element.Type.MORTE, Element.Type.MORTE), 1.0)


func test_damage_combines_base_bonus_and_element() -> void:
	assert_almost_eq(chart.damage(10.0, 1.2, Element.Type.MORTE, Element.Type.SANGUE), 18.0, 0.001)
	assert_almost_eq(chart.damage(10.0, 1.0, Element.Type.NONE, Element.Type.SANGUE), 10.0, 0.001)
```

- [ ] **Step 2: Run and verify it fails**

```bash
godot --headless -s addons/gut/gut_cmdln.gd -gexit -gtest=res://tests/test_element_chart.gd; echo "exit=$?"
```
Expected: fails to load (`ElementChart` not declared). `exit` non-zero.

- [ ] **Step 3: Write `scripts/element.gd`**

```gdscript
class_name Element
extends RefCounted
## The five Elements. The oppression cycle is lore (spec §3.4); the damage numbers
## are ours and live in data/element_chart.tres.

## Order is fixed: .tres files store these as ints.
enum Type { NONE, SANGUE, MORTE, CONHECIMENTO, ENERGIA, MEDO }

## Each key oppresses its value. Medo is outside the cycle.
const OPPRESSES := {
	Type.MORTE: Type.SANGUE,
	Type.SANGUE: Type.CONHECIMENTO,
	Type.CONHECIMENTO: Type.ENERGIA,
	Type.ENERGIA: Type.MORTE,
}


static func oppresses(attacker: Type, defender: Type) -> bool:
	return OPPRESSES.get(attacker, -1) == defender
```

- [ ] **Step 4: Write `scripts/element_chart.gd`**

```gdscript
class_name ElementChart
extends Resource
## Damage multipliers between Elements. Tuned in playtests (M4).

@export var oppressor_multiplier: float = 1.5
@export var oppressed_multiplier: float = 0.75


func multiplier(attacker: Element.Type, defender: Element.Type) -> float:
	if Element.oppresses(attacker, defender):
		return oppressor_multiplier
	if Element.oppresses(defender, attacker):
		return oppressed_multiplier
	return 1.0


func damage(base: float, bonus_multiplier: float, attacker: Element.Type, defender: Element.Type) -> float:
	return base * bonus_multiplier * multiplier(attacker, defender)
```

- [ ] **Step 5: Write `data/element_chart.tres` and remove `data/.gitkeep`**

```ini
[gd_resource type="Resource" script_class="ElementChart" format=3]

[ext_resource type="Script" path="res://scripts/element_chart.gd" id="1_chart"]

[resource]
script = ExtResource("1_chart")
oppressor_multiplier = 1.5
oppressed_multiplier = 0.75
```

```bash
git rm data/.gitkeep
```

- [ ] **Step 6: Import, run all, verify pass**

```bash
godot --headless --import
godot --headless -s addons/gut/gut_cmdln.gd -gexit; echo "exit=$?"
```
Expected: all pass, `exit=0`.

- [ ] **Step 7: Commit**

```bash
git add scripts/element.gd scripts/element_chart.gd scripts/*.uid data/element_chart.tres tests/test_element_chart.gd tests/*.uid
git commit -m "feat: add Element cycle and damage multipliers

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"
```

---

### Task 4: Data resource classes (TDD)

**Files:**
- Create: `scripts/data/upgrade_data.gd`, `scripts/data/weapon_data.gd`, `scripts/data/passive_data.gd`, `scripts/data/enemy_data.gd`, `scripts/data/spawn_phase.gd`, `scripts/data/map_data.gd`, `scripts/data/run_config.gd`, `tests/test_data_classes.gd`
- Modify: `tests/test_i18n.gd`

**Interfaces:**
- Consumes: `Element.Type` (Task 3), `ElementChart` (Task 3).
- Produces (all `extends Resource`, fields are `@export`):
  - `UpgradeData`: `id: StringName`, `name_key: String`, `description_key: String`, `max_level: int = 5`.
  - `WeaponData extends UpgradeData`: `scene: PackedScene`, `element: Element.Type = NONE`, `is_ritual: bool`, `san_cost: float`, `damage = 10.0`, `damage_per_level = 5.0`, `cooldown = 1.0`, `cooldown_per_level = 0.0`, `amount: int = 1`, `amount_per_level: float = 0.0`, `area = 16.0`, `area_per_level = 0.0`, `speed = 0.0`, `duration = 0.0`, `pierce: int = 1` (-1 = infinite), `color: Color = WHITE`, `evolves_from: Array[UpgradeData]` (holds WeaponData; parent type avoids a self-reference leak). Methods `damage_at(level) -> float`, `cooldown_at(level) -> float` (min 0.1), `amount_at(level) -> int`, `area_at(level) -> float`, `is_evolution() -> bool`.
  - `PassiveData extends UpgradeData`: `enum Stat { MAX_HP, SAN_REGEN, PICKUP_RADIUS, MOVE_SPEED, WEAPON_DAMAGE, RITUAL_DAMAGE }`, `stat: Stat`, `value_per_level: float`.
  - `EnemyData`: `id`, `name_key`, `element = SANGUE`, `max_hp = 10.0`, `speed = 40.0`, `contact_dps = 10.0`, `xp_value: int = 1`, `radius = 6.0`, `sides: int = 0` (0 = circle), `color = WHITE`, `is_boss = false`, `dash_interval = 0.0` (0 = never), `dash_duration = 0.5`, `dash_speed_multiplier = 3.0`.
  - `SpawnPhase`: `start_time: float`, `enemies: Array[EnemyData]`, `spawn_interval = 1.0`, `batch_size: int = 3`, `hp_multiplier = 1.0`.
  - `MapData`: `id`, `name_key`, `element = SANGUE`, `ground_color_a`, `ground_color_b`, `phases: Array[SpawnPhase]` (sorted by start_time), `boss: EnemyData`, `boss_time = 1080.0`, `max_enemies: int = 400`; `phase_at(time: float) -> SpawnPhase` (last phase with `start_time <= time`, or null).
  - `RunConfig`: `map: MapData`, `element_chart: ElementChart`, `starting_weapon: WeaponData`, `upgrades: Array[UpgradeData]`, `base_max_hp = 100.0`, `base_max_san = 100.0`, `base_san_regen = 2.0`, `base_move_speed = 90.0`, `base_pickup_radius = 32.0`.
  - `tests/test_i18n.gd` checks that every `name_key`/`description_key` in `data/` is translated in both locales.

- [ ] **Step 1: Write the failing test `tests/test_data_classes.gd`**

```gdscript
extends GutTest


func _weapon() -> WeaponData:
	var w := WeaponData.new()
	w.damage = 10.0
	w.damage_per_level = 5.0
	w.cooldown = 1.0
	w.cooldown_per_level = 0.4
	w.amount = 1
	w.amount_per_level = 0.5
	w.area = 20.0
	w.area_per_level = 4.0
	return w


func test_weapon_stats_scale_with_level() -> void:
	var w := _weapon()
	assert_eq(w.damage_at(1), 10.0)
	assert_eq(w.damage_at(3), 20.0)
	assert_eq(w.area_at(2), 24.0)
	assert_almost_eq(w.cooldown_at(2), 0.6, 0.001)


func test_cooldown_never_goes_below_minimum() -> void:
	assert_eq(_weapon().cooldown_at(5), WeaponData.MIN_COOLDOWN)


func test_fractional_amount_rounds_down() -> void:
	var w := _weapon()
	assert_eq(w.amount_at(1), 1)
	assert_eq(w.amount_at(2), 1)
	assert_eq(w.amount_at(3), 2)


func test_is_evolution() -> void:
	var evolved := WeaponData.new()
	assert_false(evolved.is_evolution())
	evolved.evolves_from.append(_weapon())
	assert_true(evolved.is_evolution())


func test_phase_at_picks_latest_started_phase() -> void:
	var map := MapData.new()
	var early := SpawnPhase.new()
	early.start_time = 10.0
	var late := SpawnPhase.new()
	late.start_time = 60.0
	map.phases.append(early)
	map.phases.append(late)
	assert_null(map.phase_at(5.0))
	assert_eq(map.phase_at(10.0), early)
	assert_eq(map.phase_at(59.9), early)
	assert_eq(map.phase_at(60.0), late)
	assert_eq(map.phase_at(9999.0), late)


func test_run_config_defaults() -> void:
	var config := RunConfig.new()
	assert_eq(config.base_max_hp, 100.0)
	assert_eq(config.base_max_san, 100.0)
	assert_eq(config.base_san_regen, 2.0)
	assert_eq(config.base_move_speed, 90.0)
	assert_eq(config.base_pickup_radius, 32.0)
```

- [ ] **Step 2: Run and verify it fails**

```bash
godot --headless -s addons/gut/gut_cmdln.gd -gexit -gtest=res://tests/test_data_classes.gd; echo "exit=$?"
```
Expected: fails to load (`WeaponData` not declared).

- [ ] **Step 3: Write the classes**

`scripts/data/upgrade_data.gd`:
```gdscript
class_name UpgradeData
extends Resource
## Anything the level-up screen can offer: weapons, rituals, passives.

@export var id: StringName
@export var name_key: String
@export var description_key: String
@export var max_level: int = 5
```

`scripts/data/weapon_data.gd`:
```gdscript
class_name WeaponData
extends UpgradeData
## A weapon or ritual. Rituals spend san_cost each time they fire. Each behavior
## scene reads only the fields it needs. A weapon with evolves_from is an
## evolution: it is offered when all of those are at max level, and replaces them.

const MIN_COOLDOWN := 0.1

@export var scene: PackedScene  ## Weapon node that fires this weapon
@export var element: Element.Type = Element.Type.NONE
@export var is_ritual: bool = false
@export var san_cost: float = 0.0
@export var damage: float = 10.0
@export var damage_per_level: float = 5.0
@export var cooldown: float = 1.0  ## seconds
@export var cooldown_per_level: float = 0.0  ## seconds removed per level
@export var amount: int = 1  ## projectiles per shot
@export var amount_per_level: float = 0.0  ## 0.5 = +1 every two levels
@export var area: float = 16.0  ## px: projectile radius, slash reach or zone radius
@export var area_per_level: float = 0.0
@export var speed: float = 0.0  ## px/s, projectiles only
@export var duration: float = 0.0  ## s: projectile lifetime or zone duration
@export var pierce: int = 1  ## enemies hit before vanishing; -1 = infinite
@export var color: Color = Color.WHITE
## WeaponData only. Typed as the parent class: a script typing an array with
## itself makes a reference cycle that Godot reports as leaked at exit.
@export var evolves_from: Array[UpgradeData] = []


func damage_at(level: int) -> float:
	return damage + damage_per_level * (level - 1)


func cooldown_at(level: int) -> float:
	return maxf(cooldown - cooldown_per_level * (level - 1), MIN_COOLDOWN)


func amount_at(level: int) -> int:
	return amount + int(amount_per_level * (level - 1))


func area_at(level: int) -> float:
	return area + area_per_level * (level - 1)


func is_evolution() -> bool:
	return not evolves_from.is_empty()
```

`scripts/data/passive_data.gd`:
```gdscript
class_name PassiveData
extends UpgradeData
## A stat bonus. The player adds value_per_level × level to the stat.
## MOVE_SPEED, WEAPON_DAMAGE and RITUAL_DAMAGE are fractions (0.1 = +10%).

## Order is fixed: .tres files store these as ints.
enum Stat { MAX_HP, SAN_REGEN, PICKUP_RADIUS, MOVE_SPEED, WEAPON_DAMAGE, RITUAL_DAMAGE }

@export var stat: Stat = Stat.MAX_HP
@export var value_per_level: float = 0.0
```

`scripts/data/enemy_data.gd`:
```gdscript
class_name EnemyData
extends Resource
## A creature type. Drawn as a circle (sides 0) or a regular polygon.

@export var id: StringName
@export var name_key: String
@export var element: Element.Type = Element.Type.SANGUE
@export var max_hp: float = 10.0
@export var speed: float = 40.0  ## px/s
@export var contact_dps: float = 10.0  ## PV per second while touching the player
@export var xp_value: int = 1
@export var radius: float = 6.0  ## px
@export var sides: int = 0
@export var color: Color = Color.WHITE
@export var is_boss: bool = false
@export var dash_interval: float = 0.0  ## s between dashes; 0 = never dashes
@export var dash_duration: float = 0.5
@export var dash_speed_multiplier: float = 3.0
```

`scripts/data/spawn_phase.gd`:
```gdscript
class_name SpawnPhase
extends Resource
## One stretch of a map's waves. Lasts until the next phase starts.

@export var start_time: float = 0.0  ## seconds into the run
@export var enemies: Array[EnemyData] = []
@export var spawn_interval: float = 1.0  ## seconds between batches
@export var batch_size: int = 3
@export var hp_multiplier: float = 1.0
```

`scripts/data/map_data.gd`:
```gdscript
class_name MapData
extends Resource
## A map: floor colors, timed spawn phases and the boss.

@export var id: StringName
@export var name_key: String
@export var element: Element.Type = Element.Type.SANGUE
@export var ground_color_a: Color = Color.WHITE
@export var ground_color_b: Color = Color.WHITE
@export var phases: Array[SpawnPhase] = []  ## sorted by start_time
@export var boss: EnemyData
@export var boss_time: float = 1080.0  ## seconds
@export var max_enemies: int = 400


func phase_at(time: float) -> SpawnPhase:
	var current: SpawnPhase = null
	for phase in phases:
		if phase.start_time <= time:
			current = phase
	return current
```

`scripts/data/run_config.gd`:
```gdscript
class_name RunConfig
extends Resource
## Everything a run needs: map, multipliers, starting weapon, the level-up pool and
## the player's base stats (classes replace these in M5).

@export var map: MapData
@export var element_chart: ElementChart
@export var starting_weapon: WeaponData
@export var upgrades: Array[UpgradeData] = []

@export_group("Player base stats")
@export var base_max_hp: float = 100.0
@export var base_max_san: float = 100.0
@export var base_san_regen: float = 2.0  ## SAN per second
@export var base_move_speed: float = 90.0  ## px/s
@export var base_pickup_radius: float = 32.0  ## px
```

- [ ] **Step 4: Replace `tests/test_i18n.gd`**

This restores the previous locale instead of forcing `pt_BR` (M0 review follow-up) and checks every text key in `data/`.

```gdscript
extends GutTest

const DataFiles := preload("res://tests/data_files.gd")
const KEY_PROPERTIES: Array[String] = ["name_key", "description_key"]

var _previous_locale := ""


func before_each() -> void:
	_previous_locale = TranslationServer.get_locale()


func after_each() -> void:
	TranslationServer.set_locale(_previous_locale)


func test_game_title_in_pt_br() -> void:
	TranslationServer.set_locale("pt_BR")
	assert_eq(tr("GAME_TITLE"), "Projeto Membrana")


func test_game_title_in_en() -> void:
	TranslationServer.set_locale("en")
	assert_eq(tr("GAME_TITLE"), "Project Membrana")


func test_every_data_text_key_is_translated() -> void:
	for locale in ["pt_BR", "en"]:
		TranslationServer.set_locale(locale)
		for res in DataFiles.all_resources():
			for prop in KEY_PROPERTIES:
				if prop in res:
					var key: String = res.get(prop)
					assert_ne(key, "", "%s has an empty %s" % [res.resource_path, prop])
					assert_ne(tr(key), key, "%s: key %s is missing in %s" % [res.resource_path, key, locale])
```

- [ ] **Step 5: Import, run all, verify pass**

```bash
godot --headless --import
godot --headless -s addons/gut/gut_cmdln.gd -gexit; echo "exit=$?"
```
Expected: all pass, `exit=0`.

- [ ] **Step 6: Commit**

```bash
git add scripts/data tests/
git commit -m "feat: add data resource classes for weapons, enemies and maps

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"
```

---

### Task 5: Loadout and upgrade roll (TDD)

**Files:**
- Create: `scripts/loadout.gd`, `scripts/upgrade_roller.gd`, `tests/test_loadout.gd`, `tests/test_upgrade_roller.gd`

**Interfaces:**
- Consumes: `UpgradeData`, `WeaponData`, `PassiveData` (Task 4).
- Produces:
  - `Loadout.new()`; `signal changed`; `level_of(item: UpgradeData) -> int` (0 if not owned), `owns(item) -> bool`, `can_level(item) -> bool` (false if maxed or consumed by an evolution), `evolution_ready(evolution: WeaponData) -> bool`, `apply(item: UpgradeData)` (adds a level; for an evolution, removes its bases and marks them consumed; ignores invalid applies), `weapons() -> Array[WeaponData]` (owned, insertion order), `passive_bonus(stat: PassiveData.Stat) -> float`.
  - `UpgradeRoller.CHOICES = 3`; `static offerable(pool: Array[UpgradeData], loadout: Loadout) -> Array[UpgradeData]`; `static roll(pool, loadout, rng: RandomNumberGenerator, count: int = CHOICES) -> Array[UpgradeData]` (ready evolutions first, then random picks, no duplicates).

- [ ] **Step 1: Write the failing tests**

`tests/test_loadout.gd`:
```gdscript
extends GutTest


func _weapon(id: StringName, max_level: int = 2) -> WeaponData:
	var w := WeaponData.new()
	w.id = id
	w.max_level = max_level
	return w


func _passive(stat: PassiveData.Stat, value: float) -> PassiveData:
	var p := PassiveData.new()
	p.stat = stat
	p.value_per_level = value
	return p


func test_apply_adds_levels_until_max() -> void:
	var loadout := Loadout.new()
	var gun := _weapon(&"gun")
	assert_eq(loadout.level_of(gun), 0)
	loadout.apply(gun)
	loadout.apply(gun)
	loadout.apply(gun)
	assert_eq(loadout.level_of(gun), 2)
	assert_false(loadout.can_level(gun))


func test_apply_emits_changed() -> void:
	var loadout := Loadout.new()
	watch_signals(loadout)
	loadout.apply(_weapon(&"gun"))
	assert_signal_emitted(loadout, "changed")


func test_weapons_lists_only_weapons() -> void:
	var loadout := Loadout.new()
	var gun := _weapon(&"gun")
	loadout.apply(gun)
	loadout.apply(_passive(PassiveData.Stat.MAX_HP, 20.0))
	assert_eq(loadout.weapons(), [gun] as Array[WeaponData])


func test_passive_bonus_sums_levels() -> void:
	var loadout := Loadout.new()
	var hp := _passive(PassiveData.Stat.MAX_HP, 20.0)
	loadout.apply(hp)
	loadout.apply(hp)
	assert_eq(loadout.passive_bonus(PassiveData.Stat.MAX_HP), 40.0)
	assert_eq(loadout.passive_bonus(PassiveData.Stat.SAN_REGEN), 0.0)


func test_evolution_needs_all_bases_at_max() -> void:
	var loadout := Loadout.new()
	var a := _weapon(&"a")
	var b := _weapon(&"b")
	var evo := _weapon(&"evo", 1)
	evo.evolves_from.append(a)
	evo.evolves_from.append(b)
	loadout.apply(a)
	loadout.apply(a)
	loadout.apply(b)
	assert_false(loadout.evolution_ready(evo))
	loadout.apply(evo)
	assert_false(loadout.owns(evo), "applying an evolution that isn't ready does nothing")
	loadout.apply(b)
	assert_true(loadout.evolution_ready(evo))


func test_evolution_replaces_bases_for_good() -> void:
	var loadout := Loadout.new()
	var a := _weapon(&"a", 1)
	var b := _weapon(&"b", 1)
	var evo := _weapon(&"evo", 1)
	evo.evolves_from.append(a)
	evo.evolves_from.append(b)
	loadout.apply(a)
	loadout.apply(b)
	loadout.apply(evo)
	assert_eq(loadout.weapons(), [evo] as Array[WeaponData])
	assert_false(loadout.can_level(a), "consumed bases can't come back")
	assert_false(loadout.evolution_ready(evo))
```

`tests/test_upgrade_roller.gd`:
```gdscript
extends GutTest


func _item(id: StringName, max_level: int = 3) -> PassiveData:
	var p := PassiveData.new()
	p.id = id
	p.max_level = max_level
	return p


func _pool(count: int) -> Array[UpgradeData]:
	var pool: Array[UpgradeData] = []
	for i in count:
		pool.append(_item(StringName("item_%d" % i)))
	return pool


func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


func test_rolls_three_distinct_choices() -> void:
	var pool := _pool(8)
	for seed_value in 50:
		var choices := UpgradeRoller.roll(pool, Loadout.new(), _rng(seed_value))
		assert_eq(choices.size(), 3)
		var seen := {}
		for item in choices:
			assert_false(seen.has(item), "duplicate choice with seed %d" % seed_value)
			seen[item] = true


func test_never_offers_maxed_items() -> void:
	var pool := _pool(4)
	var loadout := Loadout.new()
	var maxed: UpgradeData = pool[0]
	for i in maxed.max_level:
		loadout.apply(maxed)
	for seed_value in 50:
		assert_does_not_have(UpgradeRoller.roll(pool, loadout, _rng(seed_value)), maxed)


func test_returns_fewer_when_pool_is_small() -> void:
	assert_eq(UpgradeRoller.roll(_pool(2), Loadout.new(), _rng(1)).size(), 2)
	assert_eq(UpgradeRoller.roll(_pool(0), Loadout.new(), _rng(1)).size(), 0)


func test_same_seed_same_choices() -> void:
	var pool := _pool(8)
	assert_eq(UpgradeRoller.roll(pool, Loadout.new(), _rng(7)), UpgradeRoller.roll(pool, Loadout.new(), _rng(7)))


func test_ready_evolution_is_always_offered_and_bases_are_not() -> void:
	var a := WeaponData.new()
	a.max_level = 1
	var b := WeaponData.new()
	b.max_level = 1
	var evo := WeaponData.new()
	evo.max_level = 1
	evo.evolves_from.append(a)
	evo.evolves_from.append(b)
	var pool: Array[UpgradeData] = [a, b, evo]
	pool.append_array(_pool(6))
	var loadout := Loadout.new()
	assert_does_not_have(UpgradeRoller.offerable(pool, loadout), evo)
	loadout.apply(a)
	loadout.apply(b)
	for seed_value in 20:
		var choices := UpgradeRoller.roll(pool, loadout, _rng(seed_value))
		assert_eq(choices[0], evo)
		assert_does_not_have(choices, a)
		assert_does_not_have(choices, b)
	loadout.apply(evo)
	var after := UpgradeRoller.offerable(pool, loadout)
	assert_does_not_have(after, evo)
	assert_does_not_have(after, a)
	assert_does_not_have(after, b)
```

- [ ] **Step 2: Run and verify they fail**

```bash
godot --headless -s addons/gut/gut_cmdln.gd -gexit; echo "exit=$?"
```
Expected: both new files fail to load (`Loadout` / `UpgradeRoller` not declared).

- [ ] **Step 3: Write `scripts/loadout.gd`**

```gdscript
class_name Loadout
extends RefCounted
## What the player owns and at which level: weapons, rituals, passives.
## Evolutions replace their bases, and consumed bases are never offered again.

signal changed

var _levels: Dictionary[UpgradeData, int] = {}
var _consumed: Dictionary[UpgradeData, bool] = {}


func level_of(item: UpgradeData) -> int:
	return _levels.get(item, 0)


func owns(item: UpgradeData) -> bool:
	return _levels.has(item)


func can_level(item: UpgradeData) -> bool:
	return not _consumed.has(item) and level_of(item) < item.max_level


func evolution_ready(evolution: WeaponData) -> bool:
	if owns(evolution) or _consumed.has(evolution):
		return false
	for base in evolution.evolves_from:
		if level_of(base) < base.max_level:
			return false
	return true


func apply(item: UpgradeData) -> void:
	if item is WeaponData and (item as WeaponData).is_evolution():
		var evolution := item as WeaponData
		if not evolution_ready(evolution):
			return
		for base in evolution.evolves_from:
			_levels.erase(base)
			_consumed[base] = true
	elif not can_level(item):
		return
	_levels[item] = level_of(item) + 1
	changed.emit()


func weapons() -> Array[WeaponData]:
	var result: Array[WeaponData] = []
	for item: UpgradeData in _levels:
		if item is WeaponData:
			result.append(item as WeaponData)
	return result


func passive_bonus(stat: PassiveData.Stat) -> float:
	var total := 0.0
	for item: UpgradeData in _levels:
		if item is PassiveData and (item as PassiveData).stat == stat:
			total += (item as PassiveData).value_per_level * _levels[item]
	return total
```

- [ ] **Step 4: Write `scripts/upgrade_roller.gd`**

```gdscript
class_name UpgradeRoller
extends RefCounted
## Picks the level-up choices (spec §3.2): no duplicates, nothing maxed or consumed.
## Ready evolutions always show up first so the player can't miss them.

const CHOICES := 3


static func offerable(pool: Array[UpgradeData], loadout: Loadout) -> Array[UpgradeData]:
	var result: Array[UpgradeData] = []
	for item in pool:
		if item is WeaponData and (item as WeaponData).is_evolution():
			if loadout.evolution_ready(item as WeaponData):
				result.append(item)
		elif loadout.can_level(item):
			result.append(item)
	return result


static func roll(pool: Array[UpgradeData], loadout: Loadout, rng: RandomNumberGenerator, count: int = CHOICES) -> Array[UpgradeData]:
	var picks: Array[UpgradeData] = []
	var rest: Array[UpgradeData] = []
	for item in offerable(pool, loadout):
		if item is WeaponData and (item as WeaponData).is_evolution():
			picks.append(item)
		else:
			rest.append(item)
	while picks.size() < count and not rest.is_empty():
		picks.append(rest.pop_at(rng.randi_range(0, rest.size() - 1)))
	picks.resize(mini(picks.size(), count))
	return picks
```

- [ ] **Step 5: Import, run all, verify pass**

```bash
godot --headless --import
godot --headless -s addons/gut/gut_cmdln.gd -gexit; echo "exit=$?"
```
Expected: all pass, `exit=0`.

- [ ] **Step 6: Commit**

```bash
git add scripts/loadout.gd scripts/upgrade_roller.gd scripts/*.uid tests/
git commit -m "feat: add loadout, evolutions and level-up roll

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"
```

---

### Task 6: Object pool and nearest-target search (TDD)

**Files:**
- Create: `scripts/pool.gd`, `scripts/targeting.gd`, `tests/test_pool.gd`, `tests/test_targeting.gd`
- Delete: `scripts/.gitkeep`

**Interfaces:**
- Produces:
  - `Pool` (Node): `var scene: PackedScene`, `var active: Array[Node]`, `signal created(node: Node)` (once per new instance, including prewarm); `acquire() -> Node` (shown, processing); `release(node: Node)` (safe inside physics callbacks; the node is reusable from the next frame; releasing a non-active node does nothing); `prewarm(count: int)`. Pooled nodes are `CanvasItem`s and children of the pool.
  - `Targeting.nearest(from: Vector2, candidates: Array[Node]) -> Node2D` (null if empty).

- [ ] **Step 1: Write the failing tests**

`tests/test_pool.gd`:
```gdscript
extends GutTest

var _pool: Pool


func before_each() -> void:
	var scene := PackedScene.new()
	var template := Node2D.new()
	scene.pack(template)
	template.free()
	_pool = Pool.new()
	_pool.scene = scene
	add_child_autofree(_pool)


func test_acquire_creates_an_active_visible_child() -> void:
	watch_signals(_pool)
	var node := _pool.acquire() as Node2D
	assert_eq(node.get_parent(), _pool)
	assert_true(node.visible)
	assert_eq(_pool.active, [node] as Array[Node])
	assert_signal_emit_count(_pool, "created", 1)


func test_release_hides_and_reuses_next_frame() -> void:
	var node := _pool.acquire() as Node2D
	_pool.release(node)
	assert_false(node.visible)
	assert_eq(_pool.active.size(), 0)
	await get_tree().process_frame
	assert_eq(node.process_mode, Node.PROCESS_MODE_DISABLED)
	watch_signals(_pool)
	assert_same(_pool.acquire(), node)
	assert_signal_not_emitted(_pool, "created")
	assert_eq(node.process_mode, Node.PROCESS_MODE_INHERIT)


func test_double_release_is_ignored() -> void:
	var node := _pool.acquire()
	_pool.release(node)
	_pool.release(node)
	await get_tree().process_frame
	var first := _pool.acquire()
	var second := _pool.acquire()
	assert_same(first, node)
	assert_ne(second, node, "a node is handed out only once")


func test_prewarm_creates_idle_nodes() -> void:
	watch_signals(_pool)
	_pool.prewarm(5)
	assert_signal_emit_count(_pool, "created", 5)
	assert_eq(_pool.get_child_count(), 5)
	assert_eq(_pool.active.size(), 0)
	_pool.acquire()
	assert_eq(_pool.get_child_count(), 5, "acquire reuses a prewarmed node")
```

`tests/test_targeting.gd`:
```gdscript
extends GutTest


func _node_at(at: Vector2) -> Node2D:
	var node: Node2D = add_child_autofree(Node2D.new())
	node.global_position = at
	return node


func test_nearest_picks_the_closest() -> void:
	var far := _node_at(Vector2(100, 0))
	var near := _node_at(Vector2(-10, 5))
	var candidates: Array[Node] = [far, near]
	assert_eq(Targeting.nearest(Vector2.ZERO, candidates), near)


func test_nearest_of_nothing_is_null() -> void:
	assert_null(Targeting.nearest(Vector2.ZERO, [] as Array[Node]))
```

- [ ] **Step 2: Run and verify they fail**

```bash
godot --headless -s addons/gut/gut_cmdln.gd -gexit; echo "exit=$?"
```
Expected: both new files fail to load.

- [ ] **Step 3: Write `scripts/pool.gd`**

```gdscript
class_name Pool
extends Node
## Reuses nodes instead of creating and freeing them (spec §5.4). Pooled nodes must
## be CanvasItems. Idle nodes are hidden and PROCESS_MODE_DISABLED, which also takes
## physics objects out of the simulation (CollisionObject2D.disable_mode = REMOVE).

signal created(node: Node)

var scene: PackedScene
var active: Array[Node] = []
var _idle: Array[Node] = []


func acquire() -> Node:
	var node: Node = _idle.pop_back() if not _idle.is_empty() else _create()
	node.process_mode = Node.PROCESS_MODE_INHERIT
	node.set_process(true)
	node.set_physics_process(true)
	(node as CanvasItem).show()
	active.append(node)
	return node


## Safe inside physics callbacks: the physics change is deferred, and the node only
## becomes reusable after it.
func release(node: Node) -> void:
	if not active.has(node):
		return
	active.erase(node)  # ponytail: O(n) erase, swap-remove if the profiler flags it
	node.set_process(false)
	node.set_physics_process(false)
	(node as CanvasItem).hide()
	_park.call_deferred(node)


func prewarm(count: int) -> void:
	for i in count:
		var node := _create()
		node.process_mode = Node.PROCESS_MODE_DISABLED
		(node as CanvasItem).hide()
		_idle.append(node)


func _create() -> Node:
	var node := scene.instantiate()
	add_child(node)
	created.emit(node)
	return node


func _park(node: Node) -> void:
	node.process_mode = Node.PROCESS_MODE_DISABLED
	_idle.append(node)
```

- [ ] **Step 4: Write `scripts/targeting.gd`**

```gdscript
class_name Targeting
extends RefCounted
## Target search for weapons.


static func nearest(from: Vector2, candidates: Array[Node]) -> Node2D:
	var best: Node2D = null
	var best_distance := INF
	for candidate in candidates:
		var node := candidate as Node2D
		var distance := from.distance_squared_to(node.global_position)
		if distance < best_distance:
			best_distance = distance
			best = node
	return best
```

- [ ] **Step 5: Remove the placeholder, import, run all, verify pass**

```bash
git rm scripts/.gitkeep
godot --headless --import
godot --headless -s addons/gut/gut_cmdln.gd -gexit; echo "exit=$?"
```
Expected: all pass, `exit=0`.

- [ ] **Step 6: Commit**

```bash
git add scripts/pool.gd scripts/targeting.gd scripts/*.uid tests/
git commit -m "feat: add object pool and nearest-target search

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"
```

---

### Task 7: Input, player, infinite floor, run scene and Play button

**Files:**
- Create: `scripts/game_input.gd`, `scenes/player/player.tscn`, `scenes/player/player.gd`, `scenes/main/ground.gd`, `scenes/main/run.tscn`, `scenes/main/run.gd`, `scenes/main/boot.gd`, `data/maps/sangue.tres`, `data/runs/default_run.tres`, `tests/test_game_input.gd`, `tests/test_player.gd`, `tests/test_run.gd`
- Modify: `scenes/main/boot.tscn`, `tests/test_boot.gd`, `locale/strings.csv`
- Delete: `scenes/player/.gitkeep`

**Interfaces:**
- Consumes: `Health`, `Sanity` (Task 2), `Loadout` (Task 5), `PassiveData`, `MapData`, `RunConfig` (Task 4), `Palette` (Task 1).
- Produces:
  - Input actions `move_left`, `move_right`, `move_up`, `move_down` via `GameInput.ensure_actions()` (idempotent); `GameInput.move_vector() -> Vector2`.
  - `Player` (Node2D, `scenes/player/player.tscn`, children `Hurtbox` Area2D and `Camera2D`): `setup(run_config: RunConfig)`; vars `config`, `health: Health`, `sanity: Sanity`, `loadout: Loadout`, `move_speed`, `pickup_radius`, `weapon_damage_multiplier`, `ritual_damage_multiplier: float`, `facing: Vector2`; `damage_multiplier_for(weapon: WeaponData) -> float`; `signal died`.
  - `Ground.setup(map: MapData, follow: Node2D)`; vars `color_a`, `color_b`.
  - `Run` (Node2D, `scenes/main/run.tscn`, children `Ground`, `Player`): `@export config: RunConfig` (= `data/runs/default_run.tres`), `elapsed: float`, `player: Player`, `ground: Ground`.
  - Boot scene child `PlayButton` (text key `PLAY`) that loads `res://scenes/main/run.tscn`.

- [ ] **Step 1: Write the failing tests**

`tests/test_game_input.gd`:
```gdscript
extends GutTest

const ACTIONS: Array[StringName] = [&"move_left", &"move_right", &"move_up", &"move_down"]


func _kinds(action: StringName) -> Dictionary:
	var kinds := {}
	for event in InputMap.action_get_events(action):
		kinds[event.get_class()] = true
	return kinds


func test_move_actions_have_keys_dpad_and_stick() -> void:
	GameInput.ensure_actions()
	for action in ACTIONS:
		assert_true(InputMap.has_action(action), "%s must exist" % action)
		assert_eq(InputMap.action_get_events(action).size(), 4, "%s: 2 keys + d-pad + stick" % action)
		var kinds := _kinds(action)
		assert_true(kinds.has("InputEventKey"))
		assert_true(kinds.has("InputEventJoypadButton"))
		assert_true(kinds.has("InputEventJoypadMotion"))


func test_ensure_actions_is_idempotent() -> void:
	GameInput.ensure_actions()
	GameInput.ensure_actions()
	assert_eq(InputMap.action_get_events(&"move_left").size(), 4)
```

`tests/test_player.gd`:
```gdscript
extends GutTest

const PLAYER_SCENE := preload("res://scenes/player/player.tscn")

var _player: Player


func before_all() -> void:
	GameInput.ensure_actions()


func before_each() -> void:
	_player = add_child_autofree(PLAYER_SCENE.instantiate())
	_player.setup(RunConfig.new())


func after_each() -> void:
	Input.action_release(&"move_right")


func _passive(stat: PassiveData.Stat, value: float) -> PassiveData:
	var p := PassiveData.new()
	p.stat = stat
	p.value_per_level = value
	return p


func test_starts_with_base_stats() -> void:
	assert_eq(_player.health.current, 100.0)
	assert_eq(_player.sanity.current, 100.0)
	assert_eq(_player.move_speed, 90.0)
	assert_eq(_player.pickup_radius, 32.0)


func test_moves_and_faces_input_direction() -> void:
	Input.action_press(&"move_right")
	simulate(_player, 10, 0.1)
	assert_almost_eq(_player.position.x, 90.0, 0.5)
	assert_eq(_player.facing, Vector2.RIGHT)


func test_max_hp_passive_raises_and_heals() -> void:
	_player.loadout.apply(_passive(PassiveData.Stat.MAX_HP, 20.0))
	assert_eq(_player.health.maximum, 120.0)
	assert_eq(_player.health.current, 120.0)


func test_percentage_passives() -> void:
	_player.loadout.apply(_passive(PassiveData.Stat.MOVE_SPEED, 0.1))
	_player.loadout.apply(_passive(PassiveData.Stat.RITUAL_DAMAGE, 0.2))
	assert_almost_eq(_player.move_speed, 99.0, 0.001)
	var ritual := WeaponData.new()
	ritual.is_ritual = true
	assert_almost_eq(_player.damage_multiplier_for(ritual), 1.2, 0.001)
	assert_eq(_player.damage_multiplier_for(WeaponData.new()), 1.0)


func test_san_regenerates_while_playing() -> void:
	_player.sanity.current = 50.0
	simulate(_player, 10, 0.1)
	assert_almost_eq(_player.sanity.current, 52.0, 0.01)
```

`tests/test_run.gd`:
```gdscript
extends GutTest

const RUN_SCENE := preload("res://scenes/main/run.tscn")


func test_run_sets_up_player_and_floor() -> void:
	var run: Run = add_child_autofree(RUN_SCENE.instantiate())
	assert_not_null(run.player.health)
	assert_eq(run.ground.color_a, run.config.map.ground_color_a)


func test_clock_follows_physics_time() -> void:
	var run: Run = add_child_autofree(RUN_SCENE.instantiate())
	# Called directly: GUT's simulate() would also tick idle pooled nodes.
	run._physics_process(0.5)
	run._physics_process(0.5)
	assert_almost_eq(run.elapsed, 1.0, 0.001)
```

Add to `tests/test_boot.gd`:
```gdscript


func test_boot_has_play_button() -> void:
	var boot: Node = add_child_autofree(load("res://scenes/main/boot.tscn").instantiate())
	var play: Button = boot.get_node("PlayButton")
	assert_eq(play.text, "PLAY")
```

- [ ] **Step 2: Run and verify they fail**

```bash
godot --headless -s addons/gut/gut_cmdln.gd -gexit; echo "exit=$?"
```
Expected: new files fail to load; `test_boot_has_play_button` fails (no `PlayButton`).

- [ ] **Step 3: Write `scripts/game_input.gd`**

```gdscript
class_name GameInput
extends RefCounted
## Movement actions, defined in code so keys and gamepad live in one place.
## Keys use physical positions, so WASD works on QWERTY and ABNT2 keyboards.

const DEADZONE := 0.2
const KEYS := {
	&"move_left": [KEY_A, KEY_LEFT],
	&"move_right": [KEY_D, KEY_RIGHT],
	&"move_up": [KEY_W, KEY_UP],
	&"move_down": [KEY_S, KEY_DOWN],
}
const PAD_BUTTONS := {
	&"move_left": JOY_BUTTON_DPAD_LEFT,
	&"move_right": JOY_BUTTON_DPAD_RIGHT,
	&"move_up": JOY_BUTTON_DPAD_UP,
	&"move_down": JOY_BUTTON_DPAD_DOWN,
}
## action: [axis, direction]
const PAD_AXES := {
	&"move_left": [JOY_AXIS_LEFT_X, -1.0],
	&"move_right": [JOY_AXIS_LEFT_X, 1.0],
	&"move_up": [JOY_AXIS_LEFT_Y, -1.0],
	&"move_down": [JOY_AXIS_LEFT_Y, 1.0],
}


static func ensure_actions() -> void:
	for action: StringName in KEYS:
		if InputMap.has_action(action):
			continue
		InputMap.add_action(action, DEADZONE)
		for keycode in KEYS[action]:
			var key := InputEventKey.new()
			key.physical_keycode = keycode
			InputMap.action_add_event(action, key)
		var button := InputEventJoypadButton.new()
		button.button_index = PAD_BUTTONS[action]
		InputMap.action_add_event(action, button)
		var motion := InputEventJoypadMotion.new()
		motion.axis = PAD_AXES[action][0]
		motion.axis_value = PAD_AXES[action][1]
		InputMap.action_add_event(action, motion)


static func move_vector() -> Vector2:
	return Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
```

- [ ] **Step 4: Write the player**

`scenes/player/player.gd`:
```gdscript
class_name Player
extends Node2D
## The agent. Moves with GameInput, owns PV (Health), SAN (Sanity) and the Loadout,
## and turns passive levels into stats.

signal died

const RADIUS := 6.0

var config: RunConfig
var health: Health
var sanity: Sanity
var loadout := Loadout.new()
var move_speed := 0.0
var pickup_radius := 0.0
var weapon_damage_multiplier := 1.0
var ritual_damage_multiplier := 1.0
var facing := Vector2.RIGHT

@onready var _hurtbox: Area2D = $Hurtbox


func setup(run_config: RunConfig) -> void:
	config = run_config
	health = Health.new(config.base_max_hp)
	sanity = Sanity.new(config.base_max_san, config.base_san_regen)
	health.died.connect(died.emit)
	loadout.changed.connect(_apply_passives)
	_apply_passives()


func damage_multiplier_for(weapon: WeaponData) -> float:
	return ritual_damage_multiplier if weapon.is_ritual else weapon_damage_multiplier


func _physics_process(delta: float) -> void:
	if health == null:
		return
	var input := GameInput.move_vector()
	if input != Vector2.ZERO:
		facing = input.normalized()
	position += input * move_speed * delta
	sanity.tick(delta)


func _apply_passives() -> void:
	health.set_maximum(config.base_max_hp + loadout.passive_bonus(PassiveData.Stat.MAX_HP))
	sanity.regen_per_second = config.base_san_regen + loadout.passive_bonus(PassiveData.Stat.SAN_REGEN)
	pickup_radius = config.base_pickup_radius + loadout.passive_bonus(PassiveData.Stat.PICKUP_RADIUS)
	move_speed = config.base_move_speed * (1.0 + loadout.passive_bonus(PassiveData.Stat.MOVE_SPEED))
	weapon_damage_multiplier = 1.0 + loadout.passive_bonus(PassiveData.Stat.WEAPON_DAMAGE)
	ritual_damage_multiplier = 1.0 + loadout.passive_bonus(PassiveData.Stat.RITUAL_DAMAGE)


func _draw() -> void:
	draw_circle(Vector2.ZERO, RADIUS, Palette.PLAYER)
```

`scenes/player/player.tscn`:
```ini
[gd_scene format=3]

[ext_resource type="Script" path="res://scenes/player/player.gd" id="1_player"]

[sub_resource type="CircleShape2D" id="CircleShape2D_hurtbox"]
radius = 6.0

[node name="Player" type="Node2D"]
z_index = 1
script = ExtResource("1_player")

[node name="Hurtbox" type="Area2D" parent="."]
collision_layer = 1
collision_mask = 2
monitorable = false

[node name="CollisionShape2D" type="CollisionShape2D" parent="Hurtbox"]
shape = SubResource("CircleShape2D_hurtbox")

[node name="Camera2D" type="Camera2D" parent="."]
```

Then `git rm scenes/player/.gitkeep`.

- [ ] **Step 5: Write `scenes/main/ground.gd`**

```gdscript
class_name Ground
extends Node2D
## Infinite floor: a checkerboard drawn once and re-centered on the target in steps
## of one pattern period (two tiles), so it never needs redrawing.

const TILE := 32
const COUNT := 16  ## tiles from center to edge: 512 px covers the 640x360 view plus margin

var color_a := Color.WHITE
var color_b := Color.WHITE
var target: Node2D


func setup(map: MapData, follow: Node2D) -> void:
	color_a = map.ground_color_a
	color_b = map.ground_color_b
	target = follow
	queue_redraw()


func _process(_delta: float) -> void:
	if target != null:
		var period := float(TILE * 2)
		global_position = (target.global_position / period).floor() * period


func _draw() -> void:
	for ix in range(-COUNT, COUNT):
		for iy in range(-COUNT, COUNT):
			var tint := color_a if posmod(ix + iy, 2) == 0 else color_b
			draw_rect(Rect2(ix * TILE, iy * TILE, TILE, TILE), tint)
```

- [ ] **Step 6: Write the map and run config data**

`data/maps/sangue.tres` (waves and boss come in Task 8):
```ini
[gd_resource type="Resource" script_class="MapData" format=3]

[ext_resource type="Script" path="res://scripts/data/map_data.gd" id="1_map"]
[ext_resource type="Script" path="res://scripts/data/spawn_phase.gd" id="2_phase"]

[resource]
script = ExtResource("1_map")
id = &"sangue"
name_key = "MAP_SANGUE_NAME"
element = 1
ground_color_a = Color(0.180, 0.133, 0.184, 1)
ground_color_b = Color(0.243, 0.208, 0.275, 1)
phases = Array[ExtResource("2_phase")]([])
boss_time = 1080.0
max_enemies = 400
```

`data/runs/default_run.tres`:
```ini
[gd_resource type="Resource" script_class="RunConfig" format=3]

[ext_resource type="Script" path="res://scripts/data/run_config.gd" id="1_config"]
[ext_resource type="Resource" path="res://data/maps/sangue.tres" id="2_map"]
[ext_resource type="Resource" path="res://data/element_chart.tres" id="3_chart"]

[resource]
script = ExtResource("1_config")
map = ExtResource("2_map")
element_chart = ExtResource("3_chart")
```

- [ ] **Step 7: Write the run scene**

`scenes/main/run.gd`:
```gdscript
class_name Run
extends Node2D
## One run: owns the player, the world and the run clock. Other nodes reach shared
## state (config, player, pools) through this node.

@export var config: RunConfig

var elapsed := 0.0

@onready var player: Player = $Player
@onready var ground: Ground = $Ground


func _ready() -> void:
	GameInput.ensure_actions()
	player.setup(config)
	ground.setup(config.map, player)


func _physics_process(delta: float) -> void:
	elapsed += delta
```

`scenes/main/run.tscn`:
```ini
[gd_scene format=3]

[ext_resource type="Script" path="res://scenes/main/run.gd" id="1_run"]
[ext_resource type="Resource" path="res://data/runs/default_run.tres" id="2_config"]
[ext_resource type="Script" path="res://scenes/main/ground.gd" id="3_ground"]
[ext_resource type="PackedScene" path="res://scenes/player/player.tscn" id="4_player"]

[node name="Run" type="Node2D"]
script = ExtResource("1_run")
config = ExtResource("2_config")

[node name="Ground" type="Node2D" parent="."]
z_index = -10
script = ExtResource("3_ground")

[node name="Player" parent="." instance=ExtResource("4_player")]
```

- [ ] **Step 8: Add the Play button to boot**

`scenes/main/boot.gd`:
```gdscript
extends Control
## Title screen until the hub exists (M5): title and a Play button.

const RUN_SCENE := "res://scenes/main/run.tscn"

@onready var _play: Button = $PlayButton


func _ready() -> void:
	GameInput.ensure_actions()
	_play.pressed.connect(_on_play_pressed)
	_play.grab_focus()


func _on_play_pressed() -> void:
	get_tree().change_scene_to_file(RUN_SCENE)
```

Replace `scenes/main/boot.tscn` with:
```ini
[gd_scene format=3]

[ext_resource type="Script" path="res://scenes/main/boot.gd" id="1_boot"]

[node name="Boot" type="Control"]
layout_mode = 3
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
script = ExtResource("1_boot")

[node name="Title" type="Label" parent="."]
layout_mode = 1
anchors_preset = 8
anchor_left = 0.5
anchor_top = 0.5
anchor_right = 0.5
anchor_bottom = 0.5
offset_top = -40.0
offset_bottom = -17.0
grow_horizontal = 2
grow_vertical = 2
text = "GAME_TITLE"
horizontal_alignment = 1
vertical_alignment = 1

[node name="PlayButton" type="Button" parent="."]
layout_mode = 1
anchors_preset = 8
anchor_left = 0.5
anchor_top = 0.5
anchor_right = 0.5
anchor_bottom = 0.5
offset_left = -60.0
offset_top = 0.0
offset_right = 60.0
offset_bottom = 31.0
grow_horizontal = 2
grow_vertical = 2
text = "PLAY"
```

- [ ] **Step 9: Add strings to `locale/strings.csv`**

```csv
PLAY,Jogar,Play
MAP_SANGUE_NAME,Sangue,Blood
```

- [ ] **Step 10: Import, run all, verify pass**

```bash
godot --headless --import
godot --headless -s addons/gut/gut_cmdln.gd -gexit; echo "exit=$?"
```
Expected: all pass, `exit=0`.

- [ ] **Step 11: Quick look in the web build**

```bash
mkdir -p build/web && godot --headless --export-release "Web" build/web/index.html
python3 -m http.server 8060 --directory build/web
```
Open http://localhost:8060 in the built-in browser pane, click Jogar/Play, then move with WASD/arrows. Expected: a light circle on a dark checkerboard floor; the floor scrolls with no visible edge; no console errors. Stop the server.

- [ ] **Step 12: Commit**

```bash
git add scripts/game_input.gd scripts/*.uid scenes/ data/ locale/strings.csv tests/
git commit -m "feat: add player movement, infinite floor and run scene

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"
```

---

### Task 8: Sangue creatures, wave spawner and contact damage

**Files:**
- Create: `scenes/enemies/enemy.tscn`, `scenes/enemies/enemy.gd`, `scenes/enemies/spawner.gd`, `data/enemies/clot.tres`, `data/enemies/crawler.tres`, `data/enemies/vein.tres`, `data/enemies/brute.tres`, `data/enemies/swarm.tres`, `data/enemies/heart.tres`, `tests/test_enemy.gd`, `tests/test_spawner.gd`
- Modify: `data/maps/sangue.tres`, `scenes/main/run.gd`, `scenes/player/player.gd`, `tests/test_run.gd`, `locale/strings.csv`
- Delete: `scenes/enemies/.gitkeep`

**Interfaces:**
- Consumes: `Pool` (Task 6), `EnemyData`, `MapData`, `SpawnPhase` (Task 4), `Player`, `Run` (Task 7).
- Produces:
  - `Enemy` (Area2D, layer 2): `activate(enemy_data: EnemyData, at: Vector2, chase: Node2D, hp_multiplier: float)`, `take_hit(amount: float)`, vars `data: EnemyData`, `hp: float`, `target: Node2D`; `signal died(enemy: Enemy)` (once); `static regular_polygon(sides: int, radius: float) -> PackedVector2Array`.
  - `Spawner` (Node): consts `SPAWN_RADIUS = 400.0`, `RECYCLE_DISTANCE = 650.0`; var `enabled: bool = true`; `setup(map_data: MapData, chase: Node2D, enemy_pool: Pool)`, `update(elapsed: float, delta: float)`, `spawn(data: EnemyData, hp_multiplier: float) -> Enemy`, `recycle_far()`; signals `enemy_killed(enemy: Enemy)` (after the enemy is released) and `boss_spawned(boss: Enemy)`.
  - `Run` gains `kills: int`, `boss: Enemy` (null when no boss alive), `enemy_pool: Pool`, `spawner: Spawner`.
  - `Player` gains `invulnerable: bool` and contact damage (sum of `contact_dps` of touching enemies).

- [ ] **Step 1: Write the failing tests**

`tests/test_enemy.gd`:
```gdscript
extends GutTest

const ENEMY_SCENE := preload("res://scenes/enemies/enemy.tscn")

var _enemy: Enemy
var _target: Node2D
var _data: EnemyData


func before_each() -> void:
	_data = EnemyData.new()
	_data.max_hp = 10.0
	_data.speed = 40.0
	_data.radius = 7.0
	_target = add_child_autofree(Node2D.new())
	_target.global_position = Vector2(1000, 0)
	_enemy = add_child_autofree(ENEMY_SCENE.instantiate())
	_enemy.activate(_data, Vector2.ZERO, _target, 2.0)


func test_activate_configures_from_data() -> void:
	assert_eq(_enemy.hp, 20.0)
	assert_eq(_enemy.global_position, Vector2.ZERO)
	assert_eq((_enemy.get_node("CollisionShape2D").shape as CircleShape2D).radius, 7.0)


func test_shapes_are_not_shared_between_enemies() -> void:
	var other: Enemy = add_child_autofree(ENEMY_SCENE.instantiate())
	assert_ne(other.get_node("CollisionShape2D").shape, _enemy.get_node("CollisionShape2D").shape)


func test_died_is_emitted_once() -> void:
	watch_signals(_enemy)
	_enemy.take_hit(15.0)
	assert_signal_not_emitted(_enemy, "died")
	_enemy.take_hit(15.0)
	_enemy.take_hit(15.0)
	assert_signal_emit_count(_enemy, "died", 1)


func test_walks_toward_target() -> void:
	simulate(_enemy, 10, 0.1)
	assert_almost_eq(_enemy.global_position.x, 40.0, 0.01)


func test_dash_multiplies_speed() -> void:
	_data.dash_interval = 4.0
	_data.dash_duration = 0.5
	_data.dash_speed_multiplier = 3.0
	_enemy.activate(_data, Vector2.ZERO, _target, 1.0)
	_enemy._dash_timer = 0.0
	simulate(_enemy, 1, 0.1)
	assert_almost_eq(_enemy.global_position.x, 12.0, 0.01)


func test_regular_polygon() -> void:
	var points := Enemy.regular_polygon(4, 10.0)
	assert_eq(points.size(), 4)
	assert_almost_eq(points[0].distance_to(Vector2(0, -10)), 0.0, 0.001)
```

`tests/test_spawner.gd`:
```gdscript
extends GutTest

const ENEMY_SCENE := preload("res://scenes/enemies/enemy.tscn")

var _player: Node2D
var _pool: Pool
var _spawner: Spawner
var _map: MapData


func before_each() -> void:
	_player = add_child_autofree(Node2D.new())
	_player.global_position = Vector2(100, 50)
	_pool = Pool.new()
	_pool.scene = ENEMY_SCENE
	add_child_autofree(_pool)
	var creature := EnemyData.new()
	creature.max_hp = 5.0
	var phase := SpawnPhase.new()
	phase.enemies.append(creature)
	phase.spawn_interval = 1.0
	phase.batch_size = 3
	_map = MapData.new()
	_map.phases.append(phase)
	_map.max_enemies = 5
	_map.boss = EnemyData.new()
	_map.boss.is_boss = true
	_map.boss_time = 10.0
	_spawner = Spawner.new()
	add_child_autofree(_spawner)
	_spawner.setup(_map, _player, _pool)


func test_spawns_a_batch_on_the_ring() -> void:
	_spawner.update(0.0, 0.016)
	assert_eq(_pool.active.size(), 3)
	for node in _pool.active:
		var distance := (node as Enemy).global_position.distance_to(_player.global_position)
		assert_almost_eq(distance, Spawner.SPAWN_RADIUS, 0.01)


func test_waits_for_the_interval() -> void:
	_spawner.update(0.0, 0.016)
	_spawner.update(0.1, 0.5)
	assert_eq(_pool.active.size(), 3)


func test_respects_max_enemies() -> void:
	_spawner.update(0.0, 0.016)
	_spawner.update(1.0, 1.0)
	_spawner.update(2.0, 1.0)
	assert_eq(_pool.active.size(), 5)


func test_spawns_boss_once_at_boss_time() -> void:
	watch_signals(_spawner)
	_spawner.update(9.0, 0.016)
	assert_signal_not_emitted(_spawner, "boss_spawned")
	_spawner.update(10.0, 0.016)
	_spawner.update(11.0, 0.016)
	assert_signal_emit_count(_spawner, "boss_spawned", 1)


func test_disabled_spawner_does_nothing() -> void:
	_spawner.enabled = false
	_spawner.update(100.0, 1.0)
	assert_eq(_pool.active.size(), 0)


func test_killed_enemy_goes_back_to_pool() -> void:
	watch_signals(_spawner)
	var enemy := _spawner.spawn(_map.phases[0].enemies[0], 1.0)
	enemy.take_hit(999.0)
	assert_signal_emitted(_spawner, "enemy_killed")
	assert_eq(_pool.active.size(), 0)


func test_far_enemies_are_moved_back_to_the_ring() -> void:
	var enemy := _spawner.spawn(_map.phases[0].enemies[0], 1.0)
	enemy.global_position = _player.global_position + Vector2(2000, 0)
	_spawner.recycle_far()
	assert_almost_eq(enemy.global_position.distance_to(_player.global_position), Spawner.SPAWN_RADIUS, 0.01)


func test_boss_is_never_recycled() -> void:
	var boss := _spawner.spawn(_map.boss, 1.0)
	boss.global_position = _player.global_position + Vector2(2000, 0)
	_spawner.recycle_far()
	assert_almost_eq(boss.global_position.distance_to(_player.global_position), 2000.0, 0.01)
```

Add to `tests/test_run.gd`:
```gdscript


func test_touching_enemy_hurts_player() -> void:
	var run: Run = add_child_autofree(RUN_SCENE.instantiate())
	run.spawner.enabled = false
	var data := EnemyData.new()
	data.max_hp = 1000000.0
	data.speed = 0.0
	data.contact_dps = 10.0
	var enemy := run.spawner.spawn(data, 1.0)
	enemy.global_position = run.player.global_position
	for i in 5:
		await get_tree().physics_frame
	assert_lt(run.player.health.current, run.player.health.maximum)


func test_invulnerable_player_takes_no_damage() -> void:
	var run: Run = add_child_autofree(RUN_SCENE.instantiate())
	run.spawner.enabled = false
	run.player.invulnerable = true
	var data := EnemyData.new()
	data.max_hp = 1000000.0
	data.speed = 0.0
	var enemy := run.spawner.spawn(data, 1.0)
	enemy.global_position = run.player.global_position
	for i in 5:
		await get_tree().physics_frame
	assert_eq(run.player.health.current, run.player.health.maximum)


func test_kills_are_counted() -> void:
	var run: Run = add_child_autofree(RUN_SCENE.instantiate())
	run.spawner.enabled = false
	var data := EnemyData.new()
	data.xp_value = 0
	run.spawner.spawn(data, 1.0).take_hit(999.0)
	assert_eq(run.kills, 1)
```

- [ ] **Step 2: Run and verify they fail**

```bash
godot --headless -s addons/gut/gut_cmdln.gd -gexit; echo "exit=$?"
```
Expected: new files fail to load; new `test_run.gd` tests fail (`spawner` missing).

- [ ] **Step 3: Write the enemy**

`scenes/enemies/enemy.gd`:
```gdscript
class_name Enemy
extends Area2D
## Pooled creature. Walks straight at its target; creatures with dash_interval > 0
## dash periodically. Emits died once when PV reaches 0; the spawner returns it to
## the pool. Doesn't monitor (cheaper): weapons and the player detect it.

signal died(enemy: Enemy)

var data: EnemyData
var hp := 0.0
var target: Node2D
var _dash_timer := 0.0
var _dash_left := 0.0

@onready var _shape: CircleShape2D = $CollisionShape2D.shape


func activate(enemy_data: EnemyData, at: Vector2, chase: Node2D, hp_multiplier: float) -> void:
	data = enemy_data
	hp = data.max_hp * hp_multiplier
	target = chase
	global_position = at
	_shape.radius = data.radius
	_dash_timer = data.dash_interval
	_dash_left = 0.0
	queue_redraw()


func take_hit(amount: float) -> void:
	if hp <= 0.0:
		return
	hp -= amount
	if hp <= 0.0:
		died.emit(self)


func _physics_process(delta: float) -> void:
	if target == null:
		return
	var speed := data.speed
	if data.dash_interval > 0.0:
		_dash_timer -= delta
		if _dash_timer <= 0.0:
			_dash_timer = data.dash_interval
			_dash_left = data.dash_duration
		if _dash_left > 0.0:
			_dash_left -= delta
			speed *= data.dash_speed_multiplier
	# ponytail: no separation between enemies, add a cheap push-apart if crowds look bad
	global_position += global_position.direction_to(target.global_position) * speed * delta


func _draw() -> void:
	if data == null:
		return
	if data.sides < 3:
		draw_circle(Vector2.ZERO, data.radius, data.color)
	else:
		draw_colored_polygon(regular_polygon(data.sides, data.radius), data.color)


static func regular_polygon(sides: int, radius: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in sides:
		points.append(Vector2.from_angle(TAU * i / sides - PI / 2.0) * radius)
	return points
```

`scenes/enemies/enemy.tscn` (the shape is `resource_local_to_scene`, so each enemy gets its own copy):
```ini
[gd_scene format=3]

[ext_resource type="Script" path="res://scenes/enemies/enemy.gd" id="1_enemy"]

[sub_resource type="CircleShape2D" id="CircleShape2D_body"]
resource_local_to_scene = true
radius = 6.0

[node name="Enemy" type="Area2D"]
collision_layer = 2
collision_mask = 0
monitoring = false
script = ExtResource("1_enemy")

[node name="CollisionShape2D" type="CollisionShape2D" parent="."]
shape = SubResource("CircleShape2D_body")
```

Then `git rm scenes/enemies/.gitkeep`.

- [ ] **Step 4: Write `scenes/enemies/spawner.gd`**

```gdscript
class_name Spawner
extends Node
## Spawns the map's creatures on a ring just outside the view, following the map's
## timed phases, plus the boss once at MapData.boss_time. Enemies left too far
## behind are moved back onto the ring instead of despawning.

signal enemy_killed(enemy: Enemy)
signal boss_spawned(boss: Enemy)

const SPAWN_RADIUS := 400.0  ## px; the 640x360 view's half-diagonal is ~367
const RECYCLE_DISTANCE := 650.0

var enabled := true
var map: MapData
var player: Node2D
var pool: Pool
var rng := RandomNumberGenerator.new()
var _timer := 0.0
var _boss_spawned := false


func setup(map_data: MapData, chase: Node2D, enemy_pool: Pool) -> void:
	map = map_data
	player = chase
	pool = enemy_pool
	pool.created.connect(_on_enemy_created)


func update(elapsed: float, delta: float) -> void:
	if not enabled:
		return
	if not _boss_spawned and map.boss != null and elapsed >= map.boss_time:
		_boss_spawned = true
		boss_spawned.emit(spawn(map.boss, 1.0))
	var phase := map.phase_at(elapsed)
	if phase == null or phase.enemies.is_empty():
		return
	_timer -= delta
	if _timer > 0.0:
		return
	_timer = phase.spawn_interval
	for i in phase.batch_size:
		if pool.active.size() >= map.max_enemies:
			break
		spawn(phase.enemies[rng.randi_range(0, phase.enemies.size() - 1)], phase.hp_multiplier)
	recycle_far()


func spawn(data: EnemyData, hp_multiplier: float) -> Enemy:
	var enemy := pool.acquire() as Enemy
	enemy.activate(data, _ring_point(), player, hp_multiplier)
	return enemy


func recycle_far() -> void:
	for node in pool.active:
		var enemy := node as Enemy
		if not enemy.data.is_boss and enemy.global_position.distance_to(player.global_position) > RECYCLE_DISTANCE:
			enemy.global_position = _ring_point()


func _ring_point() -> Vector2:
	return player.global_position + Vector2.from_angle(rng.randf() * TAU) * SPAWN_RADIUS


func _on_enemy_created(node: Node) -> void:
	(node as Enemy).died.connect(_on_enemy_died)


func _on_enemy_died(enemy: Enemy) -> void:
	pool.release(enemy)
	enemy_killed.emit(enemy)
```

- [ ] **Step 5: Write the creature data**

All Sangue (`element = 1`), names are original. Colors are Resurrect 64 (`b33831`, `e83b3b`, `ae2334`, `cf657f`, `f68181`, boss `831c5d`).

`data/enemies/clot.tres`:
```ini
[gd_resource type="Resource" script_class="EnemyData" format=3]

[ext_resource type="Script" path="res://scripts/data/enemy_data.gd" id="1_enemy"]

[resource]
script = ExtResource("1_enemy")
id = &"clot"
name_key = "ENEMY_CLOT_NAME"
element = 1
max_hp = 8.0
speed = 35.0
contact_dps = 8.0
xp_value = 1
radius = 6.0
sides = 0
color = Color(0.702, 0.220, 0.192, 1)
```

`data/enemies/crawler.tres`: same header and `ext_resource`, then:
```ini
[resource]
script = ExtResource("1_enemy")
id = &"crawler"
name_key = "ENEMY_CRAWLER_NAME"
element = 1
max_hp = 6.0
speed = 70.0
contact_dps = 6.0
xp_value = 1
radius = 5.0
sides = 3
color = Color(0.910, 0.231, 0.231, 1)
```

`data/enemies/vein.tres`: same header and `ext_resource`, then:
```ini
[resource]
script = ExtResource("1_enemy")
id = &"vein"
name_key = "ENEMY_VEIN_NAME"
element = 1
max_hp = 20.0
speed = 45.0
contact_dps = 10.0
xp_value = 2
radius = 7.0
sides = 4
color = Color(0.682, 0.137, 0.204, 1)
```

`data/enemies/brute.tres`: same header and `ext_resource`, then:
```ini
[resource]
script = ExtResource("1_enemy")
id = &"brute"
name_key = "ENEMY_BRUTE_NAME"
element = 1
max_hp = 70.0
speed = 28.0
contact_dps = 20.0
xp_value = 5
radius = 11.0
sides = 6
color = Color(0.812, 0.396, 0.498, 1)
```

`data/enemies/swarm.tres`: same header and `ext_resource`, then:
```ini
[resource]
script = ExtResource("1_enemy")
id = &"swarm"
name_key = "ENEMY_SWARM_NAME"
element = 1
max_hp = 3.0
speed = 95.0
contact_dps = 4.0
xp_value = 1
radius = 3.0
sides = 0
color = Color(0.965, 0.506, 0.506, 1)
```

`data/enemies/heart.tres` (the boss: dashes every 4 s):
```ini
[gd_resource type="Resource" script_class="EnemyData" format=3]

[ext_resource type="Script" path="res://scripts/data/enemy_data.gd" id="1_enemy"]

[resource]
script = ExtResource("1_enemy")
id = &"heart"
name_key = "BOSS_HEART_NAME"
element = 1
max_hp = 6000.0
speed = 40.0
contact_dps = 40.0
xp_value = 0
radius = 24.0
sides = 8
color = Color(0.514, 0.110, 0.365, 1)
is_boss = true
dash_interval = 4.0
dash_duration = 0.6
dash_speed_multiplier = 3.5
```

- [ ] **Step 6: Replace `data/maps/sangue.tres` with waves and boss**

```ini
[gd_resource type="Resource" script_class="MapData" format=3]

[ext_resource type="Script" path="res://scripts/data/map_data.gd" id="1_map"]
[ext_resource type="Script" path="res://scripts/data/spawn_phase.gd" id="2_phase"]
[ext_resource type="Script" path="res://scripts/data/enemy_data.gd" id="3_enemy"]
[ext_resource type="Resource" path="res://data/enemies/clot.tres" id="4_clot"]
[ext_resource type="Resource" path="res://data/enemies/crawler.tres" id="5_crawler"]
[ext_resource type="Resource" path="res://data/enemies/vein.tres" id="6_vein"]
[ext_resource type="Resource" path="res://data/enemies/brute.tres" id="7_brute"]
[ext_resource type="Resource" path="res://data/enemies/swarm.tres" id="8_swarm"]
[ext_resource type="Resource" path="res://data/enemies/heart.tres" id="9_heart"]

[sub_resource type="Resource" id="Resource_phase0"]
script = ExtResource("2_phase")
start_time = 0.0
enemies = Array[ExtResource("3_enemy")]([ExtResource("4_clot")])
spawn_interval = 1.0
batch_size = 2
hp_multiplier = 1.0

[sub_resource type="Resource" id="Resource_phase1"]
script = ExtResource("2_phase")
start_time = 120.0
enemies = Array[ExtResource("3_enemy")]([ExtResource("4_clot"), ExtResource("5_crawler")])
spawn_interval = 0.9
batch_size = 3
hp_multiplier = 1.0

[sub_resource type="Resource" id="Resource_phase2"]
script = ExtResource("2_phase")
start_time = 300.0
enemies = Array[ExtResource("3_enemy")]([ExtResource("4_clot"), ExtResource("5_crawler"), ExtResource("6_vein")])
spawn_interval = 0.8
batch_size = 4
hp_multiplier = 1.2

[sub_resource type="Resource" id="Resource_phase3"]
script = ExtResource("2_phase")
start_time = 540.0
enemies = Array[ExtResource("3_enemy")]([ExtResource("5_crawler"), ExtResource("6_vein"), ExtResource("7_brute")])
spawn_interval = 0.7
batch_size = 5
hp_multiplier = 1.5

[sub_resource type="Resource" id="Resource_phase4"]
script = ExtResource("2_phase")
start_time = 780.0
enemies = Array[ExtResource("3_enemy")]([ExtResource("6_vein"), ExtResource("7_brute"), ExtResource("8_swarm")])
spawn_interval = 0.6
batch_size = 7
hp_multiplier = 2.0

[sub_resource type="Resource" id="Resource_phase5"]
script = ExtResource("2_phase")
start_time = 960.0
enemies = Array[ExtResource("3_enemy")]([ExtResource("4_clot"), ExtResource("5_crawler"), ExtResource("6_vein"), ExtResource("7_brute"), ExtResource("8_swarm")])
spawn_interval = 0.5
batch_size = 8
hp_multiplier = 2.5

[resource]
script = ExtResource("1_map")
id = &"sangue"
name_key = "MAP_SANGUE_NAME"
element = 1
ground_color_a = Color(0.180, 0.133, 0.184, 1)
ground_color_b = Color(0.243, 0.208, 0.275, 1)
phases = Array[ExtResource("2_phase")]([SubResource("Resource_phase0"), SubResource("Resource_phase1"), SubResource("Resource_phase2"), SubResource("Resource_phase3"), SubResource("Resource_phase4"), SubResource("Resource_phase5")])
boss = ExtResource("9_heart")
boss_time = 1080.0
max_enemies = 400
```

- [ ] **Step 7: Add contact damage to `scenes/player/player.gd`**

Add the var under `var facing := Vector2.RIGHT`:
```gdscript
var invulnerable := false  ## stress test only
```

At the end of `_physics_process`, after `sanity.tick(delta)`, add:
```gdscript
	_take_contact_damage(delta)
```

Add this function after `_physics_process`:
```gdscript
func _take_contact_damage(delta: float) -> void:
	if invulnerable:
		return
	var dps := 0.0
	for area in _hurtbox.get_overlapping_areas():
		var enemy := area as Enemy
		if enemy != null and enemy.hp > 0.0:
			dps += enemy.data.contact_dps
	if dps > 0.0:
		health.take_damage(dps * delta)
```

And update the class doc comment's last line to: `## and turns passive levels into stats. Touching enemies deal contact_dps per second.`

- [ ] **Step 8: Replace `scenes/main/run.gd`**

```gdscript
class_name Run
extends Node2D
## One run: owns the player, the world, the pools and the run clock. Other nodes
## reach shared state (config, player, pools) through this node.

const ENEMY_SCENE := preload("res://scenes/enemies/enemy.tscn")

@export var config: RunConfig

var elapsed := 0.0
var kills := 0
var boss: Enemy = null
var enemy_pool: Pool
var spawner: Spawner

@onready var player: Player = $Player
@onready var ground: Ground = $Ground


func _ready() -> void:
	GameInput.ensure_actions()
	player.setup(config)
	ground.setup(config.map, player)
	# Wire signals before prewarming so prewarmed nodes get connected too.
	enemy_pool = _make_pool(ENEMY_SCENE)
	spawner = Spawner.new()
	add_child(spawner)
	spawner.setup(config.map, player, enemy_pool)
	spawner.enemy_killed.connect(_on_enemy_killed)
	spawner.boss_spawned.connect(_on_boss_spawned)
	enemy_pool.prewarm(300)


func _physics_process(delta: float) -> void:
	elapsed += delta
	spawner.update(elapsed, delta)


func _make_pool(scene: PackedScene) -> Pool:
	var pool := Pool.new()
	pool.scene = scene
	add_child(pool)
	return pool


func _on_enemy_killed(enemy: Enemy) -> void:
	kills += 1
	if enemy == boss:
		boss = null


func _on_boss_spawned(new_boss: Enemy) -> void:
	boss = new_boss
```

- [ ] **Step 9: Add strings to `locale/strings.csv`**

```csv
ENEMY_CLOT_NAME,Coágulo,Clot
ENEMY_CRAWLER_NAME,Rastejante Rubro,Crimson Crawler
ENEMY_VEIN_NAME,Veia Errante,Wandering Vein
ENEMY_BRUTE_NAME,Bruto Hemático,Hematic Brute
ENEMY_SWARM_NAME,Enxame de Gotas,Droplet Swarm
BOSS_HEART_NAME,Coração Insaciável,Insatiable Heart
```

- [ ] **Step 10: Import, run all, verify pass**

```bash
godot --headless --import
godot --headless -s addons/gut/gut_cmdln.gd -gexit; echo "exit=$?"
```
Expected: all pass (including the palette and i18n data checks over the new `.tres`), `exit=0`.

- [ ] **Step 11: Commit**

```bash
git add scenes/ data/ locale/strings.csv tests/
git commit -m "feat: add Sangue creatures, wave spawner and contact damage

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"
```

---

### Task 9: Weapon base, projectiles, Pistola and Faca

**Files:**
- Create: `scenes/weapons/weapon.gd`, `scenes/weapons/projectile.tscn`, `scenes/weapons/projectile.gd`, `scenes/weapons/projectile_weapon.gd`, `scenes/weapons/pistol.tscn`, `scenes/weapons/knife.gd`, `scenes/weapons/knife.tscn`, `data/weapons/pistol.tres`, `data/weapons/knife.tres`, `tests/test_weapons.gd`
- Modify: `scenes/main/run.gd`, `data/runs/default_run.tres`, `locale/strings.csv`
- Delete: `scenes/weapons/.gitkeep`

**Interfaces:**
- Consumes: `Run` (`player`, `enemy_pool`, `config.element_chart`, `spawner`) (Task 8), `Pool`, `Targeting` (Task 6), `WeaponData` (Task 4), `ElementChart.damage` (Task 3), `Sanity.try_spend` (Task 2).
- Produces:
  - `Weapon` (Node2D, child of the player): `setup(weapon_data: WeaponData, owner_run: Run)`, `level() -> int`, `hit(enemy: Enemy)` (applies Element multiplier and player damage bonus), var `shots: int`; overridable `_has_target() -> bool` and `_fire(lvl: int)`. Rituals spend `san_cost` per shot and wait when SAN is short.
  - `Projectile` (pooled Area2D, mask 2): `launch(from_weapon: Weapon, at: Vector2, direction: Vector2, speed: float, size: float, pierce: int, lifetime: float, tint: Color, pool: Pool)`.
  - `projectile_weapon.gd` (extends Weapon, `@export spread: float`) used by `pistol.tscn` (and `ash.tscn` in Task 10).
  - `Run` gains `projectile_pool: Pool`, `weapon_nodes: Dictionary[WeaponData, Weapon]` (kept in sync with `player.loadout`). The run starts with `config.starting_weapon` (Pistola).
  - `res://data/weapons/pistol.tres`, `res://data/weapons/knife.tres`.

- [ ] **Step 1: Write the failing test `tests/test_weapons.gd`**

```gdscript
extends GutTest

const RUN_SCENE := preload("res://scenes/main/run.tscn")
const PISTOL := preload("res://data/weapons/pistol.tres")
const KNIFE := preload("res://data/weapons/knife.tres")

var _run: Run


func before_each() -> void:
	_run = add_child_autofree(RUN_SCENE.instantiate())
	_run.spawner.enabled = false


func _tough_enemy(offset: Vector2) -> Enemy:
	var data := EnemyData.new()
	data.max_hp = 1000.0
	data.speed = 0.0
	data.contact_dps = 0.0
	var enemy := _run.spawner.spawn(data, 1.0)
	enemy.global_position = _run.player.global_position + offset
	return enemy


func _physics_frames(count: int) -> void:
	for i in count:
		await get_tree().physics_frame


func _ritual(cost: float) -> WeaponData:
	var ritual := WeaponData.new()
	ritual.id = &"test_ritual"
	ritual.is_ritual = true
	ritual.san_cost = cost
	ritual.cooldown = 5.0
	ritual.speed = 100.0
	ritual.duration = 1.0
	ritual.scene = load("res://scenes/weapons/pistol.tscn")
	return ritual


func test_run_starts_with_the_pistol() -> void:
	assert_eq(_run.player.loadout.weapons(), [PISTOL] as Array[WeaponData])
	assert_true(_run.weapon_nodes.has(PISTOL))


func test_pistol_hits_the_nearest_enemy() -> void:
	var near := _tough_enemy(Vector2(40, 0))
	var far := _tough_enemy(Vector2(-150, 0))
	await _physics_frames(30)
	assert_lt(near.hp, 1000.0)
	assert_eq(far.hp, 1000.0)


func test_weapons_hold_fire_without_enemies() -> void:
	await _physics_frames(5)
	assert_eq(_run.weapon_nodes[PISTOL].shots, 0)


func test_knife_hits_only_what_is_in_front() -> void:
	_run.player.loadout.apply(KNIFE)
	_run.player.facing = Vector2.LEFT
	var front := _tough_enemy(Vector2(-20, 0))
	var behind := _tough_enemy(Vector2(60, 0))
	await _physics_frames(5)
	assert_lt(front.hp, 1000.0)
	assert_eq(behind.hp, 1000.0)


func test_ritual_spends_san_when_it_fires() -> void:
	_tough_enemy(Vector2(40, 0))
	var ritual := _ritual(30.0)
	_run.player.loadout.apply(ritual)
	await _physics_frames(2)
	assert_eq(_run.weapon_nodes[ritual].shots, 1)
	assert_almost_eq(_run.player.sanity.current, 70.0, 1.0)


func test_ritual_waits_for_san() -> void:
	_tough_enemy(Vector2(40, 0))
	_run.player.sanity.current = 0.0
	var ritual := _ritual(30.0)
	_run.player.loadout.apply(ritual)
	await _physics_frames(5)
	assert_eq(_run.weapon_nodes[ritual].shots, 0)
	_run.player.sanity.current = 100.0
	await _physics_frames(2)
	assert_eq(_run.weapon_nodes[ritual].shots, 1)


func test_basic_weapons_ignore_san() -> void:
	_tough_enemy(Vector2(40, 0))
	_run.player.sanity.current = 0.0
	await _physics_frames(2)
	assert_gt(_run.weapon_nodes[PISTOL].shots, 0)
	assert_lt(_run.player.sanity.current, 1.0)
```

- [ ] **Step 2: Run and verify it fails**

```bash
godot --headless -s addons/gut/gut_cmdln.gd -gexit -gtest=res://tests/test_weapons.gd; echo "exit=$?"
```
Expected: fails to load (`pistol.tres` missing).

- [ ] **Step 3: Write `scenes/weapons/weapon.gd`**

```gdscript
class_name Weapon
extends Node2D
## Base for every weapon and ritual (spec §3.3). Counts down its cooldown and fires
## when there is a target. Rituals also need SAN: without enough they wait and retry
## every frame, while basic weapons keep firing.

var data: WeaponData
var run: Run
var shots := 0  ## times fired; used by tests and the stress scene
var _cooldown_left := 0.0


func setup(weapon_data: WeaponData, owner_run: Run) -> void:
	data = weapon_data
	run = owner_run


func level() -> int:
	return maxi(run.player.loadout.level_of(data), 1)


func hit(enemy: Enemy) -> void:
	var bonus := run.player.damage_multiplier_for(data)
	enemy.take_hit(run.config.element_chart.damage(data.damage_at(level()), bonus, data.element, enemy.data.element))


func _physics_process(delta: float) -> void:
	_cooldown_left = maxf(_cooldown_left - delta, 0.0)
	if _cooldown_left > 0.0 or not _has_target():
		return
	if data.is_ritual and not run.player.sanity.try_spend(data.san_cost):
		return
	var lvl := level()
	_fire(lvl)
	shots += 1
	_cooldown_left = data.cooldown_at(lvl)


## Override to hold fire (and SAN) until something is worth hitting.
func _has_target() -> bool:
	return not run.enemy_pool.active.is_empty()


## Override: create the attack. Runs only after the cooldown and SAN checks pass.
func _fire(_lvl: int) -> void:
	pass
```

- [ ] **Step 4: Write the projectile**

`scenes/weapons/projectile.gd`:
```gdscript
class_name Projectile
extends Area2D
## Pooled projectile. Flies straight, hits enemies until its pierce runs out
## (-1 = never), and returns to its pool when it expires.

var weapon: Weapon
var velocity := Vector2.ZERO
var pierce_left := 1
var time_left := 0.0
var radius := 2.0
var color := Color.WHITE
var _pool: Pool

@onready var _shape: CircleShape2D = $CollisionShape2D.shape


func _ready() -> void:
	area_entered.connect(_on_area_entered)


func launch(from_weapon: Weapon, at: Vector2, direction: Vector2, speed: float, size: float, pierce: int, lifetime: float, tint: Color, pool: Pool) -> void:
	weapon = from_weapon
	global_position = at
	velocity = direction * speed
	radius = size
	_shape.radius = size
	pierce_left = pierce
	time_left = lifetime
	color = tint
	_pool = pool
	queue_redraw()


func _physics_process(delta: float) -> void:
	global_position += velocity * delta
	time_left -= delta
	if time_left <= 0.0:
		_expire()


func _on_area_entered(area: Area2D) -> void:
	if pierce_left == 0 or not (area is Enemy):
		return
	if not is_instance_valid(weapon):  # the weapon evolved while this was in flight
		_expire()
		return
	weapon.hit(area as Enemy)
	if pierce_left > 0:
		pierce_left -= 1
		if pierce_left == 0:
			_expire()


func _expire() -> void:
	pierce_left = 0
	_pool.release(self)


func _draw() -> void:
	draw_circle(Vector2.ZERO, radius, color)
```

`scenes/weapons/projectile.tscn`:
```ini
[gd_scene format=3]

[ext_resource type="Script" path="res://scenes/weapons/projectile.gd" id="1_projectile"]

[sub_resource type="CircleShape2D" id="CircleShape2D_projectile"]
resource_local_to_scene = true
radius = 2.0

[node name="Projectile" type="Area2D"]
collision_layer = 0
collision_mask = 2
monitorable = false
script = ExtResource("1_projectile")

[node name="CollisionShape2D" type="CollisionShape2D" parent="."]
shape = SubResource("CircleShape2D_projectile")
```

- [ ] **Step 5: Write the Pistola**

`scenes/weapons/projectile_weapon.gd`:
```gdscript
extends Weapon
## Fires data.amount projectiles at the nearest enemy, fanned out by `spread` radians.

@export var spread := 0.12


func _fire(lvl: int) -> void:
	var target := Targeting.nearest(global_position, run.enemy_pool.active)
	var aim := global_position.direction_to(target.global_position)
	var count := data.amount_at(lvl)
	for i in count:
		var offset := (i - (count - 1) / 2.0) * spread
		var projectile := run.projectile_pool.acquire() as Projectile
		projectile.launch(self, global_position, aim.rotated(offset), data.speed, data.area_at(lvl), data.pierce, data.duration, data.color, run.projectile_pool)
```

`scenes/weapons/pistol.tscn`:
```ini
[gd_scene format=3]

[ext_resource type="Script" path="res://scenes/weapons/projectile_weapon.gd" id="1_weapon"]

[node name="Pistol" type="Node2D"]
script = ExtResource("1_weapon")
spread = 0.12
```

`data/weapons/pistol.tres`:
```ini
[gd_resource type="Resource" script_class="WeaponData" format=3]

[ext_resource type="Script" path="res://scripts/data/weapon_data.gd" id="1_weapon"]
[ext_resource type="PackedScene" path="res://scenes/weapons/pistol.tscn" id="2_scene"]

[resource]
script = ExtResource("1_weapon")
id = &"pistol"
name_key = "WEAPON_PISTOL_NAME"
description_key = "WEAPON_PISTOL_DESC"
max_level = 5
scene = ExtResource("2_scene")
element = 0
is_ritual = false
damage = 8.0
damage_per_level = 4.0
cooldown = 0.9
cooldown_per_level = 0.08
amount = 1
amount_per_level = 0.5
area = 2.0
speed = 260.0
duration = 1.5
pierce = 1
color = Color(0.976, 0.761, 0.169, 1)
```

- [ ] **Step 6: Write the Faca**

`scenes/weapons/knife.gd`:
```gdscript
extends Weapon
## Slashes a box in front of the player (the last move direction), only when an
## enemy is inside it. Box length is data.area; its width is 60% of that.

const FLASH_TIME := 0.12

var _flash_left := 0.0

@onready var _hitbox: Area2D = $Hitbox
@onready var _shape: RectangleShape2D = $Hitbox/CollisionShape2D.shape


func _physics_process(delta: float) -> void:
	var reach := data.area_at(level())
	_shape.size = Vector2(reach, reach * 0.6)
	_hitbox.position = run.player.facing * reach * 0.5
	_hitbox.rotation = run.player.facing.angle()
	if _flash_left > 0.0:
		_flash_left -= delta
		queue_redraw()
	super(delta)


func _has_target() -> bool:
	return _hitbox.has_overlapping_areas()


func _fire(_lvl: int) -> void:
	for area in _hitbox.get_overlapping_areas():
		if area is Enemy:
			hit(area as Enemy)
	_flash_left = FLASH_TIME
	queue_redraw()


func _draw() -> void:
	if _flash_left <= 0.0:
		return
	draw_set_transform(_hitbox.position, _hitbox.rotation)
	draw_rect(Rect2(-_shape.size / 2.0, _shape.size), Color(data.color, 0.6))
```

`scenes/weapons/knife.tscn`:
```ini
[gd_scene format=3]

[ext_resource type="Script" path="res://scenes/weapons/knife.gd" id="1_knife"]

[sub_resource type="RectangleShape2D" id="RectangleShape2D_slash"]
resource_local_to_scene = true
size = Vector2(36, 22)

[node name="Knife" type="Node2D"]
script = ExtResource("1_knife")

[node name="Hitbox" type="Area2D" parent="."]
collision_layer = 0
collision_mask = 2
monitorable = false

[node name="CollisionShape2D" type="CollisionShape2D" parent="Hitbox"]
shape = SubResource("RectangleShape2D_slash")
```

`data/weapons/knife.tres`:
```ini
[gd_resource type="Resource" script_class="WeaponData" format=3]

[ext_resource type="Script" path="res://scripts/data/weapon_data.gd" id="1_weapon"]
[ext_resource type="PackedScene" path="res://scenes/weapons/knife.tscn" id="2_scene"]

[resource]
script = ExtResource("1_weapon")
id = &"knife"
name_key = "WEAPON_KNIFE_NAME"
description_key = "WEAPON_KNIFE_DESC"
max_level = 5
scene = ExtResource("2_scene")
element = 0
is_ritual = false
damage = 12.0
damage_per_level = 6.0
cooldown = 1.1
cooldown_per_level = 0.1
amount = 1
area = 36.0
area_per_level = 6.0
color = Color(1, 1, 1, 1)
```

Then `git rm scenes/weapons/.gitkeep`.

- [ ] **Step 7: Replace `scenes/main/run.gd`**

```gdscript
class_name Run
extends Node2D
## One run: owns the player, the world, the pools and the run clock. Weapons and the
## spawner reach shared state (config, player, pools) through this node.

const ENEMY_SCENE := preload("res://scenes/enemies/enemy.tscn")
const PROJECTILE_SCENE := preload("res://scenes/weapons/projectile.tscn")

@export var config: RunConfig

var elapsed := 0.0
var kills := 0
var boss: Enemy = null
var enemy_pool: Pool
var projectile_pool: Pool
var spawner: Spawner
var weapon_nodes: Dictionary[WeaponData, Weapon] = {}

@onready var player: Player = $Player
@onready var ground: Ground = $Ground


func _ready() -> void:
	GameInput.ensure_actions()
	player.setup(config)
	ground.setup(config.map, player)
	# Wire signals before prewarming so prewarmed nodes get connected too.
	enemy_pool = _make_pool(ENEMY_SCENE)
	projectile_pool = _make_pool(PROJECTILE_SCENE)
	spawner = Spawner.new()
	add_child(spawner)
	spawner.setup(config.map, player, enemy_pool)
	spawner.enemy_killed.connect(_on_enemy_killed)
	spawner.boss_spawned.connect(_on_boss_spawned)
	enemy_pool.prewarm(300)
	projectile_pool.prewarm(100)
	player.loadout.changed.connect(_sync_weapons)
	player.loadout.apply(config.starting_weapon)


func _physics_process(delta: float) -> void:
	elapsed += delta
	spawner.update(elapsed, delta)


func _make_pool(scene: PackedScene) -> Pool:
	var pool := Pool.new()
	pool.scene = scene
	add_child(pool)
	return pool


## One Weapon node per owned weapon. Evolved-away weapons lose their node.
func _sync_weapons() -> void:
	var owned := player.loadout.weapons()
	for weapon_data: WeaponData in weapon_nodes.keys():
		if not owned.has(weapon_data):
			weapon_nodes[weapon_data].queue_free()
			weapon_nodes.erase(weapon_data)
	for weapon_data in owned:
		if not weapon_nodes.has(weapon_data):
			var node := weapon_data.scene.instantiate() as Weapon
			node.setup(weapon_data, self)
			player.add_child(node)
			weapon_nodes[weapon_data] = node


func _on_enemy_killed(enemy: Enemy) -> void:
	kills += 1
	if enemy == boss:
		boss = null


func _on_boss_spawned(new_boss: Enemy) -> void:
	boss = new_boss
```

- [ ] **Step 8: Set the starting weapon in `data/runs/default_run.tres`**

Add the ext_resource and the field:
```ini
[ext_resource type="Resource" path="res://data/weapons/pistol.tres" id="4_pistol"]
```
```ini
starting_weapon = ExtResource("4_pistol")
```

- [ ] **Step 9: Add strings to `locale/strings.csv`**

```csv
WEAPON_PISTOL_NAME,Pistola,Pistol
WEAPON_PISTOL_DESC,Atira no inimigo mais próximo,Shoots the nearest enemy
WEAPON_KNIFE_NAME,Faca,Knife
WEAPON_KNIFE_DESC,Golpeia o que estiver à sua frente,Slashes whatever is in front of you
```

- [ ] **Step 10: Import, run all, verify pass**

```bash
godot --headless --import
godot --headless -s addons/gut/gut_cmdln.gd -gexit; echo "exit=$?"
```
Expected: all pass, `exit=0`.

- [ ] **Step 11: Commit**

```bash
git add scenes/ data/ locale/strings.csv tests/
git commit -m "feat: add weapon base, pooled projectiles, pistol and knife

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"
```

---

### Task 10: Morte rituals and the Hora Final evolution

**Files:**
- Create: `scenes/weapons/ash.tscn`, `scenes/weapons/hourglass.gd`, `scenes/weapons/hourglass.tscn`, `scenes/weapons/final_hour.tscn`, `scenes/weapons/zone.gd`, `scenes/weapons/zone.tscn`, `data/weapons/ash.tres`, `data/weapons/hourglass.tres`, `data/weapons/final_hour.tres`, `tests/test_rituals.gd`
- Modify: `locale/strings.csv`

**Interfaces:**
- Consumes: `Weapon`, `projectile_weapon.gd`, `Run.weapon_nodes` (Task 9), `Loadout`, `UpgradeRoller` (Task 5).
- Produces:
  - `DamageZone` (Area2D, mask 2): `start(from_weapon: Weapon, at: Vector2, size: float, lifetime: float, tint: Color, follow_target: Node2D)`; hits every enemy inside, then again every `TICK = 0.5` s; frees itself after `lifetime` or when its weapon is gone.
  - `hourglass.gd` (extends Weapon, `@export follows_player: bool`): each cast adds a `DamageZone` to the run.
  - Data: `ash.tres` (Cinza Lenta, Morte ritual, slow piercing projectiles), `hourglass.tres` (Ampulheta, Morte ritual, zone), `final_hour.tres` (Hora Final, evolution of both, zone that follows the player).

- [ ] **Step 1: Write the failing test `tests/test_rituals.gd`**

```gdscript
extends GutTest

const RUN_SCENE := preload("res://scenes/main/run.tscn")
const PISTOL := preload("res://data/weapons/pistol.tres")
const ASH := preload("res://data/weapons/ash.tres")
const HOURGLASS := preload("res://data/weapons/hourglass.tres")
const FINAL_HOUR := preload("res://data/weapons/final_hour.tres")

var _run: Run


func before_each() -> void:
	_run = add_child_autofree(RUN_SCENE.instantiate())
	_run.spawner.enabled = false
	_run.weapon_nodes[PISTOL].process_mode = Node.PROCESS_MODE_DISABLED  # keep the pistol out of the way


func _tough_enemy(offset: Vector2) -> Enemy:
	var data := EnemyData.new()
	data.max_hp = 1000.0
	data.speed = 0.0
	data.contact_dps = 0.0
	var enemy := _run.spawner.spawn(data, 1.0)
	enemy.global_position = _run.player.global_position + offset
	return enemy


func _physics_frames(count: int) -> void:
	for i in count:
		await get_tree().physics_frame


func _zones() -> Array[DamageZone]:
	var zones: Array[DamageZone] = []
	for child in _run.get_children():
		if child is DamageZone:
			zones.append(child as DamageZone)
	return zones


func _max_out(item: WeaponData) -> void:
	for i in item.max_level:
		_run.player.loadout.apply(item)


func test_rituals_hold_fire_and_san_when_out_of_reach() -> void:
	_tough_enemy(Vector2(390, 0))  # beyond Cinza Lenta (70 × 4 = 280 px) and Ampulheta (40 px)
	_run.player.loadout.apply(ASH)
	_run.player.loadout.apply(HOURGLASS)
	await _physics_frames(3)
	assert_eq(_run.weapon_nodes[ASH].shots, 0)
	assert_eq(_run.weapon_nodes[HOURGLASS].shots, 0)
	assert_almost_eq(_run.player.sanity.current, _run.player.sanity.maximum, 0.5)


func test_rituals_are_morte_and_cost_san() -> void:
	for ritual: WeaponData in [ASH, HOURGLASS, FINAL_HOUR]:
		assert_true(ritual.is_ritual)
		assert_gt(ritual.san_cost, 0.0)
		assert_eq(ritual.element, Element.Type.MORTE)


func test_ash_pierces_through_a_line_of_enemies() -> void:
	var first := _tough_enemy(Vector2(20, 0))
	var second := _tough_enemy(Vector2(40, 0))
	_run.player.loadout.apply(ASH)
	await _physics_frames(60)
	assert_lt(first.hp, 1000.0)
	assert_lt(second.hp, 1000.0)


func test_hourglass_zone_hurts_only_inside() -> void:
	var inside := _tough_enemy(Vector2(-20, 0))
	var outside := _tough_enemy(Vector2(-200, 0))
	_run.player.loadout.apply(HOURGLASS)
	await _physics_frames(4)
	assert_eq(_zones().size(), 1)
	assert_lt(inside.hp, 1000.0)
	assert_eq(outside.hp, 1000.0)


func test_morte_hits_sangue_harder() -> void:
	var sangue := _tough_enemy(Vector2(-20, 0))
	sangue.data.element = Element.Type.SANGUE
	var neutral := _tough_enemy(Vector2(20, 0))
	neutral.data.element = Element.Type.NONE
	_run.player.loadout.apply(HOURGLASS)
	await _physics_frames(4)
	assert_almost_eq(1000.0 - sangue.hp, (1000.0 - neutral.hp) * 1.5, 0.01)


func test_evolution_offered_applied_and_bases_removed() -> void:
	_max_out(ASH)
	_max_out(HOURGLASS)
	var pool: Array[UpgradeData] = [ASH, HOURGLASS, FINAL_HOUR]
	assert_has(UpgradeRoller.roll(pool, _run.player.loadout, RandomNumberGenerator.new()), FINAL_HOUR)
	_run.player.loadout.apply(FINAL_HOUR)
	assert_true(_run.weapon_nodes.has(FINAL_HOUR))
	assert_false(_run.weapon_nodes.has(ASH))
	assert_false(_run.weapon_nodes.has(HOURGLASS))
	assert_eq(UpgradeRoller.offerable(pool, _run.player.loadout).size(), 0)


func test_final_hour_zone_follows_the_player() -> void:
	_tough_enemy(Vector2(10, 0))
	_max_out(ASH)
	_max_out(HOURGLASS)
	_run.player.loadout.apply(FINAL_HOUR)
	_run.player.sanity.current = _run.player.sanity.maximum
	await _physics_frames(2)
	var zones := _zones()
	assert_eq(zones.size(), 1)
	_run.player.global_position += Vector2(50, 30)
	await _physics_frames(2)
	assert_eq(zones[0].global_position, _run.player.global_position)
```

- [ ] **Step 2: Run and verify it fails**

```bash
godot --headless -s addons/gut/gut_cmdln.gd -gexit -gtest=res://tests/test_rituals.gd; echo "exit=$?"
```
Expected: fails to load (`ash.tres` missing).

- [ ] **Step 3: Write the damage zone**

`scenes/weapons/zone.gd`:
```gdscript
class_name DamageZone
extends Area2D
## Circle that hits every enemy inside it, then again every TICK seconds, and frees
## itself after its lifetime. Only a few exist at once (one per cast), so it isn't
## pooled.

const TICK := 0.5

var weapon: Weapon
var radius := 16.0
var time_left := 0.0
var color := Color.WHITE
var follow: Node2D
var _tick_left := 0.0

@onready var _shape: CircleShape2D = $CollisionShape2D.shape


func start(from_weapon: Weapon, at: Vector2, size: float, lifetime: float, tint: Color, follow_target: Node2D) -> void:
	weapon = from_weapon
	global_position = at
	radius = size
	_shape.radius = size
	time_left = lifetime
	color = tint
	follow = follow_target
	queue_redraw()


func _physics_process(delta: float) -> void:
	if not is_instance_valid(weapon):  # its weapon evolved away
		queue_free()
		return
	if follow != null:
		global_position = follow.global_position
	time_left -= delta
	if time_left <= 0.0:
		queue_free()
		return
	_tick_left -= delta
	if _tick_left > 0.0:
		return
	var hit_any := false
	for area in get_overlapping_areas():
		if area is Enemy:
			weapon.hit(area as Enemy)
			hit_any = true
	if hit_any:  # with nobody inside, keep checking every frame
		_tick_left = TICK


func _draw() -> void:
	draw_circle(Vector2.ZERO, radius, Color(color, 0.25))
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 32, color, 1.0)
```

`scenes/weapons/zone.tscn`:
```ini
[gd_scene format=3]

[ext_resource type="Script" path="res://scenes/weapons/zone.gd" id="1_zone"]

[sub_resource type="CircleShape2D" id="CircleShape2D_zone"]
resource_local_to_scene = true
radius = 16.0

[node name="DamageZone" type="Area2D"]
collision_layer = 0
collision_mask = 2
monitorable = false
script = ExtResource("1_zone")

[node name="CollisionShape2D" type="CollisionShape2D" parent="."]
shape = SubResource("CircleShape2D_zone")
```

- [ ] **Step 4: Write the ritual scenes**

Rituals must not spend SAN on enemies they can't reach (enemies spawn 400 px away; Cinza Lenta reaches 280 px). So projectile weapons fire only when the nearest enemy is within `speed × duration`, and the Ampulheta only when one is inside its radius.

Add to `scenes/weapons/projectile_weapon.gd`, after the `spread` export:
```gdscript


## Hold fire (and SAN) until the nearest enemy is within reach.
func _has_target() -> bool:
	var target := Targeting.nearest(global_position, run.enemy_pool.active)
	return target != null and global_position.distance_to(target.global_position) <= data.speed * data.duration
```

`scenes/weapons/hourglass.gd`:
```gdscript
extends Weapon
## Ritual: opens a damage zone at the player's feet, only when an enemy is inside its
## radius. With follows_player the zone moves with the player (Hora Final evolution).

const ZONE_SCENE := preload("res://scenes/weapons/zone.tscn")

@export var follows_player := false


func _has_target() -> bool:
	var target := Targeting.nearest(global_position, run.enemy_pool.active)
	return target != null and global_position.distance_to(target.global_position) <= data.area_at(level())


func _fire(lvl: int) -> void:
	var zone := ZONE_SCENE.instantiate() as DamageZone
	run.add_child(zone)
	zone.start(self, global_position, data.area_at(lvl), data.duration, data.color, run.player if follows_player else null)
```

`scenes/weapons/ash.tscn`:
```ini
[gd_scene format=3]

[ext_resource type="Script" path="res://scenes/weapons/projectile_weapon.gd" id="1_weapon"]

[node name="Ash" type="Node2D"]
script = ExtResource("1_weapon")
spread = 0.6
```

`scenes/weapons/hourglass.tscn`:
```ini
[gd_scene format=3]

[ext_resource type="Script" path="res://scenes/weapons/hourglass.gd" id="1_hourglass"]

[node name="Hourglass" type="Node2D"]
script = ExtResource("1_hourglass")
follows_player = false
```

`scenes/weapons/final_hour.tscn`:
```ini
[gd_scene format=3]

[ext_resource type="Script" path="res://scenes/weapons/hourglass.gd" id="1_hourglass"]

[node name="FinalHour" type="Node2D"]
script = ExtResource("1_hourglass")
follows_player = true
```

- [ ] **Step 5: Write the ritual data**

Colors: `9babb2` (ash), `ab947a` (hourglass sand), `a884f3` (evolution glow).

`data/weapons/ash.tres`:
```ini
[gd_resource type="Resource" script_class="WeaponData" format=3]

[ext_resource type="Script" path="res://scripts/data/weapon_data.gd" id="1_weapon"]
[ext_resource type="PackedScene" path="res://scenes/weapons/ash.tscn" id="2_scene"]

[resource]
script = ExtResource("1_weapon")
id = &"ash"
name_key = "RITUAL_ASH_NAME"
description_key = "RITUAL_ASH_DESC"
max_level = 5
scene = ExtResource("2_scene")
element = 2
is_ritual = true
san_cost = 8.0
damage = 15.0
damage_per_level = 6.0
cooldown = 2.0
cooldown_per_level = 0.15
amount = 1
amount_per_level = 0.5
area = 5.0
area_per_level = 0.5
speed = 70.0
duration = 4.0
pierce = -1
color = Color(0.608, 0.671, 0.698, 1)
```

`data/weapons/hourglass.tres`:
```ini
[gd_resource type="Resource" script_class="WeaponData" format=3]

[ext_resource type="Script" path="res://scripts/data/weapon_data.gd" id="1_weapon"]
[ext_resource type="PackedScene" path="res://scenes/weapons/hourglass.tscn" id="2_scene"]

[resource]
script = ExtResource("1_weapon")
id = &"hourglass"
name_key = "RITUAL_HOURGLASS_NAME"
description_key = "RITUAL_HOURGLASS_DESC"
max_level = 5
scene = ExtResource("2_scene")
element = 2
is_ritual = true
san_cost = 18.0
damage = 6.0
damage_per_level = 3.0
cooldown = 5.0
cooldown_per_level = 0.3
area = 40.0
area_per_level = 8.0
duration = 3.0
color = Color(0.671, 0.580, 0.478, 1)
```

`data/weapons/final_hour.tres`:
```ini
[gd_resource type="Resource" script_class="WeaponData" format=3]

[ext_resource type="Script" path="res://scripts/data/weapon_data.gd" id="1_weapon"]
[ext_resource type="PackedScene" path="res://scenes/weapons/final_hour.tscn" id="2_scene"]
[ext_resource type="Resource" path="res://data/weapons/ash.tres" id="3_ash"]
[ext_resource type="Resource" path="res://data/weapons/hourglass.tres" id="4_hourglass"]
[ext_resource type="Script" path="res://scripts/data/upgrade_data.gd" id="5_upgrade"]

[resource]
script = ExtResource("1_weapon")
id = &"final_hour"
name_key = "RITUAL_FINAL_HOUR_NAME"
description_key = "RITUAL_FINAL_HOUR_DESC"
max_level = 1
scene = ExtResource("2_scene")
element = 2
is_ritual = true
san_cost = 25.0
damage = 20.0
damage_per_level = 0.0
cooldown = 4.0
area = 80.0
duration = 3.5
color = Color(0.659, 0.518, 0.953, 1)
evolves_from = Array[ExtResource("5_upgrade")]([ExtResource("3_ash"), ExtResource("4_hourglass")])
```

- [ ] **Step 6: Add strings to `locale/strings.csv`**

```csv
RITUAL_ASH_NAME,Cinza Lenta,Slow Ash
RITUAL_ASH_DESC,Cinzas lentas que atravessam tudo. Gasta SAN,Slow ashes that pass through everything. Costs SAN
RITUAL_HOURGLASS_NAME,Ampulheta,Hourglass
RITUAL_HOURGLASS_DESC,Abre uma área onde o tempo fere. Gasta SAN,Opens an area where time wounds. Costs SAN
RITUAL_FINAL_HOUR_NAME,Hora Final,Final Hour
RITUAL_FINAL_HOUR_DESC,Evolução: a Ampulheta segue você. Gasta SAN,Evolution: the Hourglass follows you. Costs SAN
```

- [ ] **Step 7: Import, run all, verify pass**

```bash
godot --headless --import
godot --headless -s addons/gut/gut_cmdln.gd -gexit; echo "exit=$?"
```
Expected: all pass, `exit=0`.

- [ ] **Step 8: Commit**

```bash
git add scenes/weapons data/weapons locale/strings.csv tests/
git commit -m "feat: add Morte rituals and the Final Hour evolution

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"
```

---

### Task 10b: Evolution rules and the Baioneta (owner decision 2026-11-29)

Spec §3.2 now says: weapons and rituals go to level **8**, passives to **5**; any two items can be an evolution recipe; **each item belongs to at most one recipe**. M1 gets a second evolution, weapon+weapon: Pistola + Faca → **Baioneta**.

**Files:**
- Create: `scenes/weapons/bayonet.gd`, `scenes/weapons/bayonet.tscn`, `data/weapons/bayonet.tres`, `tests/test_evolutions.gd`
- Modify: `scenes/weapons/weapon.gd` (shared `shoot_nearest`), `scenes/weapons/projectile_weapon.gd` (use it), `data/weapons/pistol.tres`, `data/weapons/knife.tres`, `data/weapons/ash.tres`, `data/weapons/hourglass.tres`, `locale/strings.csv`

**Interfaces:**
- Consumes: `Weapon`, `knife.gd`, `projectile_weapon.gd`, `Projectile` (Task 9), `Run.weapon_nodes`, `UpgradeRoller` (Task 5).
- Produces:
  - `Weapon.shoot_nearest(count: int, spread: float, size: float)` — fires `count` projectiles at the nearest enemy, fanned out by `spread` radians, using the weapon's speed/pierce/duration/color.
  - `bayonet.gd` (extends `knife.gd`): every swing also shoots `data.amount` piercing shots at the nearest enemy; fires whenever any enemy exists.
  - `res://data/weapons/bayonet.tres` (evolution of pistol + knife, `max_level = 1`).
  - Base weapons and rituals have `max_level = 8`.

- [ ] **Step 1: Write the failing test `tests/test_evolutions.gd`**

```gdscript
extends GutTest

const DataFiles := preload("res://tests/data_files.gd")
const RUN_SCENE := preload("res://scenes/main/run.tscn")
const PISTOL := preload("res://data/weapons/pistol.tres")
const KNIFE := preload("res://data/weapons/knife.tres")
const BAYONET := preload("res://data/weapons/bayonet.tres")

const WEAPON_MAX_LEVEL := 8
const PASSIVE_MAX_LEVEL := 5


func _data_of(type: Script) -> Array[Resource]:
	var result: Array[Resource] = []
	for res in DataFiles.all_resources():
		if is_instance_of(res, type):
			result.append(res)
	return result


func test_max_levels_follow_the_spec() -> void:
	for res in _data_of(WeaponData):
		var weapon := res as WeaponData
		var expected := 1 if weapon.is_evolution() else WEAPON_MAX_LEVEL
		assert_eq(weapon.max_level, expected, "%s max_level" % weapon.id)
	for res in _data_of(PassiveData):
		assert_eq((res as PassiveData).max_level, PASSIVE_MAX_LEVEL, "%s max_level" % (res as PassiveData).id)


func test_each_item_belongs_to_at_most_one_recipe() -> void:
	var seen := {}
	for res in _data_of(WeaponData):
		for base in (res as WeaponData).evolves_from:
			assert_false(seen.has(base), "%s is in two evolution recipes" % base.id)
			seen[base] = true


func test_evolution_bases_are_weapons() -> void:
	# Loadout consumes evolution bases; a passive base would silently lose its bonus.
	for res in _data_of(WeaponData):
		for base in (res as WeaponData).evolves_from:
			assert_true(base is WeaponData, "%s: evolves_from must hold WeaponData only" % (res as WeaponData).id)


func test_bayonet_recipe_is_pistol_and_knife() -> void:
	assert_eq(BAYONET.evolves_from.size(), 2)
	assert_has(BAYONET.evolves_from, PISTOL)
	assert_has(BAYONET.evolves_from, KNIFE)


func _run_with_bayonet() -> Run:
	var run: Run = add_child_autofree(RUN_SCENE.instantiate())
	run.spawner.enabled = false
	for i in KNIFE.max_level:
		run.player.loadout.apply(KNIFE)
	while run.player.loadout.can_level(PISTOL):
		run.player.loadout.apply(PISTOL)
	return run


func test_bayonet_is_offered_and_replaces_pistol_and_knife() -> void:
	var run := _run_with_bayonet()
	var pool: Array[UpgradeData] = [PISTOL, KNIFE, BAYONET]
	assert_has(UpgradeRoller.roll(pool, run.player.loadout, RandomNumberGenerator.new()), BAYONET)
	run.player.loadout.apply(BAYONET)
	assert_true(run.weapon_nodes.has(BAYONET))
	assert_false(run.weapon_nodes.has(PISTOL))
	assert_false(run.weapon_nodes.has(KNIFE))


func test_bayonet_slashes_and_shoots() -> void:
	var run := _run_with_bayonet()
	run.player.loadout.apply(BAYONET)
	run.player.facing = Vector2.LEFT
	var data := EnemyData.new()
	data.max_hp = 1000.0
	data.speed = 0.0
	data.contact_dps = 0.0
	var front := run.spawner.spawn(data, 1.0)
	front.global_position = run.player.global_position + Vector2(-20, 0)
	for i in 3:
		await get_tree().physics_frame
	assert_gt(run.weapon_nodes[BAYONET].shots, 0)
	assert_lt(front.hp, 1000.0)
	assert_gt(run.projectile_pool.active.size(), 0, "the swing also fires shots")
```

- [ ] **Step 2: Run and verify it fails**

```bash
tools/test.sh -gtest=res://tests/test_evolutions.gd; echo "exit=$?"
```
Expected: fails to load (`bayonet.tres` missing).

- [ ] **Step 3: Share the shooting code in `scenes/weapons/weapon.gd`**

Add this method after `hit()`:
```gdscript
## Fires `count` projectiles at the nearest enemy, fanned out by `spread` radians.
func shoot_nearest(count: int, spread: float, size: float) -> void:
	var target := Targeting.nearest(global_position, run.enemy_pool.active)
	var aim := global_position.direction_to(target.global_position)
	for i in count:
		var offset := (i - (count - 1) / 2.0) * spread
		var projectile := run.projectile_pool.acquire() as Projectile
		projectile.launch(self, global_position, aim.rotated(offset), data.speed, size, data.pierce, data.duration, data.color, run.projectile_pool)
```

Replace the body of `_fire` in `scenes/weapons/projectile_weapon.gd` so the file reads:
```gdscript
extends Weapon
## Fires data.amount projectiles at the nearest enemy, fanned out by `spread` radians.

@export var spread := 0.12


## Hold fire (and SAN) until the nearest enemy is within reach.
func _has_target() -> bool:
	var target := Targeting.nearest(global_position, run.enemy_pool.active)
	return target != null and global_position.distance_to(target.global_position) <= data.speed * data.duration


func _fire(lvl: int) -> void:
	shoot_nearest(data.amount_at(lvl), spread, data.area_at(lvl))
```

- [ ] **Step 4: Write the Baioneta**

`scenes/weapons/bayonet.gd`:
```gdscript
extends "res://scenes/weapons/knife.gd"
## Evolution of Pistola + Faca: every swing also fires data.amount piercing shots at
## the nearest enemy. Swings whenever any enemy exists, not only when one is in front.

const SHOT_RADIUS := 3.0
const SHOT_SPREAD := 0.15


func _has_target() -> bool:
	return not run.enemy_pool.active.is_empty()


func _fire(lvl: int) -> void:
	super(lvl)
	shoot_nearest(data.amount_at(lvl), SHOT_SPREAD, SHOT_RADIUS)
```

`scenes/weapons/bayonet.tscn`:
```ini
[gd_scene format=3]

[ext_resource type="Script" path="res://scenes/weapons/bayonet.gd" id="1_bayonet"]

[sub_resource type="RectangleShape2D" id="RectangleShape2D_slash"]
resource_local_to_scene = true
size = Vector2(60, 36)

[node name="Bayonet" type="Node2D"]
script = ExtResource("1_bayonet")

[node name="Hitbox" type="Area2D" parent="."]
collision_layer = 0
collision_mask = 2
monitorable = false

[node name="CollisionShape2D" type="CollisionShape2D" parent="Hitbox"]
shape = SubResource("RectangleShape2D_slash")
```

`data/weapons/bayonet.tres` (color `f9c22b`):
```ini
[gd_resource type="Resource" script_class="WeaponData" format=3]

[ext_resource type="Script" path="res://scripts/data/weapon_data.gd" id="1_weapon"]
[ext_resource type="PackedScene" path="res://scenes/weapons/bayonet.tscn" id="2_scene"]
[ext_resource type="Resource" path="res://data/weapons/pistol.tres" id="3_pistol"]
[ext_resource type="Resource" path="res://data/weapons/knife.tres" id="4_knife"]
[ext_resource type="Script" path="res://scripts/data/upgrade_data.gd" id="5_upgrade"]

[resource]
script = ExtResource("1_weapon")
id = &"bayonet"
name_key = "WEAPON_BAYONET_NAME"
description_key = "WEAPON_BAYONET_DESC"
max_level = 1
scene = ExtResource("2_scene")
element = 0
is_ritual = false
damage = 30.0
damage_per_level = 0.0
cooldown = 0.6
amount = 3
area = 60.0
speed = 300.0
duration = 1.2
pierce = 3
color = Color(0.976, 0.761, 0.169, 1)
evolves_from = Array[ExtResource("5_upgrade")]([ExtResource("3_pistol"), ExtResource("4_knife")])
```

- [ ] **Step 5: Raise max levels to 8**

Set `max_level = 8` in `data/weapons/pistol.tres`, `knife.tres`, `ash.tres` and `hourglass.tres`. In `hourglass.tres` also change `area_per_level = 8.0` to `area_per_level = 6.0` (keeps the level-8 zone at 82 px). Leave `final_hour.tres` at `max_level = 1`.

- [ ] **Step 6: Add strings to `locale/strings.csv`**

```csv
WEAPON_BAYONET_NAME,Baioneta,Bayonet
WEAPON_BAYONET_DESC,Evolução: corta à frente e atira balas que atravessam,Evolution: slashes ahead and fires piercing shots
```

- [ ] **Step 7: Import, run all, verify pass**

```bash
godot --headless --import
tools/test.sh; echo "exit=$?"
```
Expected: all pass, `exit=0`.

- [ ] **Step 8: Commit**

```bash
git add scenes/weapons data/weapons locale/strings.csv tests/
git commit -m "feat: raise weapon levels to 8 and add the Bayonet evolution"
```
(with the attribution trailer)

---

### Task 11: XP drops, level-up choice, passives and HUD

**Files:**
- Create: `scenes/enemies/residue.gd`, `scenes/enemies/residue.tscn`, `scenes/ui/level_up_panel.gd`, `scenes/ui/level_up_panel.tscn`, `scenes/ui/hud.gd`, `scenes/ui/hud.tscn`, `data/passives/max_hp.tres`, `data/passives/san_regen.tres`, `data/passives/pickup_radius.tres`, `data/passives/move_speed.tres`, `data/passives/weapon_damage.tres`, `data/passives/ritual_damage.tres`, `tests/test_level_up.gd`, `tests/test_hud.gd`
- Modify: `scenes/main/run.gd`, `scenes/main/run.tscn`, `data/runs/default_run.tres`, `locale/strings.csv`
- Delete: `scenes/ui/.gitkeep`

**Interfaces:**
- Consumes: `Experience` (Task 2), `UpgradeRoller`, `Loadout` (Task 5), `Pool` (Task 6), `Run` (Task 9), `Palette` (Task 1).
- Produces:
  - `Residue` (pooled Node2D): `drop(at: Vector2, amount: int, target: Player, pool: Pool)`; `signal collected(value: int)`; consts `COLLECT_DISTANCE = 8.0`, `MAGNET_SPEED = 220.0`.
  - `LevelUpPanel` (PanelContainer, process ALWAYS): `show_choices(items: Array[UpgradeData], loadout: Loadout)`, `choose(index: int)`, `describe(item: UpgradeData, current_level: int) -> String`; `signal chosen(item: UpgradeData)`; child `VBox/Choices` holds one Button per choice.
  - `Hud` (Control): var `run: Run`; `static format_time(seconds: float) -> String` (`"MM:SS"`); children `XpBar`, `HpBar`, `SanBar`, `BossBar` (ProgressBar), `TimeLabel`, `LevelLabel`, `KillsLabel`, `BossName` (Label). `BossBar`/`BossName` visible only while `run.boss` is set.
  - `Run` gains `experience: Experience`, `residue_pool: Pool`, `rng: RandomNumberGenerator`, `hud: Hud`, `level_up_panel: LevelUpPanel` (scene nodes `UI/Hud`, `UI/LevelUpPanel`), `_on_residue_collected(value: int)`. Level-up pauses the tree until a choice is made; several levels queue up.
  - `default_run.tres` `upgrades` = all 5 weapons/rituals + 6 passives.

- [ ] **Step 1: Write the failing tests**

`tests/test_level_up.gd`:
```gdscript
extends GutTest

const RUN_SCENE := preload("res://scenes/main/run.tscn")

var _run: Run


func before_each() -> void:
	_run = add_child_autofree(RUN_SCENE.instantiate())
	_run.spawner.enabled = false


func after_each() -> void:
	get_tree().paused = false


## A test must never return with the tree paused (GUT's own timers would stop),
## so read the pause state and clear it in one go.
func _was_paused() -> bool:
	var paused := get_tree().paused
	get_tree().paused = false
	return paused


func _drop(offset: Vector2, value: int) -> Residue:
	var residue := _run.residue_pool.acquire() as Residue
	residue.drop(_run.player.global_position + offset, value, _run.player, _run.residue_pool)
	return residue


func _physics_frames(count: int) -> void:
	for i in count:
		await get_tree().physics_frame


func test_killed_enemy_drops_residue() -> void:
	var data := EnemyData.new()
	data.xp_value = 2
	var enemy := _run.spawner.spawn(data, 1.0)
	enemy.take_hit(999.0)
	assert_eq(_run.residue_pool.active.size(), 1)
	assert_eq((_run.residue_pool.active[0] as Residue).value, 2)


func test_residue_in_range_is_pulled_and_collected() -> void:
	_drop(Vector2(20, 0), 3)
	await _physics_frames(20)
	assert_eq(_run.experience.xp, 3)
	assert_eq(_run.residue_pool.active.size(), 0)


func test_residue_out_of_range_stays() -> void:
	_drop(Vector2(100, 0), 3)
	await _physics_frames(10)
	assert_eq(_run.experience.xp, 0)
	assert_eq(_run.residue_pool.active.size(), 1)


func test_level_up_pauses_and_offers_three_choices() -> void:
	_run._on_residue_collected(5)
	assert_eq(_run.experience.level, 2)
	assert_true(_run.level_up_panel.visible)
	assert_eq(_run.level_up_panel.get_node("VBox/Choices").get_child_count(), 3)
	assert_true(_was_paused())


func test_choosing_applies_and_resumes() -> void:
	_run._on_residue_collected(5)
	var item: UpgradeData = _run.level_up_panel._items[0]
	var before := _run.player.loadout.level_of(item)
	_run.level_up_panel.choose(0)
	assert_eq(_run.player.loadout.level_of(item), before + 1)
	assert_false(get_tree().paused)
	assert_false(_run.level_up_panel.visible)


func test_several_levels_queue_up() -> void:
	_run._on_residue_collected(20)  # 5 + 15: two levels
	assert_eq(_run.experience.level, 3)
	_run.level_up_panel.choose(0)
	assert_true(_run.level_up_panel.visible, "second choice opens right away")
	_run.level_up_panel.choose(0)
	assert_false(_run.level_up_panel.visible)
	assert_false(get_tree().paused)


func test_describe_marks_new_items_and_next_level() -> void:
	var pistol: UpgradeData = load("res://data/weapons/pistol.tres")
	var previous := TranslationServer.get_locale()
	TranslationServer.set_locale("en")
	assert_eq(_run.level_up_panel.describe(pistol, 0), "Pistol (New)\nShoots the nearest enemy")
	assert_eq(_run.level_up_panel.describe(pistol, 1), "Pistol (Level 2)\nShoots the nearest enemy")
	TranslationServer.set_locale(previous)
```

`tests/test_hud.gd`:
```gdscript
extends GutTest

const RUN_SCENE := preload("res://scenes/main/run.tscn")


func test_format_time() -> void:
	assert_eq(Hud.format_time(0.0), "00:00")
	assert_eq(Hud.format_time(65.9), "01:05")
	assert_eq(Hud.format_time(1200.0), "20:00")


func test_bars_follow_player_state() -> void:
	var run: Run = add_child_autofree(RUN_SCENE.instantiate())
	run.spawner.enabled = false
	run.player.health.take_damage(25.0)
	run.player.sanity.current = 40.0
	run.hud._process(0.0)
	assert_eq(run.hud.get_node("HpBar").value, 75.0)
	assert_eq(run.hud.get_node("SanBar").value, 40.0)
	assert_eq(run.hud.get_node("XpBar").max_value, float(Experience.xp_to_next(1)))


func test_boss_bar_shows_only_with_boss() -> void:
	var run: Run = add_child_autofree(RUN_SCENE.instantiate())
	run.spawner.enabled = false
	run.hud._process(0.0)
	assert_false(run.hud.get_node("BossBar").visible)
	run.boss = run.spawner.spawn(run.config.map.boss, 1.0)
	run.hud._process(0.0)
	assert_true(run.hud.get_node("BossBar").visible)
	assert_eq(run.hud.get_node("BossBar").value, run.boss.hp)
```

- [ ] **Step 2: Run and verify they fail**

```bash
godot --headless -s addons/gut/gut_cmdln.gd -gexit; echo "exit=$?"
```
Expected: both new files fail (`Residue`/`Hud` not declared or `residue_pool` missing).

- [ ] **Step 3: Write the residue (XP drop)**

`scenes/enemies/residue.gd`:
```gdscript
class_name Residue
extends Node2D
## Pooled XP drop (resíduo paranormal). Flies to the player once inside the pickup
## radius and is collected on touch. Distance checks only, no physics.

signal collected(value: int)

const COLLECT_DISTANCE := 8.0
const MAGNET_SPEED := 220.0  ## faster than the player can ever run

var value := 1
var player: Player
var _pool: Pool
var _magnet := false


func drop(at: Vector2, amount: int, target: Player, pool: Pool) -> void:
	global_position = at
	value = amount
	player = target
	_pool = pool
	_magnet = false


func _physics_process(delta: float) -> void:
	var distance := global_position.distance_to(player.global_position)
	if distance <= player.pickup_radius:
		_magnet = true
	if _magnet:
		global_position = global_position.move_toward(player.global_position, MAGNET_SPEED * delta)
	if distance <= COLLECT_DISTANCE:
		_pool.release(self)  # first, so it can't be collected twice
		collected.emit(value)


func _draw() -> void:
	draw_colored_polygon(PackedVector2Array([Vector2(0, -3), Vector2(2, 0), Vector2(0, 3), Vector2(-2, 0)]), Palette.RESIDUE)
```

`scenes/enemies/residue.tscn`:
```ini
[gd_scene format=3]

[ext_resource type="Script" path="res://scenes/enemies/residue.gd" id="1_residue"]

[node name="Residue" type="Node2D"]
z_index = -1
script = ExtResource("1_residue")
```

- [ ] **Step 4: Write the level-up panel**

`scenes/ui/level_up_panel.gd`:
```gdscript
class_name LevelUpPanel
extends PanelContainer
## Pick 1 of 3 (spec §3.2). Keeps running while the tree is paused.

signal chosen(item: UpgradeData)

var _items: Array[UpgradeData] = []

@onready var _choices: VBoxContainer = $VBox/Choices


func show_choices(items: Array[UpgradeData], loadout: Loadout) -> void:
	_items = items
	for child in _choices.get_children():
		_choices.remove_child(child)
		child.queue_free()
	for i in items.size():
		var button := Button.new()
		button.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		button.text = describe(items[i], loadout.level_of(items[i]))
		button.pressed.connect(choose.bind(i))
		_choices.add_child(button)
	show()
	(_choices.get_child(0) as Button).grab_focus()


func choose(index: int) -> void:
	hide()
	chosen.emit(_items[index])


func describe(item: UpgradeData, current_level: int) -> String:
	var tag := tr("LEVEL_UP_NEW") if current_level == 0 else tr("LEVEL_UP_LEVEL") % (current_level + 1)
	return "%s (%s)\n%s" % [tr(item.name_key), tag, tr(item.description_key)]
```

`scenes/ui/level_up_panel.tscn` (`process_mode = 3` is ALWAYS):
```ini
[gd_scene format=3]

[ext_resource type="Script" path="res://scenes/ui/level_up_panel.gd" id="1_panel"]

[node name="LevelUpPanel" type="PanelContainer"]
process_mode = 3
visible = false
anchors_preset = 8
anchor_left = 0.5
anchor_top = 0.5
anchor_right = 0.5
anchor_bottom = 0.5
offset_left = -160.0
offset_top = -110.0
offset_right = 160.0
offset_bottom = 110.0
grow_horizontal = 2
grow_vertical = 2
script = ExtResource("1_panel")

[node name="VBox" type="VBoxContainer" parent="."]
layout_mode = 2

[node name="Title" type="Label" parent="VBox"]
layout_mode = 2
text = "LEVEL_UP_TITLE"
horizontal_alignment = 1

[node name="Choices" type="VBoxContainer" parent="VBox"]
layout_mode = 2
```

- [ ] **Step 5: Write the HUD**

`scenes/ui/hud.gd`:
```gdscript
class_name Hud
extends Control
## PV, SAN, XP, clock, level, kills and the boss bar. Polls the run every frame
## (a handful of assignments), so no signals are needed.

var run: Run

@onready var _xp: ProgressBar = $XpBar
@onready var _hp: ProgressBar = $HpBar
@onready var _san: ProgressBar = $SanBar
@onready var _boss_bar: ProgressBar = $BossBar
@onready var _time: Label = $TimeLabel
@onready var _level: Label = $LevelLabel
@onready var _kills: Label = $KillsLabel
@onready var _boss_name: Label = $BossName


func _ready() -> void:
	_style(_xp, Palette.XP)
	_style(_hp, Palette.HP)
	_style(_san, Palette.SAN)
	_style(_boss_bar, Palette.BOSS)


func _process(_delta: float) -> void:
	if run == null or run.player.health == null:
		return
	var player := run.player
	_hp.max_value = player.health.maximum
	_hp.value = player.health.current
	_san.max_value = player.sanity.maximum
	_san.value = player.sanity.current
	_xp.max_value = Experience.xp_to_next(run.experience.level)
	_xp.value = run.experience.xp
	_time.text = format_time(run.elapsed)
	_level.text = tr("HUD_LEVEL") % run.experience.level
	_kills.text = tr("HUD_KILLS") % run.kills
	var has_boss := run.boss != null
	_boss_bar.visible = has_boss
	_boss_name.visible = has_boss
	if has_boss:
		_boss_bar.max_value = run.boss.data.max_hp
		_boss_bar.value = run.boss.hp
		_boss_name.text = tr(run.boss.data.name_key)


static func format_time(seconds: float) -> String:
	var total := floori(seconds)
	return "%02d:%02d" % [floori(total / 60.0), total % 60]


static func _flat(color: Color) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = color
	return box


func _style(bar: ProgressBar, fill: Color) -> void:
	bar.show_percentage = false
	bar.add_theme_stylebox_override("fill", _flat(fill))
	bar.add_theme_stylebox_override("background", _flat(Palette.BAR_BACKGROUND))
```

`scenes/ui/hud.tscn` (`mouse_filter = 2` ignores the mouse; `auto_translate_mode = 2` is DISABLED for text built in code):
```ini
[gd_scene format=3]

[ext_resource type="Script" path="res://scenes/ui/hud.gd" id="1_hud"]

[node name="Hud" type="Control"]
layout_mode = 3
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
mouse_filter = 2
script = ExtResource("1_hud")

[node name="XpBar" type="ProgressBar" parent="."]
layout_mode = 1
anchors_preset = 10
anchor_right = 1.0
offset_bottom = 4.0
grow_horizontal = 2
mouse_filter = 2

[node name="HpBar" type="ProgressBar" parent="."]
layout_mode = 0
offset_left = 4.0
offset_top = 8.0
offset_right = 104.0
offset_bottom = 14.0
mouse_filter = 2

[node name="SanBar" type="ProgressBar" parent="."]
layout_mode = 0
offset_left = 4.0
offset_top = 16.0
offset_right = 104.0
offset_bottom = 22.0
mouse_filter = 2

[node name="TimeLabel" type="Label" parent="."]
layout_mode = 1
anchors_preset = 5
anchor_left = 0.5
anchor_right = 0.5
offset_left = -40.0
offset_top = 6.0
offset_right = 40.0
offset_bottom = 29.0
grow_horizontal = 2
auto_translate_mode = 2
text = "00:00"
horizontal_alignment = 1

[node name="LevelLabel" type="Label" parent="."]
layout_mode = 1
anchors_preset = 1
anchor_left = 1.0
anchor_right = 1.0
offset_left = -124.0
offset_top = 6.0
offset_right = -4.0
offset_bottom = 29.0
grow_horizontal = 0
auto_translate_mode = 2
horizontal_alignment = 2

[node name="KillsLabel" type="Label" parent="."]
layout_mode = 1
anchors_preset = 1
anchor_left = 1.0
anchor_right = 1.0
offset_left = -124.0
offset_top = 26.0
offset_right = -4.0
offset_bottom = 49.0
grow_horizontal = 0
auto_translate_mode = 2
horizontal_alignment = 2

[node name="BossName" type="Label" parent="."]
visible = false
layout_mode = 1
anchors_preset = 7
anchor_left = 0.5
anchor_top = 1.0
anchor_right = 0.5
anchor_bottom = 1.0
offset_left = -120.0
offset_top = -42.0
offset_right = 120.0
offset_bottom = -19.0
grow_horizontal = 2
grow_vertical = 0
auto_translate_mode = 2
horizontal_alignment = 1

[node name="BossBar" type="ProgressBar" parent="."]
visible = false
layout_mode = 1
anchors_preset = 7
anchor_left = 0.5
anchor_top = 1.0
anchor_right = 0.5
anchor_bottom = 1.0
offset_left = -120.0
offset_top = -16.0
offset_right = 120.0
offset_bottom = -10.0
grow_horizontal = 2
grow_vertical = 0
mouse_filter = 2
```

Then `git rm scenes/ui/.gitkeep`.

- [ ] **Step 6: Add the UI to `scenes/main/run.tscn`**

Add these ext_resources:
```ini
[ext_resource type="PackedScene" path="res://scenes/ui/hud.tscn" id="5_hud"]
[ext_resource type="PackedScene" path="res://scenes/ui/level_up_panel.tscn" id="6_level_up"]
```
And these nodes at the end:
```ini
[node name="UI" type="CanvasLayer" parent="."]

[node name="Hud" parent="UI" instance=ExtResource("5_hud")]

[node name="LevelUpPanel" parent="UI" instance=ExtResource("6_level_up")]
```

- [ ] **Step 7: Replace `scenes/main/run.gd`**

```gdscript
class_name Run
extends Node2D
## One run: owns the player, the world, the pools, XP and the run clock. Weapons,
## the spawner and the UI reach shared state through this node.

const ENEMY_SCENE := preload("res://scenes/enemies/enemy.tscn")
const PROJECTILE_SCENE := preload("res://scenes/weapons/projectile.tscn")
const RESIDUE_SCENE := preload("res://scenes/enemies/residue.tscn")

@export var config: RunConfig

var elapsed := 0.0
var kills := 0
var boss: Enemy = null
var experience := Experience.new()
var enemy_pool: Pool
var projectile_pool: Pool
var residue_pool: Pool
var spawner: Spawner
var weapon_nodes: Dictionary[WeaponData, Weapon] = {}
var rng := RandomNumberGenerator.new()
var _pending_levels := 0

@onready var player: Player = $Player
@onready var ground: Ground = $Ground
@onready var hud: Hud = $UI/Hud
@onready var level_up_panel: LevelUpPanel = $UI/LevelUpPanel


func _ready() -> void:
	GameInput.ensure_actions()
	player.setup(config)
	ground.setup(config.map, player)
	# Wire signals before prewarming so prewarmed nodes get connected too.
	enemy_pool = _make_pool(ENEMY_SCENE)
	projectile_pool = _make_pool(PROJECTILE_SCENE)
	residue_pool = _make_pool(RESIDUE_SCENE)
	residue_pool.created.connect(_on_residue_created)
	spawner = Spawner.new()
	add_child(spawner)
	spawner.setup(config.map, player, enemy_pool)
	spawner.enemy_killed.connect(_on_enemy_killed)
	spawner.boss_spawned.connect(_on_boss_spawned)
	enemy_pool.prewarm(300)
	projectile_pool.prewarm(100)
	residue_pool.prewarm(200)
	hud.run = self
	level_up_panel.chosen.connect(_on_upgrade_chosen)
	player.loadout.changed.connect(_sync_weapons)
	player.loadout.apply(config.starting_weapon)


func _physics_process(delta: float) -> void:
	elapsed += delta
	spawner.update(elapsed, delta)


func _make_pool(scene: PackedScene) -> Pool:
	var pool := Pool.new()
	pool.scene = scene
	add_child(pool)
	return pool


## One Weapon node per owned weapon. Evolved-away weapons lose their node.
func _sync_weapons() -> void:
	var owned := player.loadout.weapons()
	for weapon_data: WeaponData in weapon_nodes.keys():
		if not owned.has(weapon_data):
			weapon_nodes[weapon_data].queue_free()
			weapon_nodes.erase(weapon_data)
	for weapon_data in owned:
		if not weapon_nodes.has(weapon_data):
			var node := weapon_data.scene.instantiate() as Weapon
			node.setup(weapon_data, self)
			player.add_child(node)
			weapon_nodes[weapon_data] = node


func _on_enemy_killed(enemy: Enemy) -> void:
	kills += 1
	if enemy.data.xp_value > 0:
		var residue := residue_pool.acquire() as Residue
		residue.drop(enemy.global_position, enemy.data.xp_value, player, residue_pool)
	if enemy == boss:
		boss = null


func _on_boss_spawned(new_boss: Enemy) -> void:
	boss = new_boss


func _on_residue_created(node: Node) -> void:
	(node as Residue).collected.connect(_on_residue_collected)


func _on_residue_collected(value: int) -> void:
	_pending_levels += experience.add(value)
	_open_level_up()


func _open_level_up() -> void:
	if _pending_levels == 0 or level_up_panel.visible:
		return
	var choices := UpgradeRoller.roll(config.upgrades, player.loadout, rng)
	if choices.is_empty():  # everything is maxed
		_pending_levels = 0
		return
	get_tree().paused = true
	level_up_panel.show_choices(choices, player.loadout)


func _on_upgrade_chosen(item: UpgradeData) -> void:
	player.loadout.apply(item)
	_pending_levels -= 1
	get_tree().paused = false
	_open_level_up()
```

- [ ] **Step 8: Write the passive data**

Stat ints: `MAX_HP=0, SAN_REGEN=1, PICKUP_RADIUS=2, MOVE_SPEED=3, WEAPON_DAMAGE=4, RITUAL_DAMAGE=5`. Each file has this header:
```ini
[gd_resource type="Resource" script_class="PassiveData" format=3]

[ext_resource type="Script" path="res://scripts/data/passive_data.gd" id="1_passive"]
```
followed by its `[resource]` block:

`data/passives/max_hp.tres`:
```ini
[resource]
script = ExtResource("1_passive")
id = &"max_hp"
name_key = "PASSIVE_MAX_HP_NAME"
description_key = "PASSIVE_MAX_HP_DESC"
max_level = 5
stat = 0
value_per_level = 20.0
```

`data/passives/san_regen.tres`:
```ini
[resource]
script = ExtResource("1_passive")
id = &"san_regen"
name_key = "PASSIVE_SAN_REGEN_NAME"
description_key = "PASSIVE_SAN_REGEN_DESC"
max_level = 5
stat = 1
value_per_level = 0.5
```

`data/passives/pickup_radius.tres`:
```ini
[resource]
script = ExtResource("1_passive")
id = &"pickup_radius"
name_key = "PASSIVE_PICKUP_NAME"
description_key = "PASSIVE_PICKUP_DESC"
max_level = 5
stat = 2
value_per_level = 12.0
```

`data/passives/move_speed.tres`:
```ini
[resource]
script = ExtResource("1_passive")
id = &"move_speed"
name_key = "PASSIVE_SPEED_NAME"
description_key = "PASSIVE_SPEED_DESC"
max_level = 5
stat = 3
value_per_level = 0.08
```

`data/passives/weapon_damage.tres`:
```ini
[resource]
script = ExtResource("1_passive")
id = &"weapon_damage"
name_key = "PASSIVE_WEAPON_DAMAGE_NAME"
description_key = "PASSIVE_WEAPON_DAMAGE_DESC"
max_level = 5
stat = 4
value_per_level = 0.1
```

`data/passives/ritual_damage.tres`:
```ini
[resource]
script = ExtResource("1_passive")
id = &"ritual_damage"
name_key = "PASSIVE_RITUAL_DAMAGE_NAME"
description_key = "PASSIVE_RITUAL_DAMAGE_DESC"
max_level = 5
stat = 5
value_per_level = 0.1
```

- [ ] **Step 9: Fill the level-up pool in `data/runs/default_run.tres`**

Replace the file with:
```ini
[gd_resource type="Resource" script_class="RunConfig" format=3]

[ext_resource type="Script" path="res://scripts/data/run_config.gd" id="1_config"]
[ext_resource type="Resource" path="res://data/maps/sangue.tres" id="2_map"]
[ext_resource type="Resource" path="res://data/element_chart.tres" id="3_chart"]
[ext_resource type="Resource" path="res://data/weapons/pistol.tres" id="4_pistol"]
[ext_resource type="Script" path="res://scripts/data/upgrade_data.gd" id="5_upgrade"]
[ext_resource type="Resource" path="res://data/weapons/knife.tres" id="6_knife"]
[ext_resource type="Resource" path="res://data/weapons/ash.tres" id="7_ash"]
[ext_resource type="Resource" path="res://data/weapons/hourglass.tres" id="8_hourglass"]
[ext_resource type="Resource" path="res://data/weapons/final_hour.tres" id="9_final_hour"]
[ext_resource type="Resource" path="res://data/passives/max_hp.tres" id="10_max_hp"]
[ext_resource type="Resource" path="res://data/passives/san_regen.tres" id="11_san_regen"]
[ext_resource type="Resource" path="res://data/passives/pickup_radius.tres" id="12_pickup"]
[ext_resource type="Resource" path="res://data/passives/move_speed.tres" id="13_speed"]
[ext_resource type="Resource" path="res://data/passives/weapon_damage.tres" id="14_weapon_damage"]
[ext_resource type="Resource" path="res://data/passives/ritual_damage.tres" id="15_ritual_damage"]
[ext_resource type="Resource" path="res://data/weapons/bayonet.tres" id="16_bayonet"]

[resource]
script = ExtResource("1_config")
map = ExtResource("2_map")
element_chart = ExtResource("3_chart")
starting_weapon = ExtResource("4_pistol")
upgrades = Array[ExtResource("5_upgrade")]([ExtResource("4_pistol"), ExtResource("6_knife"), ExtResource("7_ash"), ExtResource("8_hourglass"), ExtResource("9_final_hour"), ExtResource("16_bayonet"), ExtResource("10_max_hp"), ExtResource("11_san_regen"), ExtResource("12_pickup"), ExtResource("13_speed"), ExtResource("14_weapon_damage"), ExtResource("15_ritual_damage")])
```

- [ ] **Step 10: Add strings to `locale/strings.csv`**

```csv
PASSIVE_MAX_HP_NAME,Resiliência,Resilience
PASSIVE_MAX_HP_DESC,+20 PV máximo,+20 max PV
PASSIVE_SAN_REGEN_NAME,Foco,Focus
PASSIVE_SAN_REGEN_DESC,"+0,5 SAN por segundo",+0.5 SAN per second
PASSIVE_PICKUP_NAME,Atração,Attraction
PASSIVE_PICKUP_DESC,Coleta resíduo de mais longe,Collects residue from farther away
PASSIVE_SPEED_NAME,Passos Rápidos,Quick Steps
PASSIVE_SPEED_DESC,+8% de velocidade,+8% speed
PASSIVE_WEAPON_DAMAGE_NAME,Treino de Combate,Combat Training
PASSIVE_WEAPON_DAMAGE_DESC,+10% de dano das armas,+10% weapon damage
PASSIVE_RITUAL_DAMAGE_NAME,Conexão,Connection
PASSIVE_RITUAL_DAMAGE_DESC,+10% de dano dos rituais,+10% ritual damage
LEVEL_UP_TITLE,Subiu de nível!,Level up!
LEVEL_UP_NEW,Novo,New
LEVEL_UP_LEVEL,Nível %d,Level %d
HUD_LEVEL,Nv. %d,Lv. %d
HUD_KILLS,Abates: %d,Kills: %d
```

- [ ] **Step 11: Import, run all, verify pass**

```bash
godot --headless --import
godot --headless -s addons/gut/gut_cmdln.gd -gexit; echo "exit=$?"
```
Expected: all pass, `exit=0`.

- [ ] **Step 12: Play it in the web build**

Export and serve as in Task 7 Step 11. Play 2–3 minutes. Expected: XP diamonds drop and fly to you, the level-up panel pauses the game, choices work with mouse and with arrows + Enter, bars and labels update. No console errors.

- [ ] **Step 13: Commit**

```bash
git add scenes/ data/ locale/strings.csv tests/
git commit -m "feat: add XP drops, level-up choice, passives and HUD

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"
```

---

### Task 12: End of run and results screen

**Files:**
- Create: `scenes/ui/results_panel.gd`, `scenes/ui/results_panel.tscn`, `tests/test_end_of_run.gd`
- Modify: `scenes/main/run.gd`, `scenes/main/run.tscn`, `locale/strings.csv`

**Interfaces:**
- Consumes: `Run` (Task 11), `Player.died` (Task 7), `Hud.format_time` (Task 11).
- Produces:
  - `ResultsPanel` (PanelContainer, process ALWAYS): `show_results(victory: bool, elapsed: float, kills: int, level: int)`; vars `title_label: Label` (text `RESULT_VICTORY`/`RESULT_DEFEAT`), `stats_label: Label`; `PlayAgain` button unpauses and reloads the current scene.
  - `Run` gains `ended: bool` and `end_run(victory: bool)` (once; pauses the tree, hides the level-up panel). Player death → defeat. Boss death → victory.

- [ ] **Step 1: Write the failing test `tests/test_end_of_run.gd`**

```gdscript
extends GutTest

const RUN_SCENE := preload("res://scenes/main/run.tscn")

var _run: Run


func before_each() -> void:
	_run = add_child_autofree(RUN_SCENE.instantiate())
	_run.spawner.enabled = false


func after_each() -> void:
	get_tree().paused = false


## A test must never return with the tree paused (GUT's own timers would stop),
## so read the pause state and clear it in one go.
func _was_paused() -> bool:
	var paused := get_tree().paused
	get_tree().paused = false
	return paused


func test_player_death_shows_defeat() -> void:
	_run.player.health.take_damage(9999.0)
	assert_true(_run.ended)
	assert_true(_run.results_panel.visible)
	assert_eq(_run.results_panel.title_label.text, "RESULT_DEFEAT")
	assert_true(_was_paused())


func test_boss_death_shows_victory() -> void:
	_run.spawner.enabled = true
	_run.spawner.update(_run.config.map.boss_time, 0.016)
	assert_not_null(_run.boss)
	_run.boss.take_hit(1.0e9)
	assert_true(_run.ended)
	assert_eq(_run.results_panel.title_label.text, "RESULT_VICTORY")
	assert_true(_was_paused())


func test_run_ends_only_once() -> void:
	_run.end_run(true)
	_run.end_run(false)
	assert_eq(_run.results_panel.title_label.text, "RESULT_VICTORY")
	assert_true(_was_paused())


func test_results_show_time_kills_and_level() -> void:
	var previous := TranslationServer.get_locale()
	TranslationServer.set_locale("en")
	_run.elapsed = 65.0
	_run.kills = 12
	_run.end_run(false)
	assert_eq(_run.results_panel.stats_label.text, "Time: 01:05\nKills: 12\nLevel: 1")
	TranslationServer.set_locale(previous)
	assert_true(_was_paused())


func test_no_level_up_after_the_end() -> void:
	_run.end_run(false)
	_run._on_residue_collected(50)
	assert_false(_run.level_up_panel.visible)
	assert_true(_was_paused())
```

- [ ] **Step 2: Run and verify it fails**

```bash
godot --headless -s addons/gut/gut_cmdln.gd -gexit -gtest=res://tests/test_end_of_run.gd; echo "exit=$?"
```
Expected: fails (`ended`/`results_panel` missing).

- [ ] **Step 3: Write the results panel**

`scenes/ui/results_panel.gd`:
```gdscript
class_name ResultsPanel
extends PanelContainer
## End of run: victory or defeat, time, kills, level, and Play again.
## Keeps running while the tree is paused.

@onready var title_label: Label = $VBox/Title
@onready var stats_label: Label = $VBox/Stats
@onready var _again: Button = $VBox/PlayAgain


func _ready() -> void:
	_again.pressed.connect(_on_again_pressed)


func show_results(victory: bool, elapsed: float, kills: int, level: int) -> void:
	title_label.text = "RESULT_VICTORY" if victory else "RESULT_DEFEAT"
	stats_label.text = "\n".join([
		tr("RESULT_TIME") % Hud.format_time(elapsed),
		tr("RESULT_KILLS") % kills,
		tr("RESULT_LEVEL") % level,
	])
	show()
	_again.grab_focus()


func _on_again_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()
```

`scenes/ui/results_panel.tscn`:
```ini
[gd_scene format=3]

[ext_resource type="Script" path="res://scenes/ui/results_panel.gd" id="1_results"]

[node name="ResultsPanel" type="PanelContainer"]
process_mode = 3
visible = false
anchors_preset = 8
anchor_left = 0.5
anchor_top = 0.5
anchor_right = 0.5
anchor_bottom = 0.5
offset_left = -120.0
offset_top = -90.0
offset_right = 120.0
offset_bottom = 90.0
grow_horizontal = 2
grow_vertical = 2
script = ExtResource("1_results")

[node name="VBox" type="VBoxContainer" parent="."]
layout_mode = 2

[node name="Title" type="Label" parent="VBox"]
layout_mode = 2
horizontal_alignment = 1

[node name="Stats" type="Label" parent="VBox"]
layout_mode = 2
auto_translate_mode = 2
horizontal_alignment = 1

[node name="PlayAgain" type="Button" parent="VBox"]
layout_mode = 2
text = "PLAY_AGAIN"
```

- [ ] **Step 4: Add it to `scenes/main/run.tscn`**

```ini
[ext_resource type="PackedScene" path="res://scenes/ui/results_panel.tscn" id="7_results"]
```
```ini
[node name="ResultsPanel" parent="UI" instance=ExtResource("7_results")]
```

- [ ] **Step 5: Update `scenes/main/run.gd`**

Add with the other vars:
```gdscript
var ended := false
```
Add with the other `@onready` vars:
```gdscript
@onready var results_panel: ResultsPanel = $UI/ResultsPanel
```
In `_ready()`, right after `player.setup(config)`, add:
```gdscript
	player.died.connect(end_run.bind(false))
```
Add after `_physics_process`:
```gdscript
func end_run(victory: bool) -> void:
	if ended:
		return
	ended = true
	get_tree().paused = true
	level_up_panel.hide()
	results_panel.show_results(victory, elapsed, kills, experience.level)
```
In `_on_enemy_killed`, replace
```gdscript
	if enemy == boss:
		boss = null
```
with
```gdscript
	if enemy == boss:
		boss = null
		end_run(true)
```
In `_open_level_up`, change the first condition to:
```gdscript
	if ended or _pending_levels == 0 or level_up_panel.visible:
```

- [ ] **Step 6: Add strings to `locale/strings.csv`**

```csv
RESULT_VICTORY,Vitória,Victory
RESULT_DEFEAT,Você caiu,You fell
RESULT_TIME,Tempo: %s,Time: %s
RESULT_KILLS,Abates: %d,Kills: %d
RESULT_LEVEL,Nível: %d,Level: %d
PLAY_AGAIN,Jogar de novo,Play again
```

- [ ] **Step 7: Import, run all, verify pass**

```bash
godot --headless --import
godot --headless -s addons/gut/gut_cmdln.gd -gexit; echo "exit=$?"
```
Expected: all pass, `exit=0`.

- [ ] **Step 8: Commit**

```bash
git add scenes/ locale/strings.csv tests/
git commit -m "feat: end the run on death or boss kill with a results screen

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"
```

---

### Task 13: Dev flags, stress test and fps notes

**Files:**
- Create: `scripts/launch_flags.gd`, `scenes/main/stress_test.tscn`, `scenes/main/stress_test.gd`, `docs/milestones/m1-notes.md`, `tests/test_launch_flags.gd`, `tests/test_stress_test.gd`
- Modify: `scenes/main/boot.gd`, `scenes/ui/hud.gd`, `scenes/ui/hud.tscn`, `README.md`

**Interfaces:**
- Consumes: `Run` (Task 12), `Spawner.spawn`, `Player.invulnerable` (Task 8), `Weapon.shots` (Task 9).
- Produces:
  - `LaunchFlags.parse(query: String) -> Dictionary` (`"?stress&speed=4"` → `{"stress": "", "speed": "4"}`) and `LaunchFlags.current() -> Dictionary` (web: `window.location.search`; desktop: user args after `--`, e.g. `-- --stress --speed=4`).
  - Flags: `stress` (boot opens the stress scene), `speed=N` (`Engine.time_scale`, 0.1–10), `fps` (HUD shows `FPS n | enemies n`).
  - Stress scene prints `STRESS_RESULT avg=<fps> min=<fps> enemies=<n>` once after 5 s warmup + 30 s measurement.

- [ ] **Step 1: Write the failing tests**

`tests/test_launch_flags.gd`:
```gdscript
extends GutTest


func test_parse_query() -> void:
	assert_eq(LaunchFlags.parse("?stress&speed=4"), {"stress": "", "speed": "4"})
	assert_eq(LaunchFlags.parse("fps"), {"fps": ""})
	assert_eq(LaunchFlags.parse(""), {})
	assert_eq(LaunchFlags.parse("?"), {})


func test_no_flags_when_run_by_the_test_runner() -> void:
	assert_eq(LaunchFlags.current(), {})
```

`tests/test_stress_test.gd`:
```gdscript
extends GutTest


func test_stress_scene_keeps_300_enemies_around_an_invulnerable_player() -> void:
	var stress: Node = add_child_autofree(load("res://scenes/main/stress_test.tscn").instantiate())
	for i in 2:  # process_frame fires before _process, so wait two
		await get_tree().process_frame
	assert_eq(stress.run.enemy_pool.active.size(), 300)
	assert_true(stress.run.player.invulnerable)
	assert_false(stress.run.spawner.enabled)
	assert_gt(stress.run.weapon_nodes.size(), 1, "every base weapon is equipped")
```

- [ ] **Step 2: Run and verify they fail**

```bash
godot --headless -s addons/gut/gut_cmdln.gd -gexit; echo "exit=$?"
```
Expected: both new files fail.

- [ ] **Step 3: Write `scripts/launch_flags.gd`**

```gdscript
class_name LaunchFlags
extends RefCounted
## Dev flags. Web: URL query (index.html?stress&speed=4).
## Desktop: user args (godot --path . -- --stress --speed=4).


static func parse(query: String) -> Dictionary:
	var result := {}
	for part in query.trim_prefix("?").split("&", false):
		var pair := part.split("=", true, 1)
		result[pair[0]] = pair[1] if pair.size() > 1 else ""
	return result


static func current() -> Dictionary:
	if OS.has_feature("web"):
		return parse(str(JavaScriptBridge.eval("window.location.search", true)))
	return parse("&".join(OS.get_cmdline_user_args()).replace("--", ""))
```

- [ ] **Step 4: Write the stress scene**

`scenes/main/stress_test.gd`:
```gdscript
extends Node
## Dev-only (its label isn't player-facing, so it isn't translated).
## Keeps TARGET_ENEMIES unkillable enemies on an invulnerable player with every base
## weapon at max level, then measures fps for MEASURE_SECONDS after a warmup.
## Open with ?stress on the web build, or `godot --path . -- --stress` on desktop.

const RUN_SCENE := preload("res://scenes/main/run.tscn")
const TARGET_ENEMIES := 300
const WARMUP_SECONDS := 5.0
const MEASURE_SECONDS := 30.0
const ENEMY_HP_MULTIPLIER := 100000.0  ## nobody dies, so the count stays at 300

var run: Run
var result := ""
var _label: Label
var _start_msec := 0
var _frames := 0
var _min_fps := 1000


func _ready() -> void:
	run = RUN_SCENE.instantiate()
	add_child(run)
	run.spawner.enabled = false
	run.player.invulnerable = true
	for item in run.config.upgrades:
		if item is WeaponData and not (item as WeaponData).is_evolution():
			while run.player.loadout.can_level(item):
				run.player.loadout.apply(item)
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	_label = Label.new()
	_label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_label.position = Vector2(4, 50)
	layer.add_child(_label)
	_start_msec = Time.get_ticks_msec()


func _process(_delta: float) -> void:
	var kinds := run.config.map.phases[-1].enemies
	while run.enemy_pool.active.size() < TARGET_ENEMIES:
		run.spawner.spawn(kinds[randi() % kinds.size()], ENEMY_HP_MULTIPLIER)
	var seconds := (Time.get_ticks_msec() - _start_msec) / 1000.0
	var fps := int(Engine.get_frames_per_second())
	if seconds > WARMUP_SECONDS and result == "":
		_frames += 1
		_min_fps = mini(_min_fps, fps)
		if seconds >= WARMUP_SECONDS + MEASURE_SECONDS:
			result = "STRESS_RESULT avg=%.1f min=%d enemies=%d" % [_frames / MEASURE_SECONDS, _min_fps, run.enemy_pool.active.size()]
			print(result)
	_label.text = "FPS %d | enemies %d | %s" % [fps, run.enemy_pool.active.size(), result if result != "" else "measuring..."]
```

`scenes/main/stress_test.tscn`:
```ini
[gd_scene format=3]

[ext_resource type="Script" path="res://scenes/main/stress_test.gd" id="1_stress"]

[node name="StressTest" type="Node"]
script = ExtResource("1_stress")
```

- [ ] **Step 5: Read the flags in `scenes/main/boot.gd`**

Replace the file with:
```gdscript
extends Control
## Title screen until the hub exists (M5): title and a Play button.
## Also reads the dev flags (scripts/launch_flags.gd).

const RUN_SCENE := "res://scenes/main/run.tscn"
const STRESS_SCENE := "res://scenes/main/stress_test.tscn"

@onready var _play: Button = $PlayButton


func _ready() -> void:
	GameInput.ensure_actions()
	var flags := LaunchFlags.current()
	if flags.has("speed"):
		Engine.time_scale = clampf(float(flags["speed"]), 0.1, 10.0)
	if flags.has("stress"):
		get_tree().change_scene_to_file.call_deferred(STRESS_SCENE)
		return
	_play.pressed.connect(_on_play_pressed)
	_play.grab_focus()


func _on_play_pressed() -> void:
	get_tree().change_scene_to_file(RUN_SCENE)
```

- [ ] **Step 6: Add the fps counter to the HUD**

In `scenes/ui/hud.tscn`, add at the end:
```ini
[node name="FpsLabel" type="Label" parent="."]
visible = false
layout_mode = 0
offset_left = 4.0
offset_top = 26.0
offset_right = 204.0
offset_bottom = 49.0
auto_translate_mode = 2
```

In `scenes/ui/hud.gd`, add with the other `@onready` vars:
```gdscript
@onready var _fps: Label = $FpsLabel  ## dev-only, shown with the fps flag
```
At the end of `_ready()`:
```gdscript
	_fps.visible = LaunchFlags.current().has("fps")
```
At the end of `_process()`:
```gdscript
	if _fps.visible:
		_fps.text = "FPS %d | enemies %d" % [Engine.get_frames_per_second(), run.enemy_pool.active.size()]
```

- [ ] **Step 7: Import, run all, verify pass**

```bash
godot --headless --import
godot --headless -s addons/gut/gut_cmdln.gd -gexit; echo "exit=$?"
```
Expected: all pass, `exit=0`.

- [ ] **Step 8: Measure in the web build**

```bash
mkdir -p build/web && godot --headless --export-release "Web" build/web/index.html
python3 -m http.server 8060 --directory build/web
```
Open http://localhost:8060/?stress in the built-in browser pane (make sure the pane is visible, or the browser throttles it). Wait ~40 s, then read the console for the `STRESS_RESULT` line. Stop the server.

**Gate:** if `avg` < 60, stop and report the numbers to the controller instead of continuing. The controller decides the optimization (spec §5.4: profile first, then e.g. enemy separation off, fewer physics areas, `PhysicsServer2D`/`MultiMeshInstance2D` for enemies).

- [ ] **Step 9: Write `docs/milestones/m1-notes.md`**

Fill in the measured values:
```markdown
# M1 notes

## Stress test (spec §5.4)

Scene: `scenes/main/stress_test.tscn` (300 unkillable enemies, invulnerable player, Pistola + Faca + Cinza Lenta + Ampulheta at max level). Measured over 30 s after a 5 s warmup.

| Date | Build | Where | avg fps | min fps | enemies |
|---|---|---|---|---|---|
| <YYYY-MM-DD> | web release, local server | Claude app browser pane, <Mac model> | <avg> | <min> | 300 |

Kowa adds a row from his own Chrome (open `http://localhost:8060/?stress`).

## Dev flags

- `?stress` — stress scene. `?speed=4` — 4× game speed (reach the boss in ~5 min). `?fps` — fps and enemy count in the HUD.
- Desktop: `godot --path . -- --stress --speed=4 --fps`.
```

- [ ] **Step 10: Add the dev flags to `README.md`**

Append:
```markdown
## Dev flags

Web: add to the URL, e.g. `index.html?speed=4&fps`. Desktop: `godot --path . -- --speed=4 --fps`.

- `stress`: 300-enemy fps test (prints `STRESS_RESULT` to the console)
- `speed=N`: game speed multiplier (0.1–10)
- `fps`: show fps and enemy count
```

- [ ] **Step 11: Commit**

```bash
git add scripts/launch_flags.gd scripts/*.uid scenes/ docs/milestones/m1-notes.md README.md tests/
git commit -m "feat: add dev flags and 300-enemy stress test

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"
```

---

### Task 14: M1 exit check

**Files:**
- Create: `docs/playtest-checklist.md`
- Modify: `docs/superpowers/specs/2026-11-28-projeto-membrana-design.md` (tick M1 boxes), `docs/milestones/m1-notes.md`

- [ ] **Step 1: Write `docs/playtest-checklist.md`**

```markdown
# Playtest checklist

Run on the web build (local server or itch.io). Tick every box before closing a milestone.

## M1 — Playable core
- [ ] Boot shows the title and Jogar/Play; Enter and click both start the run.
- [ ] WASD and arrows move; diagonals aren't faster.
- [ ] Gamepad (left stick + d-pad) moves. *(Not blocking M1 if no controller is available yet.)*
- [ ] Floor scrolls with no visible edge.
- [ ] PV drops while touching creatures; the run ends at 0 PV with "Você caiu".
- [ ] SAN drops when rituals fire; rituals stop at low SAN while Pistola/Faca keep firing; SAN regenerates.
- [ ] Each of the 5 creatures shows up over time; waves get denser.
- [ ] XP drops fly to the player; level-up pauses and offers 3 different choices; keyboard works in the panel.
- [ ] Cinza Lenta + Ampulheta at level 8 → Hora Final is offered; after picking it, both are gone and the zone follows the player.
- [ ] Pistola + Faca at level 8 → Baioneta is offered; it slashes ahead and fires piercing shots.
- [ ] The boss appears at 18:00, dashes, and its bar shows at the bottom; killing it shows "Vitória".
- [ ] "Jogar de novo" starts a fresh run.
- [ ] With `?fps`, fps stays at 60 with 300+ enemies late in the run.
- [ ] Switch the browser to English: all text is in English.
```

- [ ] **Step 2: Full test run and web export**

```bash
godot --headless --import
godot --headless -s addons/gut/gut_cmdln.gd -gexit; echo "exit=$?"
mkdir -p build/web && godot --headless --export-release "Web" build/web/index.html; echo "exit=$?"
```
Expected: both `exit=0`.

- [ ] **Step 3: Quick boss check (agent)**

Serve `build/web` and open http://localhost:8060/?speed=8&fps in the built-in browser pane. Click Jogar. Keep the player alive by moving (or accept dying); the goal is only to confirm the boss spawns around 2:15 real time and the console has no errors. Report what you saw. Stop the server.

- [ ] **Step 4 (Kowa, manual): Full 20-minute run**

Kowa serves the build (`python3 -m http.server 8060 --directory build/web`), opens http://localhost:8060/?fps in Chrome, plays one full run to the boss at normal speed and goes through `docs/playtest-checklist.md`. Bugs found go back to the controller as fix tasks before continuing.

- [ ] **Step 5 (Kowa, manual): Confirm the Element cycle**

Check the cycle in the official book (Morte → Sangue → Conhecimento → Energia → Morte, spec §3.4). If it differs, tell the controller: only `Element.OPPRESSES` and `test_element_chart.gd` change.

- [ ] **Step 6: Record the results**

In `docs/milestones/m1-notes.md`, add:
```markdown
## Exit check

- <YYYY-MM-DD>: full run by Kowa on the web build, <victory/defeat at MM:SS>, fps with `?fps` late in the run: <n> with <n> enemies.
- Gamepad: <tested / not tested yet>.
- Element cycle: <confirmed in the book / changed to ...>.
```
In the spec, tick every M1 box (`- [ ]` → `- [x]`) and change the status line to `approved design; M0 done (2026-11-29); M1 done (<date>)`.

- [ ] **Step 7: Commit**

```bash
git add docs/
git commit -m "docs: record M1 exit check

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"
```

- [ ] **Step 8: Merge to `main` (controller, after Kowa's OK)**

Ask Kowa first: this pushes `main` and CI uploads the new build to the itch.io draft page. After a yes:
```bash
git checkout main
git merge --ff-only dev
git push origin main dev
gh run watch --exit-status
git checkout dev
```
Expected: CI green and a new build on the itch.io draft page.

---

## Notes for later milestones (not part of M1)

- **M2:** pause menu, settings, title screen polish, pixel font, OS-locale default + language picker, seal/notices, desktop builds, project icon, pause on window focus loss.
- **M2/M3:** replace code-drawn shapes with sprites (each in `assets/manifest.csv`). In the same commit as the first asset, extend `tests/test_asset_manifest.gd` (M0 review): `ai` is `yes`/`no`, `author` and `license` not empty, each listed path exists, paths `strip_edges()`-ed, only `res://assets/manifest.csv` skipped.
- **M4:** full Element table tuning, rituals of other Elements, more evolutions, more maps.
- **M5:** NEX gain per run and the "more NEX" passive Kowa asked for (needs NEX to exist first); classes replace `RunConfig` base stats.
- **When CI is next touched (M0 review):** pin the butler version in the broth URL; add a `concurrency` group.
- **Known simplifications (`ponytail:` comments):** linear XP curve; no enemy separation; O(n) pool erase. Revisit if playtests or the profiler flag them.
