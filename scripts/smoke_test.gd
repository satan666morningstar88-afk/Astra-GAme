extends SceneTree

const Game := preload("res://scripts/main.gd")
const State := preload("res://scripts/save_system.gd")
var game: Game
var state: State
var completed: int = 0


func _initialize() -> void:
	if (
		OS.get_environment("RELIC_TEST") != "1"
		or FileAccess.file_exists(State.PATH)
		or FileAccess.file_exists(State.BACKUP)
	):
		printerr("Run with RELIC_TEST=1 and a fresh XDG_DATA_HOME")
		quit(1)
		return
	test_legacy_save()
	change_scene_to_file("res://scenes/main.tscn")
	await scene_changed
	game = current_scene
	state = game.state
	game.set_physics_process(false)
	test_base_boundary()
	test_traders()
	test_material_upgrades()
	test_survival()
	test_save_and_day_cycle()
	test_drive_and_redeploy()
	game.sound("coin_sell")
	await process_frame
	if completed != 7:
		quit(1)
		return
	print(
		"PASS: safe zone, salvage, trading, upgrades, survival, day-night cycle, migration and relocation"
	)
	if "--window-close" in OS.get_cmdline_user_args():
		root.close_requested.emit()
	else:
		game.quit_game()


func test_legacy_save() -> void:
	var old := JSON.stringify(
		{
			"version": 1,
			"gold": 27,
			"day": 4,
			"evening": true,
			"inventory": [3, 1, 1, 2, 0, 1, 1],
			"levels": [0, 2, 0, 1],
			"stock": [3, -1, 5]
		}
	)
	var file := FileAccess.open(State.PATH, FileAccess.WRITE)
	file.store_string(old)
	file.close()
	var migrated := State.new()
	migrated.restore()
	assert(migrated.inventory == [3, 1, 1, 3, 0, 2, 1, 0, 2])
	assert(migrated.gold == 27 and migrated.night())
	assert(migrated.levels == [0, 2, 0, 1, 0])
	migrated.save()
	assert(not JSON.parse_string(FileAccess.get_file_as_string(State.PATH)).has("day"))
	migrated.restore()
	assert(migrated.inventory[State.MEDKIT] == 3 and migrated.inventory[State.BLADE] == 2)
	assert(FileAccess.get_file_as_string(State.BACKUP) == old)
	DirAccess.remove_absolute(State.PATH)
	completed += 1


func move_to(pos: Vector3) -> void:
	game.combat.freeze = 0
	game.player.position = pos
	game._physics_process(.016)


func test_base_boundary() -> void:
	var field := game.field
	var source := field.supplies[0]
	var enemy := field.monsters[0]
	assert(state.safe() and field.monsters.size() > 20)
	move_to(Vector3(8.1, 0, 0))
	assert(not state.safe() and field == game.field and game.camp.visible)
	move_to(source.position + Vector3.FORWARD)
	game.player.rotation.y = 0
	game.combat.strike()
	game.combat.strike()
	assert(state.cargo.count(State.WOOD) == 3 and state.inventory[State.WOOD] == 0)
	var cash := state.gold
	move_to(enemy.position + Vector3.FORWARD)
	game.player.rotation.y = 0
	game.combat.strike()
	game.combat.strike()
	assert(state.gold > cash and state.cargo.count(State.CORE) == 1)
	var threat := field.monsters[0]
	threat.position = Vector3(8.1, 0, 0)
	threat.target = Vector3(8.01, 0, 0)
	threat.windup = .005
	move_to(Vector3(7.99, 0, 0))
	assert(state.safe() and state.hp == 100 and threat.windup == 0)
	assert(threat.position.length() >= state.radius() and not threat.warning.visible)
	assert(
		(
			state.inventory[State.WOOD] == 3
			and state.inventory[State.CORE] == 1
			and state.cargo.is_empty()
		)
	)
	completed += 1


func test_traders() -> void:
	var medic := game.field.traders[1]
	assert(medic.hidden and not medic.survivor.visible)
	assert(not medic.exchange(state, 0))
	move_to(medic.position + Vector3.RIGHT * 6)
	assert(medic.hidden and game.field.signal_hint() != "")
	move_to(medic.position + Vector3.RIGHT)
	assert(game.trader == medic and not medic.hidden and state.contacts.has(1))
	state.gold = 10
	assert(medic.exchange(state, 0))
	assert(state.gold == 0 and state.inventory[State.MEDKIT] == 2)
	assert(not medic.exchange(state, 0))
	state.receive(State.CORE, 1)
	assert(medic.exchange(state, 3) and state.gold == 13 and state.cargo.is_empty())
	var outfitter := game.field.traders[0]
	move_to(outfitter.position)
	assert(not medic.exchange(state, 1))
	assert(outfitter.exchange(state, 1) and state.gold == 2 and state.cargo.count(State.WOOD) == 3)
	state.gold = 50
	state.receive(State.SCRAP, 20)
	assert(not outfitter.exchange(state, 1) and state.gold == 50 and state.cargo.size() == 12)
	move_to(State.HOME)
	assert(state.inventory[State.SCRAP] == 10)
	assert(state.craft(State.BLADE))
	var scrapper := game.field.traders[2]
	move_to(scrapper.position)
	assert(scrapper.exchange(state, 2) and state.gold == 68 and state.inventory[State.BLADE] == 0)
	move_to(State.HOME)
	completed += 1


func test_material_upgrades() -> void:
	state.gold = 50000
	assert(not state.upgrade(2))
	assert(state.inventory[State.WOOD] == 6 and state.inventory[State.SCRAP] == 7)
	state.gold = 0
	game.menus.build(0)
	assert(
		(
			state.capacity() == 18
			and state.inventory[State.WOOD] == 2
			and state.inventory[State.SCRAP] == 5
		)
	)
	assert(game.camp.attachments[0].visible)
	assert(state.upgrade(1))
	state.receive(State.WOOD, 30)
	state.receive(State.HERB, 12)
	state.receive(State.SCRAP, 40)
	state.receive(State.CORE, 10)
	assert(state.upgrade(2))
	for tier: int in 3:
		assert(state.upgrade(3))
	assert(not state.upgrade(3) and state.gold == 0)
	game.refresh_base()
	game.hud.window.hide()
	move_to(Vector3(10.99, 0, 0))
	assert(state.safe() and state.radius() == 11)
	assert(state.craft(State.STIM))
	for item: int in [State.CELL, State.FOOD, State.MEDKIT]:
		assert(state.craft(item))
	move_to(Vector3(11.1, 0, 0))
	assert(not state.safe() and not state.craft(State.MEDKIT))
	completed += 1


func test_survival() -> void:
	state.clock = 119.9
	state.food = 0
	game.survive(1)
	assert(state.night() and state.hp == 96 and not state.safe())
	game.consume(State.FOOD)
	assert(state.food == 45)
	game.consume(State.MEDKIT)
	assert(state.hp == 100)
	game.consume(State.STIM)
	assert(game.player.haste > 0)
	state.cargo.assign([State.SCRAP, State.HERB, State.WOOD, State.WOOD, State.CORE])
	var before := state.inventory[State.SCRAP]
	state.hp = 1
	var enemy := game.field.monsters[0]
	enemy.target = game.player.position
	enemy.windup = .001
	game._physics_process(.016)
	assert(state.safe() and state.hp == 60 and state.cargo.is_empty())
	assert(state.inventory[State.SCRAP] == before + 1)
	var full := state.food
	game.survive(1)
	assert(state.food == full and state.hp == 64)
	completed += 1


func test_save_and_day_cycle() -> void:
	move_to(Vector3(15, 0, 1))
	state.receive(State.WOOD, 2)
	state.save()
	var copy := State.new()
	copy.restore()
	assert(copy.position == state.position and copy.inventory == state.inventory)
	assert(copy.contacts.has(1) and copy.slain.has(0) and copy.scavenged.has(0))
	assert(
		copy.cargo == [State.WOOD, State.WOOD] and copy.levels == state.levels and copy.gold == 0
	)
	var prev := game.field.traders[1].position
	state.clock = State.DAY_SECONDS - .05
	game.survive(.1)
	assert(state.time_label() == "06:00" and not state.night() and not state.safe())
	assert(state.cargo.size() == 2 and state.contacts.is_empty() and state.scavenged.is_empty())
	assert(
		(
			game.field.traders[1].position != prev
			and game.field.monsters.size() == game.field.nests.size()
		)
	)
	move_to(State.HOME)
	game.rest()
	assert(state.time_label() == "06:00" and state.hp == 100)
	completed += 1


func test_drive_and_redeploy() -> void:
	game.toggle_caravan()
	assert(not state.driving and not game.caravan.visible)
	state.inventory[State.SCRAP] = 6
	state.inventory[State.WOOD] = 4
	state.inventory[State.CORE] = 1
	assert(not state.upgrade(State.MOTOR))
	state.receive(State.CORE, 1)
	game.menus.build(State.MOTOR)
	game.hud.window.hide()
	assert(state.motor_ready() and state.gold == 0)
	assert(
		(
			state.inventory[State.SCRAP] == 0
			and state.inventory[State.WOOD] == 0
			and state.inventory[State.CORE] == 0
		)
	)
	assert(not state.upgrade(State.MOTOR))
	game.toggle_caravan()
	assert(state.driving and not game.camp.visible and not state.safe())
	var rig := game.caravan
	assert(not game.player.visible)
	for frame: int in 120:
		rig.drive(1.0 / 60, Vector3.LEFT, false, game.field.blockers)
	for frame: int in 30:
		rig.drive(1.0 / 60, Vector3.ZERO, true, game.field.blockers)
	assert(rig.engine.playing)
	var location := rig.position
	assert(location.x < -16 and rig.velocity.is_zero_approx())
	assert(rig.parking_issue() == "")
	state.save()
	var saved := State.new()
	saved.restore()
	assert(saved.driving and saved.motor_ready() and saved.position.is_equal_approx(location))
	var intruder := game.field.monsters[0]
	intruder.position = location
	game.toggle_caravan()
	assert(state.safe() and not state.driving and game.player.visible)
	assert(game.camp.position == location and state.base_position == location)
	assert(intruder.position.distance_to(location) > state.radius())
	assert(not rig.engine.playing)
	saved.restore()
	assert(not saved.driving and saved.base_position.is_equal_approx(location))
	assert(saved.inventory == state.inventory)
	move_to(location + Vector3(-3.1, 0, 1))
	assert(game.near == "Workbench")
	move_to(Vector3.ZERO)
	assert(not state.safe())
	game.toggle_caravan()
	assert(not state.driving)
	state.hp = 0
	game._physics_process(.016)
	assert(state.safe() and game.player.position == location + State.HOME)
	game.toggle_caravan()
	rig.position = game.field.traders[0].position
	state.position = rig.position
	game.toggle_caravan()
	assert(state.driving and rig.parking_issue() != "")
	completed += 1
