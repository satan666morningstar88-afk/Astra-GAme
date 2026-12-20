extends Node3D

const Atlas := preload("res://scripts/atlas.gd")
const State := preload("res://scripts/save_system.gd")


class Building:
	extends Node3D
	var town: int
	var room: int
	var kind: String
	var cover: Node3D
	var interior: Node3D
	var sign: Label3D
	var chest: Node3D
	var empty: Node3D
	var label: Label3D


var game: Node
var state: State
var atlas: Atlas
var buildings: Array[Building] = []
var solids: Array[Rect2] = []
var walls: Array[AABB] = []
var district := -1
var inside := -1
var nearby: Building


func build(world: Node) -> void:
	game = world
	state = game.state
	atlas = state.atlas
	for town: int in Atlas.CENTERS.size():
		for i: int in Atlas.ROOMS_PER_TOWN:
			make_building(town, i)
		var tower := Atlas.site(town, 3)
		world.field.prop("cistern_" + str(town), tower)
		for s: int in [-1, 1]:
			world.field.prop("barrels", tower + Vector3(s * 3.4, 0, -1.9))
			world.field.prop("barrier", tower + Vector3(s * 2.8, 0, 3.4))
			var lamp: Vector3 = Atlas.CENTERS[town] + Vector3(4.15 * s, 0, -4.18)
			world.field.prop("streetlamp", lamp)
		world.field.prop("wreck", tower + Vector3(0, 0, -4.32))
	refresh()


func make_building(town: int, index: int) -> void:
	var room := Building.new()
	add_child(room)
	buildings.append(room)
	room.town = town
	room.room = index
	room.position = Atlas.site(town, index)
	room.kind = Atlas.ROOMS[town][index]
	game.model(room, "shop_floor", Vector3.ZERO)
	room.interior = game.model(room, room.kind + "_room", Vector3.ZERO)
	room.cover = game.model(room, room.kind + "_cover", Vector3.ZERO)
	room.sign = game.tag(room.cover, "", 1.46)
	room.sign.position.z = 5.52
	room.sign.font_size = 36
	room.chest = game.model(
		room.interior,
		"vault_full" if index == Atlas.VAULT else "lockbox",
		Atlas.BOX + Vector3.UP * .12
	)
	room.empty = game.model(
		room.interior, "vault_empty", Atlas.BOX, 1.0 if index == Atlas.VAULT else .74
	)
	room.label = game.tag(room.chest, "", 1.9)
	game.light(room.interior, Atlas.COLORS[town], 5.7)
	var origin := Vector2(room.position.x, room.position.z)
	game.field.blockers.append(Rect2(origin - Vector2(6, 5), Vector2(12, 10)).grow(3.35))
	wall(origin, Rect2(-6, -5, 12, .32))
	for s: int in [-1, 1]:
		wall(origin, Rect2(5.84 * s - .16, -5, .32, 10))
		wall(origin, Rect2(3.73 * s - 2.27, 4.68, 4.54, .32))
		solids.append(Rect2(origin + Vector2(s * 4.72 - 1.19, -4.18), Vector2(2.38, 8.34)))


func wall(origin: Vector2, rect: Rect2) -> void:
	rect.position += origin
	solids.append(rect.grow(.32))
	walls.append(
		AABB(Vector3(rect.position.x, -1, rect.position.y), Vector3(rect.size.x, 5, rect.size.y))
	)


func clear_line(a: Vector3, b: Vector3) -> bool:
	if Atlas.district(a, 24) == -1 and Atlas.district(b, 24) == -1:
		return true
	for box: AABB in walls:
		if box.intersects_segment(a, b) != null:
			return false
	return true


func refresh() -> void:
	for building: Building in buildings:
		var town := building.town
		var room := building.room
		var empty := atlas.empty(town, room)
		var locked := room == Atlas.VAULT and atlas.fuses(town) < 2
		var title := (
			"Relic safe" if room == Atlas.VAULT and not atlas.connected(town, room) else "Supplies"
		)
		if locked:
			title = "Needs both fuses"
		elif not atlas.connected(town, room) and room != Atlas.VAULT:
			title = "Fuse & supplies"
		building.label.text = title
		building.chest.visible = not empty
		building.empty.visible = empty
		building.sign.text = "Searched" if empty else title
		building.sign.modulate = Color("babbb8") if empty else Atlas.COLORS[town]
		building.label.modulate = Atlas.COLORS[town]


func explore() -> void:
	nearby = null
	var pos := state.position
	district = Atlas.district(pos)
	inside = Atlas.building_at(pos)
	for building: Building in buildings:
		var delta := pos - building.position
		var near := absf(delta.x) < 22 and absf(delta.z) < 24
		building.visible = near
		if not near:
			continue
		var door := absf(delta.x) < 2.5 and delta.z > 4.5 and delta.z < 6.8 and not state.driving
		var behind := delta.z < -4.94 and delta.z > -12.6 and absf(delta.x) < 6.6
		var indoors := inside == Atlas.id(building.town, building.room)
		building.cover.visible = not (door or indoors or behind)
		building.interior.visible = not behind
		building.label.visible = door or indoors
		if indoors and not state.driving and delta.distance_to(Atlas.BOX) <= 2.4:
			nearby = building


func prompt() -> String:
	if not nearby:
		return ""
	var town := nearby.town
	var room := nearby.room
	if atlas.empty(town, room):
		return "Searched   •   Supplies return at dawn"
	if room == Atlas.VAULT:
		if atlas.fuses(town) < 2:
			return "Vault offline   •   Search both stores for fuses   %d / 2" % atlas.fuses(town)
		if not atlas.connected(town, room):
			return "[E]   Recover " + Atlas.RELICS[town]
		return "[E]   Salvage vault supplies"
	return "[E]   Search " + Atlas.TITLES[nearby.kind].to_lower()


func search() -> void:
	if state.driving or not nearby:
		return
	var town := nearby.town
	var room := nearby.room
	if atlas.empty(town, room) or (room == Atlas.VAULT and atlas.fuses(town) < 2):
		return
	if (
		state.position.distance_to(nearby.position + Atlas.BOX) > 2.4
		or Atlas.building_at(state.position) != Atlas.id(town, room)
	):
		return
	var first := not atlas.connected(town, room)
	var bit := 1 << Atlas.id(town, room)
	atlas.wired |= bit
	atlas.searched |= bit
	var supplies := {
		"garage": State.BLADE,
		"diner": State.FOOD,
		"mart": State.STIM,
		"clinic": State.MEDKIT,
		"vault": State.CELL
	}
	var item: int = supplies[nearby.kind]
	var count := 1 if item in [State.CELL, State.BLADE] else 2
	var gold := 25 if room == Atlas.VAULT else 6
	state.receive(item, count)
	state.gold += gold
	game.popup(
		nearby.position + Atlas.BOX,
		"+%d %s    +%d G" % [count, State.ITEMS[item], gold],
		Atlas.COLORS[town]
	)
	if room == Atlas.VAULT:
		if first:
			if atlas.equipped < 0:
				atlas.equipped = town
			var status := "equipped" if atlas.equipped == town else "recovered"
			game.hud.notice("%s %s   •   [B] Relics" % [Atlas.RELICS[town], status])
		if atlas.pin == town:
			atlas.pin = -1
	elif first:
		var message := "Fuse fitted   •   Find the second store"
		if atlas.fuses(town) == 2:
			message = "Both fuses fitted   •   Vault online"
		game.hud.notice(message)
		atlas.pin = town
	game.sound("upgrade" if room == Atlas.VAULT and first else "loot")
	refresh()
	state.save()
