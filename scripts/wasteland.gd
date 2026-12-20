extends Node3D

const Atlas := preload("res://scripts/atlas.gd")
const Towns := preload("res://scripts/towns.gd")
const Gear := preload("res://scripts/gear.gd")
const Radio := preload("res://scripts/radio.gd")
const State := preload("res://scripts/save_system.gd")
const Monster := preload("res://scripts/monster.gd")
const Trader := preload("res://scripts/field_trader.gd")
const RESOURCES := [State.WOOD, State.SCRAP, State.HERB, State.FOOD]
const MODELS := ["timber", "salvage", "herb_cluster", "provisions"]
const HITS := [2, 3, 1, 1]
const YIELD := [3, 3, 2, 1]


class Supply:
	extends Node3D
	var slot: int
	var kind: int
	var hp: int


var towns := Towns.new()
var game: Node
var state: State
var obstacles: Array[Rect2] = []
var traders: Array[Trader] = []
var supplies: Array[Supply] = []
var monsters: Array[Monster] = []
var rng := RandomNumberGenerator.new()
var reserved: Array[Vector3] = []
var deposits: Array[Vector3] = []
var nests: Array[Vector3] = []
var residents: Dictionary[int,int] = {}
var props: Array[Node3D] = []
var terrain: Array[Rect2] = []
var blockers: Array[Rect2] = []
var tall_props: Array[Node3D] = []


func build(world: Node) -> void:
	game = world
	state = game.state
	rng.seed = 563
	var soil: Node3D = game.model(self, "dust", Vector3.ZERO)
	soil.scale = Vector3(1.9, 1, 1.81)
	lay_roads()
	for route: Array in Trader.ROUTES:
		for site: Vector3 in route:
			reserved.append(site)
			reserved.append(site + Vector3(0, 0, -2))
	# The first salvage sites sit just beyond the largest possible perimeter.
	deposits = [
		Vector3(11.9, 0, 1.6),
		Vector3(13.6, 0, -2),
		Vector3(11.7, 0, -4),
		Vector3(3.4, 0, 12),
		Vector3(-1.4, 0, -12),
		Vector3(2.2, 0, -12.7),
		Vector3(-11.8, 0, -1),
		Vector3(-6, 0, -11),
		Vector3(-12.5, 0, 3),
		Vector3(-15, 0, .5),
		Vector3(-3.5, 0, 12),
		Vector3(13, 0, 6)
	]
	nests = [Vector3(16, 0, 6), Vector3(-12, 0, -7), Vector3(3, 0, -17), Vector3(-4, 0, 16)]
	reserved.append_array(deposits)
	reserved.append_array(nests)
	for side: int in [-1, 1]:
		for i: int in range(-5, 6):
			# Preserve the old exclusion strips for deterministic central spawn IDs.
			for old_edge: Vector3 in [Vector3(i * 8, 0, side * 36), Vector3(side * 43, 0, i * 8)]:
				reserved.append(old_edge)
				if i % 3 == 0:
					reserved.append(old_edge + Vector3.RIGHT * 1.65)
					reserved.append(old_edge + Vector3.LEFT * 1.65)
		for dist: float in [9, 21, 34]:
			prop("pole", Vector3(dist * side, 0, -3.55))
			prop("pole", Vector3(-3.65, 0, dist * side))
		prop("wreck", Vector3(-8.6 * side, 0, -7.4 * side))
		prop("barrier", Vector3(-6.5 * side, 0, 7.3 * side))
	for i: int in 67:
		var spot := free_location(4.0, true)
		var kind: String = ["wreck", "snag", "pole", "shell", "pine_blue", "barrels", "barrier"][
			i % 7
		]
		prop(kind, spot, rng.randf_range(.81, 1.12))
	for i: int in 60:
		deposits.append(free_location(2.45, false))
	for i: int in 29:
		nests.append(free_location(2.8, false))
	add_child(towns)
	towns.build(world)
	expand_region()
	repopulate()


func lay_roads() -> void:
	var outer := RandomNumberGenerator.new()
	outer.seed = 713
	for x: int in range(-14, 15):
		for z: int in range(-12, 13):
			var spot := Vector3(x * 8, 0, z * 8)
			var vertical := x == 0 or absi(x) == 9
			var horizontal := z == 0 or absi(z) == 7
			if vertical and horizontal:
				game.model(self, "junction", spot)
			elif vertical or horizontal:
				var tile: Node3D = game.model(self, "highway", spot)
				if horizontal:
					tile.rotation.y = PI / 2
			else:
				var central := absi(x) <= 6 and absi(z) <= 5
				var turn := (rng if central else outer).randi_range(0, 3)
				if Atlas.district(spot, 16) < 0:
					var ground: Node3D = game.model(self, "dust_patch", spot)
					ground.rotation.y = turn * PI / 2


func expand_region() -> void:
	for s: int in [-1, 1]:
		for i: int in range(-12, 13):
			prop("shell" if i % 3 == 0 else "snag", Vector3(i * 8, 0, s * 83), 1.4)
			if absi(i) < 11:
				prop("shell" if i % 3 == 0 else "pine_blue", Vector3(s * 99, 0, i * 8), 1.38)
	for i: int in 192:
		var asset: String = ["wreck", "snag", "pole", "shell", "pine_blue", "barrels", "barrier"][
			i % 7
		]
		prop(asset, free_location(4.45, true, true), rng.randf_range(.78, 1.36))
	for i: int in 128:
		deposits.append(free_location(2.85, false, true))
	for i: int in 48:
		nests.append(free_location(4.25, false, true))

	for town: int in Atlas.CENTERS.size():
		for room: int in Atlas.ROOMS_PER_TOWN:
			residents[nests.size()] = 3 + town
			nests.append(Atlas.site(town, room) + Vector3(1.4, 0, -1))
		residents[nests.size()] = 3 + town
		nests.append(Atlas.CENTERS[town])


func free_location(gap: float, roadside: bool, outer: bool = false) -> Vector3:
	var spot := Vector3.ZERO
	for attempt: int in 500:
		if outer:
			spot = Vector3(rng.randf_range(-94, 94), 0, rng.randf_range(-78, 78))
			if (absf(spot.x) <= 41 and absf(spot.z) <= 35) or Atlas.district(spot, 19) >= 0:
				continue
			if roadside and (absf(absf(spot.x) - 72) < 4.75 or absf(absf(spot.z) - 56) < 4.75):
				continue
		else:
			spot = Vector3(rng.randf_range(-38, 38), 0, rng.randf_range(-32, 32))
		if spot.length() < 13.5 or (roadside and (absf(spot.x) < 4 or absf(spot.z) < 4)):
			continue
		var clear := true
		for used: Vector3 in reserved:
			if used.distance_to(spot) < gap:
				clear = false
				break
		if clear:
			reserved.append(spot)
			return spot
	push_error("Could not place scenery")
	return spot


func prop(asset: String, pos: Vector3, factor: float = 1) -> void:
	var item: Node3D = game.model(self, asset, pos, factor)
	reserved.append(pos)
	var size := Vector2(.95, .95)
	match asset:
		"shell":
			size = Vector2(5.3, 1.6)
		"wreck":
			size = Vector2(4.36, 2.16)
		"barrier":
			size = Vector2(3.3, 1.1)
		"barrels":
			size = Vector2(1.72, 1.1)
	size = size * factor + Vector2(.56, .56)
	if asset.begins_with("cistern"):
		size = Vector2(3.67, 3.67)
	var rect := Rect2(Vector2(pos.x, pos.z) - size / 2, size)
	props.append(item)
	terrain.append(rect)
	if (
		asset.begins_with("cistern")
		or asset in ["shell", "wreck", "pine_blue", "snag", "pole", "streetlamp"]
	):
		blockers.append(rect.grow(.77))
	if (
		asset.begins_with("cistern")
		or asset in ["shell", "pine_blue", "snag", "pole", "wreck", "streetlamp"]
	):
		tall_props.append(item)
	if size.x > 3:
		reserved.append(pos + Vector3.RIGHT * 1.65)
		reserved.append(pos + Vector3.LEFT * 1.65)


func repopulate() -> void:
	towns.refresh()
	for old: Node in traders + supplies + monsters:
		old.queue_free()
	traders.clear()
	supplies.clear()
	monsters.clear()
	for i: int in Trader.NAMES.size():
		var trader := Trader.new()
		add_child(trader)
		trader.set_up(game, i, state)
		traders.append(trader)
	for i: int in deposits.size():
		if state.scavenged.has(i):
			continue
		var supply := Supply.new()
		supply.slot = i
		supply.kind = i % 4
		supply.hp = HITS[supply.kind]
		add_child(supply)
		supply.position = deposits[i]
		game.model(supply, MODELS[supply.kind], Vector3.ZERO)
		supplies.append(supply)
	for i: int in nests.size():
		if state.slain.has(i):
			continue
		var enemy := Monster.new()
		add_child(enemy)
		enemy.set_up(game, i, nests[i], residents.get(i, i % 3))
		monsters.append(enemy)

	place_base()


func place_base() -> void:
	obstacles.assign(towns.solids)
	for i: int in props.size():
		var obj := props[i]
		obj.visible = state.driving or obj.position.distance_to(state.base_position) > 8.6
		if obj.visible:
			obstacles.append(terrain[i])
	for supply: Supply in supplies:
		supply.visible = (
			state.driving or supply.position.distance_to(state.base_position) > state.radius() + .25
		)
	for enemy: Monster in monsters:
		enemy.keep_clear()


func explore() -> Trader:
	towns.explore()
	for obj: Node3D in tall_props:
		var offset := obj.position - state.position
		var uncovered := state.driving or obj.position.distance_to(state.base_position) > 8.6
		var height := 9.6 if obj.name.begins_with("cistern") else 4.1
		obj.visible = (
			uncovered and not (absf(offset.x) < 2.35 and offset.z > 0 and offset.z < height)
		)
	var nearby: Trader
	for trader: Trader in traders:
		if trader.discover(state):
			if game.is_node_ready():
				game.sound("pickup")
			game.hud.notice("Found the " + Trader.NAMES[trader.kind] + "   •   Added to map")
			state.save()
		if trader.nearby(state):
			nearby = trader
	return nearby


func waypoint() -> Vector3:
	if state.atlas.pin != -1:
		return state.atlas.destination(state.position)
	return radio_waypoint()


func radio_waypoint() -> Vector3:
	var radio := state.radio
	var kind := radio.tracked
	if kind < 0:
		return Vector3.INF
	if radio.ready(kind, state.inventory[State.CELL]):
		return Vector3.INF if traders[kind].hidden else traders[kind].position
	if kind == Radio.SCRAPPER:
		return Vector3.INF if state.driving else state.base_position + Vector3(-4.86, 0, -.45)
	var nearest := Vector3.INF
	var source := Gear.CACHE if kind == Radio.OUTFITTER else 1
	for drop: Gear.Drop in state.drops:
		if drop.source != source or drop.count == 0:
			continue
		if not state.driving and not drop.uncovered(state.base_position):
			continue
		if state.position.distance_to(drop.location) < state.position.distance_to(nearest):
			nearest = drop.location
	if not nearest.is_finite() and kind == Radio.MEDIC:
		for enemy: Monster in monsters:
			if (
				enemy.kind == 1
				and state.position.distance_to(enemy.position) < state.position.distance_to(nearest)
			):
				nearest = enemy.position
	return nearest


func signal_hint() -> String:
	for trader: Trader in traders:
		if trader.hidden and trader.position.distance_to(state.position) < 11:
			return "Weak radio signal   •   Search nearby for a trader"
	for node: Supply in supplies:
		if node.visible and node.position.distance_to(state.position) < Gear.REACH[state.equipped]:
			return "[LMB]   Gather " + State.ITEMS[RESOURCES[node.kind]].to_lower()
	return ""
