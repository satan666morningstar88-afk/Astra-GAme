extends RefCounted

enum { HERB, SCRAP, CORE, MEDKIT, STIM, BLADE, CELL, WOOD, FOOD }
const Atlas := preload("res://scripts/atlas.gd")
const Radio := preload("res://scripts/radio.gd")
const Gear := preload("res://scripts/gear.gd")

const PATH := "user://relic_caravan_save.json"
const BACKUP := "user://relic_caravan_save.v1.json"
const DAY_SECONDS := 240.0
const HOME := Vector3(0, 0, 1)
const LIMIT := Vector3(96, 0, 80)
const PARK_LIMIT := LIMIT - Vector3(8, 0, 8)
const ITEMS := [
	"Herbs", "Scrap", "Cores", "Medkit", "Stimulant", "Blade", "Power cell", "Timber", "Rations"
]
const RAW := [HERB, SCRAP, CORE, WOOD]
const MOTOR := 4
const MAX_TIERS := [3, 3, 3, 3, 1]
const BUILDS := ["Pack rack", "Tool grinder", "Field kitchen", "Beacon array", "Drivetrain"]
const BENEFITS := [
	"+6 pack space",
	"+20% swing speed",
	"+10 food per ration",
	"+1 m safe radius",
	"F to pack up and drive your base"
]
const PLANS := [
	{WOOD: 4, SCRAP: 2},
	{SCRAP: 4, WOOD: 2},
	{WOOD: 3, HERB: 4},
	{SCRAP: 4, WOOD: 4, CORE: 1},
	{SCRAP: 6, WOOD: 4, CORE: 2}
]
const RECIPES := {
	FOOD: {HERB: 2},
	MEDKIT: {HERB: 2},
	STIM: {HERB: 1, SCRAP: 1},
	BLADE: {SCRAP: 3},
	CELL: {CORE: 1, SCRAP: 1}
}

var gold: int = 20
var alternate_route: bool = false
var hidden_trader: int = 1
var clock: float = 21.0
var hp: int = 100
var food: float = 100
var position: Vector3 = HOME
var base_position := Vector3.ZERO
var driving: bool = false
var look := Vector2(PI, -.09)
var heading: float = 0
var inventory: Array[int] = [2, 1, 0, 1, 0, 0, 0, 0, 2]
var levels: Array[int] = [0, 0, 0, 0, 0]
# Unsecured raw materials travel in pickup order. Consumables and wares travel separately.
var cargo: Array[int] = []
var scavenged: Array[int] = []
var slain: Array[int] = []
var contacts: Array[int] = []
var atlas := Atlas.new()
var radio := Radio.new()
var drops: Array[Gear.Drop] = []
var restock := true
var weapons: Array[int] = [Gear.KNIFE]
var equipped: int = Gear.KNIFE
var writable: bool = true


func capacity() -> int:
	return 12 + levels[0] * 6


func radius() -> float:
	return 8.0 + levels[3]


func safe() -> bool:
	return not driving and position.distance_to(base_position) <= radius()


func motor_ready() -> bool:
	return levels[MOTOR] == 1


func pack_base() -> bool:
	if not motor_ready() or not safe():
		return false
	unload()
	driving = true
	position = base_position
	heading = 0
	return true


func deploy() -> void:
	driving = false
	base_position = position
	position = base_position + HOME


func night() -> bool:
	return clock >= DAY_SECONDS * 0.5


func phase() -> String:
	if clock < 12:
		return "Dawn"
	if clock < 106:
		return "Daylight"
	if clock < 120:
		return "Dusk"
	return "Night"


func time_label() -> String:
	var minutes := int(clock * 1440.0 / DAY_SECONDS) + 360
	return "%02d:%02d" % [(minutes / 60) % 24, minutes % 60]


func dawn() -> void:
	alternate_route = not alternate_route
	hidden_trader = randi_range(1, 2)
	clock = 0
	scavenged.clear()
	slain.clear()
	contacts.clear()
	drops.clear()
	restock = true
	radio.dispatched = false
	atlas.searched = 0


func cost(index: int) -> Dictionary:
	var result: Dictionary = {}
	for item: int in PLANS[index]:
		result[item] = int(PLANS[index][item]) * (levels[index] + 1)
	return result


func can_pay(required: Dictionary) -> bool:
	for item: int in required:
		if inventory[item] < required[item]:
			return false
	return true


func _pay(required: Dictionary) -> bool:
	if not safe() or not can_pay(required):
		return false
	for item: int in required:
		inventory[item] -= required[item]
	return true


func upgrade(index: int) -> bool:
	if levels[index] >= MAX_TIERS[index] or not _pay(cost(index)):
		return false
	levels[index] += 1
	return true


func craft(item: int) -> bool:
	if not RECIPES.has(item) or not _pay(RECIPES[item]):
		return false
	inventory[item] += 1
	return true


func receive(item: int, qty: int) -> int:
	if item in RAW and not safe():
		qty = mini(qty, capacity() - cargo.size())
		for i: int in qty:
			cargo.append(item)
	else:
		inventory[item] += qty
	return qty


func unload() -> int:
	if not safe():
		return 0
	return _store_cargo()


func dispatch() -> int:
	if safe() or driving or radio.allies() < 3 or radio.dispatched or cargo.is_empty():
		return 0
	radio.dispatched = true
	return _store_cargo()


func _store_cargo() -> int:
	var count := cargo.size()
	for item: int in cargo:
		inventory[item] += 1
	cargo.clear()
	return count


func rescue() -> int:
	var count := cargo.size()
	cargo.resize(floori(count * .75) if Radio.TIE_DOWNS in radio.learned else count / 2)
	position = base_position + HOME
	hp = 60
	food = maxf(45, food)
	return count - unload()


func save() -> void:
	if not writable:
		return
	var file := FileAccess.open(PATH + ".tmp", FileAccess.WRITE)
	if not file:
		push_error("Cannot open caravan save")
		return
	var loot: Array[Array] = []
	for drop: Gear.Drop in drops:
		loot.append(drop.data())
	file.store_string(
		JSON.stringify(
			{
				"version": 2,
				"gold": gold,
				"clock": clock,
				"alternate_route": alternate_route,
				"hidden_trader": hidden_trader,
				"driving": driving,
				"heading": heading,
				"look": [look.x, look.y],
				"base": [base_position.x, base_position.z],
				"position": [position.x, position.z],
				"hp": hp,
				"food": food,
				"inventory": inventory,
				"cargo": cargo,
				"levels": levels,
				"scavenged": scavenged,
				"slain": slain,
				"contacts": contacts,
				"weapons": weapons,
				"equipped": equipped,
				"drops": loot,
				"restock": restock,
				"radio": radio.data(),
				"atlas": atlas.data()
			}
		)
	)
	file.close()
	if DirAccess.rename_absolute(PATH + ".tmp", PATH) != OK:
		push_error("Cannot replace caravan save")


func restore() -> void:
	if not FileAccess.file_exists(PATH):
		return
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if not data is Dictionary or int(data.get("version", 0)) not in [1, 2]:
		writable = false
		return
	var old: bool = data.version == 1
	if old and not FileAccess.file_exists(BACKUP):
		if DirAccess.copy_absolute(PATH, BACKUP) != OK:
			writable = false
			return
	alternate_route = bool(data.get("alternate_route", false))
	hidden_trader = clampi(int(data.get("hidden_trader", 1)), 1, 2)
	gold = maxi(0, int(data.get("gold", gold)))
	for key: String in ["inventory", "levels"]:
		var dest: Array = get(key)
		var values: Array = data.get(key, [])
		for i: int in mini(dest.size(), values.size()):
			dest[i] = clampi(int(values[i]), 0, MAX_TIERS[i] if key == "levels" else 999999)
	if old:
		# The old counter contents now belong to the survivor. Ore becomes scrap.
		for value: Variant in data.get("stock", []):
			if int(value) in [MEDKIT, STIM, BLADE, CELL]:
				inventory[int(value)] += 1
		if data.get("evening", false):
			clock = DAY_SECONDS * 0.51
		return
	radio.restore(data.get("radio", {}))
	atlas.restore(data.get("atlas", {}))
	weapons.assign([Gear.KNIFE])
	for id: Variant in data.get("weapons", []):
		if int(id) > 0 and int(id) < Gear.NAMES.size() and int(id) not in weapons:
			weapons.append(int(id))
	equipped = int(data.get("equipped", Gear.KNIFE))
	if equipped not in weapons:
		equipped = Gear.KNIFE
	drops.clear()
	restock = bool(data.get("restock", true))
	for row: Array in data.get("drops", []):
		var drop := Gear.Drop.new()
		if drop.restore(row, ITEMS.size(), LIMIT):
			drops.append(drop)
	hp = clampi(int(data.get("hp", hp)), 1, 100)
	food = clampf(float(data.get("food", food)), 0, 100)
	clock = clampf(float(data.get("clock", clock)), 0, DAY_SECONDS)
	var camp: Array = data.get("base", [])
	if camp.size() == 2 and motor_ready():
		base_position = Vector3(float(camp[0]), 0, float(camp[1])).clamp(-PARK_LIMIT, PARK_LIMIT)
	driving = motor_ready() and bool(data.get("driving", false))
	heading = float(data.get("heading", 0))
	var gaze: Array = data.get("look", [])
	if gaze.size() == 2:
		look = Vector2(float(gaze[0]), clampf(float(gaze[1]), -1.39, 1.39))
	var coords: Array = data.get("position", [])
	if coords.size() == 2:
		position = Vector3(float(coords[0]), 0, float(coords[1])).clamp(-LIMIT, LIMIT)
	for key: String in ["cargo", "scavenged", "slain", "contacts"]:
		var dest: Array = get(key)
		dest.clear()
		for value: Variant in data.get(key, []):
			if key != "cargo" or (int(value) in RAW and dest.size() < capacity()):
				dest.append(int(value))
