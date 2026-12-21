extends Node3D

const Hands := preload("res://scripts/hands.gd")
const Atmosphere := preload("res://scripts/atmosphere.gd")
const Atlas := preload("res://scripts/atlas.gd")
const Radio := preload("res://scripts/radio.gd")
const Save := preload("res://scripts/save_system.gd")
const Hero := preload("res://scripts/player.gd")
const Hud := preload("res://scripts/hud.gd")
const World := preload("res://scripts/wasteland.gd")
const Base := preload("res://scripts/base.gd")
const Caravan := preload("res://scripts/caravan.gd")
const Loot := preload("res://scripts/loot_field.gd")
const Combat := preload("res://scripts/combat.gd")
const Trader := preload("res://scripts/field_trader.gd")
const Menus := preload("res://scripts/survival_ui.gd")

var state := Save.new()
var player := Hero.new()
var hud := Hud.new()
var hands := Hands.new()
var atmosphere := Atmosphere.new()
var camera := Camera3D.new()
var sun := DirectionalLight3D.new()
var camp := Base.new()
var caravan := Caravan.new()
var field := World.new()
var loot := Loot.new()
var combat := Combat.new()
var menus: Menus
var trader: Trader
var obstacles: Array[Rect2] = []
var assets: Dictionary = {}
var quitting: bool = false
var autosave: float = 0
var vital_clock: float = 0
var near: String = ""


func model(parent: Node3D, asset: String, pos: Vector3, factor: float = 1) -> Node3D:
	if not assets.has(asset):
		assets[asset] = load("res://assets/models/" + asset + ".glb")
	var obj: Node3D = assets[asset].instantiate()
	parent.add_child(obj)
	var range_limit := 0.0
	if asset in ["dust_patch", "herb_cluster", "timber", "salvage", "provisions", "satchel"]:
		range_limit = 50
	elif (
		asset in ["barrels", "wreck", "barrier", "shell", "snag", "pine_blue", "pole", "streetlamp"]
	):
		range_limit = 115
	if range_limit > 0:
		for mesh: MeshInstance3D in obj.find_children("*", "MeshInstance3D", true, false):
			mesh.visibility_range_end = range_limit
			mesh.visibility_range_end_margin = 5
	obj.position = pos
	obj.scale *= factor
	return obj


func tag(parent: Node3D, value: String, height: float) -> Label3D:
	var l := Label3D.new()
	parent.add_child(l)
	l.text = value
	l.position.y = height
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = false
	l.visibility_range_end = 10
	l.visibility_range_end_margin = 2
	l.render_priority = 4
	l.modulate = Hud.CREAM
	l.outline_modulate = Hud.INK
	l.outline_size = 12
	l.font_size = 42
	l.fixed_size = true
	l.pixel_size = .00066
	l.visibility_range_begin = 1.75
	return l


func sound(effect: String, level: float = -6) -> void:
	var stream := AudioStreamPlayer.new()
	add_child(stream)
	stream.stream = load("res://assets/audio/" + effect + ".wav")
	stream.volume_db = level
	stream.finished.connect(stream.queue_free)
	stream.play()


func _ready() -> void:
	get_tree().auto_accept_quit = false
	get_window().close_requested.connect(quit_game)
	state.restore()
	for child: Node in [
		camera, sun, field, camp, combat, player, caravan, loot, atmosphere, hands, hud
	]:
		add_child(child)
	camera.projection = Camera3D.PROJECTION_PERSPECTIVE
	camera.fov = 72
	camera.near = .045
	camera.far = 410
	atmosphere.set_up(self)
	player.position = state.position
	player.rotation.y = state.look.x
	player.pitch = state.look.y
	field.build(self)
	loot.set_up(self)
	camp.set_up(self)
	combat.set_up(self)
	caravan.set_up(self)
	menus = Menus.new(self)
	hands.set_up(self)
	hud.layer = 2
	hud.window.visibility_changed.connect(cursor_mode)
	cursor_mode()
	get_window().focus_exited.connect(lost_focus)
	refresh_base()
	light(player, Color("ffd5a3"), 3.4)
	view()
	interactions()
	hud.refresh(state, player.haste)
	if not state.writable:
		hud.notice("Save could not be read or backed up. Autosave disabled.")


func refresh_base() -> void:
	camp.refresh()
	field.place_base()
	player.visible = not state.driving
	player.position = state.position
	caravan.body.hide()
	caravan.exhaust.emitting = false
	if state.driving:
		player.pitch = clampf(player.pitch, -.34, .34)
		state.look.y = player.pitch
	hands.pose(0)
	obstacles = field.obstacles.duplicate()
	obstacles.append_array(camp.blocked())


func cursor_mode() -> void:
	combat.release_buttons()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if hud.window.visible else Input.MOUSE_MODE_CAPTURED


func lost_focus() -> void:
	if not quitting and not hud.window.visible and DisplayServer.get_name() != "headless":
		menus.open("Survival guide")


func _input(event: InputEvent) -> void:
	if not is_node_ready() or hud.window.visible or quitting:
		return
	if event is InputEventMouseMotion:
		player.look(event.relative, state.driving)
		state.look = Vector2(player.rotation.y, player.pitch)
		view()


func view() -> void:
	var shake := combat.shake * .13
	var shift := Vector3(randf_range(-shake, shake), randf_range(-shake, shake), 0)
	var bob := sin(player.gait * 2) * .029 * player.walking
	var dash := sin(player.roll * PI / .29)
	var height := 2.37 if state.driving else Hero.EYE + bob - dash * .19
	camera.position = state.position + shift + Vector3.UP * height
	camera.rotation = Vector3(player.pitch, player.rotation.y + PI, 0)
	camera.fov = 72 + dash * 4
	atmosphere.illuminate(state.clock)


func light(parent: Node3D, color: Color, radius: float) -> void:
	var lamp := OmniLight3D.new()
	parent.add_child(lamp)
	lamp.position.y = 1.35
	lamp.light_color = color
	lamp.omni_range = radius
	lamp.light_energy = .72 if parent == player else 1.21


func _physics_process(delta: float) -> void:
	if hud.window.visible or quitting:
		return
	if player.step_distance > 1.94:
		player.step_distance = 0
		sound("step", -24)
	combat.shake = maxf(0, combat.shake - 2 * delta)
	if combat.freeze > 0:
		combat.freeze -= delta
		view()
		return
	if state.driving:
		caravan.drive(delta, player.local_input(), Input.is_key_pressed(KEY_SPACE), field.blockers)
		survive(delta)
		for enemy: World.Monster in field.monsters:
			enemy.tick(delta, field.obstacles)
		view()
		update_ui(delta)
		return
	var was_safe := state.safe()
	if player.move(
		delta,
		obstacles,
		Radio.SPRINGS in state.radio.learned,
		state.atlas.equipped == Atlas.DRY_WELLS,
		field.monsters
	):
		combat.dodge(state.position)
	state.position = player.position
	if state.safe() and not was_safe:
		var count := state.unload()
		hud.notice("Home safe   •   Stored %d materials" % count)
		if count > 0:
			sound("pickup")
		state.save()
	survive(delta)
	view()
	camp.tick()
	combat.tick(delta)
	if state.hp <= 0:
		rescue()
	update_ui(delta)


func update_ui(delta: float) -> void:
	hands.pose(delta)
	interactions()
	hud.refresh(state, player.haste)
	autosave += delta
	if autosave >= 10:
		autosave = 0
		state.save()


func survive(delta: float) -> void:
	state.clock += delta
	if state.clock >= Save.DAY_SECONDS:
		sunrise()
	if state.driving:
		return
	if not state.safe():
		var hunger := .65 if state.night() else .45
		if Radio.TRAIL_COOK in state.radio.learned:
			hunger *= .7
		state.food = maxf(0, state.food - delta * hunger)
	vital_clock += delta
	if vital_clock >= 1:
		vital_clock = 0
		if state.safe():
			state.hp = mini(100, state.hp + 4)
		elif state.food <= 0:
			state.hp -= 4


func sunrise() -> void:
	state.dawn()
	field.repopulate()
	loot.populate()
	trader = null
	state.save()
	hud.notice("Dawn   •   Fresh salvage and new trader signals")


func rest() -> void:
	if not state.safe():
		return
	hud.window.hide()
	state.hp = 100
	sunrise()


func rescue() -> void:
	var lost := state.rescue()
	player.position = state.position
	player.roll = 0
	player.haste = 0
	player.invincible = 0
	player.attack = 0
	player.stamina = 100
	combat.reset()
	for enemy: World.Monster in field.monsters:
		enemy.retreat()
	state.save()
	hud.notice("Rescued at base   •   Lost %d materials" % lost)
	view()


func toggle_caravan() -> void:
	if state.driving:
		var issue := caravan.parking_issue()
		if issue != "":
			hud.notice(issue)
			return
		state.deploy()
		hud.notice("Base deployed   •   Beacons online")
	else:
		if not state.motor_ready():
			hud.notice("Install the drivetrain at Base upgrades")
			return
		if not state.pack_base():
			hud.notice("Return to your base to start driving")
			return
		# A movement action must never carry across packing or deployment.
		player.roll = 0
		player.attack = 0
		player.invincible = 0
		combat.reset()
		hud.notice("Base packed   •   Find a clear spot along the highway")
	caravan.refresh()
	refresh_base()
	sound("upgrade")
	state.save()
	view()
	update_ui(0)


func interactions() -> void:
	trader = field.explore()
	loot.find_nearby()
	menus.journal.update_tracker()
	near = camp.nearest() if state.safe() else ""
	if state.driving:
		var issue := caravan.parking_issue()
		hud.prompt.text = issue if issue != "" else "[F]   Park and deploy base"
	elif loot.nearest:
		hud.prompt.text = loot.prompt()
	elif field.towns.nearby:
		hud.prompt.text = field.towns.prompt()
	elif trader:
		var ready := menus.journal.ready(trader.kind) and not state.radio.learned[trader.kind]
		var action := "Report to " if ready else "Trade with "
		hud.prompt.text = (
			"[E]   " + action + Radio.CREW[trader.kind] + "   /   " + Trader.NAMES[trader.kind]
		)
	elif near != "":
		hud.prompt.text = "[E]   " + near
	elif state.safe():
		hud.prompt.text = (
			"[F]   Pack up and drive"
			if state.motor_ready()
			else "Walk beyond the beacons to scavenge"
		)
	elif state.food < 20:
		hud.prompt.text = "Low food   •   [3] Eat or return home"
	elif state.cargo.size() >= state.capacity():
		hud.prompt.text = "Pack full   •   Return to the beacons"
	else:
		hud.prompt.text = field.signal_hint()


func call_courier() -> void:
	if state.radio.allies() < 3:
		hud.notice("Help all three traders to unlock the courier   [J]")
		return
	var count := state.dispatch()
	if count == 0:
		hud.notice(
			(
				"Courier returns at dawn"
				if state.radio.dispatched
				else "Carry materials outside the base first"
			)
		)
		return
	state.save()
	hud.notice("Courier picked up %d materials   •   Stored at base" % count)
	sound("loot")
	var drone := model(self, "courier", state.position + Vector3(5, 6, 0))
	var parcel := model(drone, "satchel", Vector3.DOWN * .58)
	parcel.hide()
	var tween := drone.create_tween()
	(
		tween
		. tween_property(drone, "position", state.position + Vector3.UP * 2.3, .57)
		. set_trans(Tween.TRANS_QUAD)
		. set_ease(Tween.EASE_OUT)
	)
	tween.tween_callback(parcel.show)
	(
		tween
		. tween_property(drone, "position", state.base_position + Vector3.UP * 7, 1.5)
		. set_trans(Tween.TRANS_QUAD)
		. set_ease(Tween.EASE_IN)
	)
	tween.tween_callback(drone.queue_free)


func consume(item: int) -> void:
	if state.inventory[item] < 1:
		hud.notice("No " + Save.ITEMS[item].to_lower() + " left")
		return
	match item:
		Save.MEDKIT:
			if state.hp >= 100:
				return
			state.hp = mini(100, state.hp + (65 if Radio.TRIAGE in state.radio.learned else 45))
		Save.STIM:
			if player.haste > 0:
				return
			player.haste = 14
		Save.FOOD:
			if state.food >= 100:
				return
			state.food = minf(100, state.food + 35 + 10 * state.levels[2])
		_:
			return
	state.inventory[item] -= 1
	sound("pickup")
	state.save()


func _unhandled_key_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo() or quitting:
		return
	if event.keycode in [KEY_ESCAPE, KEY_B, KEY_M, KEY_J]:
		if hud.window.visible:
			hud.window.hide()
		else:
			menus.open(
				{
					KEY_J: "Radio jobs",
					KEY_B: "Inventory",
					KEY_M: "Field map",
					KEY_ESCAPE: "Survival guide"
				}[event.keycode]
			)
		return
	if hud.window.visible:
		return
	if event.keycode == KEY_F:
		toggle_caravan()
		return
	if state.driving:
		return
	match event.keycode:
		KEY_R:
			call_courier()
		KEY_Q:
			loot.cycle()
		KEY_E:
			if loot.nearest:
				loot.take(loot.nearest)
			elif field.towns.nearby:
				field.towns.search()
			elif trader:
				menus.trade(trader)
			elif near != "":
				menus.open(near)
		KEY_1:
			consume(Save.MEDKIT)
		KEY_2:
			consume(Save.STIM)
		KEY_3:
			consume(Save.FOOD)


func quit_game() -> void:
	if quitting:
		return
	quitting = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	state.save()
	var pending: Array[WeakRef] = []
	for audio: AudioStreamPlayer in find_children("*", "AudioStreamPlayer", true, false):
		if audio.has_stream_playback():
			pending.append(weakref(audio.get_stream_playback()))
		audio.stop()
		audio.queue_free()
	get_tree().paused = true
	# The mixer releases stopped sounds asynchronously. Bound the wait if the device stalls.
	var deadline := Time.get_ticks_msec() + 500
	for playback: WeakRef in pending:
		while playback.get_ref() != null and Time.get_ticks_msec() < deadline:
			await get_tree().process_frame
	get_tree().quit()


func popup(pos: Vector3, value: String, color: Color) -> void:
	var at := Vector2(640, 424)
	var point := pos + Vector3.UP * 1.46
	if pos.distance_to(state.position) > 1 and not camera.is_position_behind(point):
		at = camera.unproject_position(point).clamp(Vector2(235, 238), Vector2(1045, 447))
		at.x += 33
	hud.popup(value, color, at)
