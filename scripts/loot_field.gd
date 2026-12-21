extends Node3D

const Radio := preload("res://scripts/radio.gd")
const Gear := preload("res://scripts/gear.gd")
const State := preload("res://scripts/save_system.gd")
const SITES := [
	Vector3(26, 0, 1.4), Vector3(-27, 0, -1.4), Vector3(1.4, 0, -28), Vector3(-1.4, 0, 28)
]
const SUPPLIES := [
	[State.FOOD, State.FOOD, State.STIM],
	[State.MEDKIT, State.STIM, State.MEDKIT],
	[State.BLADE, State.FOOD, State.CELL],
	[State.BLADE, State.CELL],
	[State.STIM, State.CELL],
	[State.MEDKIT, State.FOOD],
	[State.BLADE, State.CELL],
]
const RANGE := 2.6
var game: Node
var state: State
var markers: Dictionary[Gear.Drop, Node3D] = {}
var nearest: Gear.Drop


func set_up(world: Node) -> void:
	game = world
	state = world.state
	populate()


func populate() -> void:
	for node: Node3D in markers.values():
		node.queue_free()
	markers.clear()
	nearest = null
	if state.restock:
		for i: int in SITES.size():
			var cache := Gear.Drop.new()
			cache.source = Gear.CACHE
			cache.location = SITES[i]
			cache.item = [State.MEDKIT, State.STIM, State.BLADE, State.FOOD].pick_random()
			cache.count = 2 if cache.item == State.FOOD else 1
			# The two highway boxes guarantee a different fighting style on a first trip.
			cache.weapon = [Gear.PIKE, Gear.MAUL, Gear.KNIFE, Gear.KNIFE][i]
			if i >= 2 and randf() < .25:
				cache.weapon = Gear.ARCLIGHT
			state.drops.append(cache)
		state.restock = false
		state.save()
	for drop: Gear.Drop in state.drops:
		display(drop)


func scatter(kind: int, pos: Vector3, overflow: bool) -> void:
	var drop := Gear.Drop.new()
	drop.location = pos
	drop.source = kind
	drop.core = overflow
	drop.item = SUPPLIES[kind].pick_random()
	drop.count = 1
	var roll := randf()
	if roll < (.09 if state.night() else .025) + (.09 if kind >= 3 else 0.0):
		drop.weapon = Gear.ARCLIGHT
	elif roll < .16 + mini(kind, 3) * .11 + (.12 if state.night() else 0.0):
		drop.weapon = Gear.PIKE if kind == 0 or (kind == 1 and randf() < .5) else Gear.MAUL
	state.drops.append(drop)
	display(drop)


func display(drop: Gear.Drop) -> void:
	var box := drop.source == Gear.CACHE
	var token := Node3D.new()
	add_child(token)
	token.position = drop.location
	markers[drop] = token
	game.model(token, "lockbox" if box else "satchel", Vector3.ZERO)
	var tier: int = Gear.TIER[drop.weapon]
	var title: String = Gear.QUALITY[tier] + (" cache" if box else " loot")
	var label: Label3D = game.tag(token, title, 1.85 if box else 1.45)
	label.font_size = 36
	label.modulate = Gear.COLORS[tier]
	var spark := MeshInstance3D.new()
	var gem := BoxMesh.new()
	gem.size = Vector3.ONE * .16
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = label.modulate
	gem.material = mat
	spark.mesh = gem
	token.add_child(spark)
	spark.rotation_degrees = Vector3(45, 0, 45)
	spark.position.y = label.position.y - .46
	var tween := spark.create_tween().set_loops()
	tween.tween_property(spark, "rotation:y", TAU, 2.0).from(0.0)


func find_nearby() -> void:
	nearest = null
	var best := RANGE
	for drop: Gear.Drop in state.drops:
		var token := markers[drop]
		var distance := drop.location.distance_to(state.position)
		token.visible = (
			(state.driving or drop.uncovered(state.base_position))
			and game.field.towns.clear_line(state.position, drop.location)
		)
		if not token.visible or state.driving or distance > best:
			continue
		if drop.count == 0 and not state.safe() and state.cargo.size() >= state.capacity():
			continue
		nearest = drop
		best = distance


func prompt() -> String:
	var line := PackedStringArray()
	if nearest.weapon:
		line.append(Gear.NAMES[nearest.weapon])
	if nearest.count:
		line.append("%d × %s" % [nearest.count, State.ITEMS[nearest.item]])
	if nearest.core:
		line.append("Core")
	return "[E]   Loot    •    " + "  +  ".join(line)


func take(drop: Gear.Drop) -> void:
	if (
		state.driving
		or not markers.has(drop)
		or not markers[drop].visible
		or not game.field.towns.clear_line(state.position, drop.location)
		or state.position.distance_to(drop.location) > RANGE
	):
		return
	var pieces := PackedStringArray()
	if drop.core and state.receive(State.CORE, 1) > 0:
		drop.core = false
		pieces.append("+1 core")
	var weapon := drop.weapon
	if weapon:
		if weapon in state.weapons:
			var gold := 25 if weapon == Gear.ARCLIGHT else 10
			state.gold += gold
			pieces.append("+%d G" % gold)
			game.hud.notice("Duplicate %s   •   +%d gold" % [Gear.NAMES[weapon], gold])
		else:
			state.weapons.append(weapon)
			game.hud.notice("Found %s   •   [Q] Switch   [B] Inspect" % Gear.NAMES[weapon])
			if drop.core:
				pieces.append(Gear.NAMES[weapon])
		drop.weapon = 0
	if drop.count:
		var radio := state.radio
		if drop.source == Gear.CACHE and radio.codes < Radio.REQUIRE[Radio.OUTFITTER]:
			radio.codes += 1
			pieces.append("Call sign %d/2" % radio.codes)
		elif drop.source == 1 and radio.samples < Radio.REQUIRE[Radio.MEDIC]:
			radio.samples += 1
			pieces.append("Sample %d/2" % radio.samples)
		var amount := state.receive(drop.item, drop.count)
		pieces.append("+%d %s" % [amount, State.ITEMS[drop.item]])
		drop.count -= amount
	if pieces.is_empty():
		return
	game.popup(drop.location, "   ".join(pieces), Gear.COLORS[Gear.TIER[weapon]])
	game.sound("loot" if weapon else "pickup")
	markers[drop].queue_free()
	markers.erase(drop)
	if drop.core or drop.count:
		display(drop)
		game.hud.notice("Pack full   •   Remaining loot stays here until dawn")
	else:
		state.drops.erase(drop)
	state.save()
	find_nearby()


func equip(weapon: int) -> void:
	if game.combat.charge > 0 or game.combat.swing > 0 or game.combat.backswing > 0:
		game.hud.notice("Finish the swing before switching")
		return
	if state.driving or weapon not in state.weapons or weapon == state.equipped:
		return
	state.equipped = weapon
	game.hands.pose(0)
	state.save()
	game.sound("craft")
	game.hud.notice(Gear.NAMES[weapon] + " equipped")


func cycle() -> void:
	if state.weapons.size() < 2:
		game.hud.notice("Find more weapons in caches or monster loot")
		return
	equip(state.weapons[(state.weapons.find(state.equipped) + 1) % state.weapons.size()])
