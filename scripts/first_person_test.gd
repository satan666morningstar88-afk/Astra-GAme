extends SceneTree

const Game := preload("res://scripts/main.gd")
const State := preload("res://scripts/save_system.gd")
var game: Game
var state: State
var passed := 0


func _initialize() -> void:
	if OS.get_environment("RELIC_TEST") != "1" or FileAccess.file_exists(State.PATH):
		printerr("Use RELIC_TEST=1 and a fresh XDG_DATA_HOME")
		quit(1)
		return
	change_scene_to_file("res://scenes/main.tscn")
	await scene_changed
	game = current_scene
	state = game.state
	game.set_physics_process(false)
	test_view()
	test_shield()
	test_harvest()
	test_spacing()
	if passed != 4:
		await game.quit_game()
		quit(1)
		return
	print(
		"PASS: first person, save, menus, cab, block, parry, bash, stamina and directed harvesting"
	)
	game.quit_game()


func test_view() -> void:
	assert(game.camera.projection == Camera3D.PROJECTION_PERSPECTIVE)
	assert(game.camera.position.distance_to(state.position + Vector3.UP * 1.66) < .08)
	var event := InputEventMouseMotion.new()
	event.relative = Vector2(641, 120)
	game._input(event)
	assert(game.player.basis.z.dot(Vector3.RIGHT) > .99)
	assert(-game.camera.basis.z.y < -.25)
	var angle := state.look
	game.menus.open("Inventory")
	game._input(event)
	assert(state.look == angle)
	game.hud.window.hide()
	event.relative = Vector2(0, -2000)
	game._input(event)
	assert(game.player.pitch < PI * .5)
	state.save()
	var copy := State.new()
	copy.restore()
	assert(copy.look.is_equal_approx(state.look))
	state.levels[State.MOTOR] = 1
	game.toggle_caravan()
	assert(game.hands.dashboard.visible and not game.hands.grip.visible)
	assert(game.camera.position.y > 2.0 and not game.caravan.body.visible)
	game.toggle_caravan()
	assert(not game.hands.dashboard.visible and game.hands.grip.visible)
	passed += 1


func test_spacing() -> void:
	var boar := game.field.monsters.back() as Game.World.Monster
	assert(boar.kind == boar.BOAR)
	boar.position = state.position + Vector3.RIGHT * 4
	boar.prepare(state.position)
	var hit := 0
	for i: int in 60:
		hit += boar.tick(1.0 / 60.0, game.field.obstacles)
	assert(hit == 32 and boar.position.distance_to(state.position) >= 1.84)
	var hero := game.player
	var start := hero.position
	hero.roll = .2
	hero.direction = Vector3.RIGHT
	hero.move(.016, game.obstacles, false, false, game.field.monsters)
	assert(hero.position == start)
	hero.direction = Vector3.LEFT
	hero.move(.016, game.obstacles, false, false, game.field.monsters)
	assert(hero.position.x < start.x)
	passed += 1


func test_harvest() -> void:
	var fight := game.combat
	fight.reset()
	var hero := game.player
	hero.position = Vector3(12, 0, 0)
	state.position = hero.position
	hero.pitch = -.27
	hero.rotation.y = PI / 2
	var node := game.field.supplies[0]
	node.position = hero.position + Vector3.RIGHT * 1.8
	var enemy := game.field.monsters[2]
	enemy.position = node.position
	enemy.hp = 31
	assert(fight.gather_hint().is_empty())
	fight.strike()
	assert(node.hp == 2 and enemy.hp == 21)
	enemy.position = hero.position + Vector3.LEFT * 2
	assert(fight.gather_hint().contains("timber"))
	fight.strike()
	assert(node.hp == 1)
	hero.rotation.y = 0
	assert(fight.gather_hint().is_empty())
	fight.strike()
	assert(node.hp == 1)
	passed += 1


func test_shield() -> void:
	var hero := game.player
	var fight := game.combat
	state.position = Vector3(12, 0, 0)
	hero.position = state.position
	hero.rotation.y = PI / 2
	hero.pitch = 0
	var enemy := game.field.monsters[2]
	enemy.position = state.position + Vector3.RIGHT * 2
	fight.guarding_requested = true
	fight.attack_input(.016)
	assert(hero.guarding and fight.parry > 0)
	fight.receive_hit(enemy, 27)
	assert(state.hp == 100 and enemy.stunned > 0 and fight.counter > 0)
	fight.lower_guard()
	fight.strike()
	assert(enemy.hp == 38 and fight.counter == 0)
	fight.reset()
	fight.guarding_requested = true
	fight.attack_input(.016)
	assert(hero.guarding and fight.parry == 0)
	fight.receive_hit(enemy, 27)
	assert(state.hp == 95 and hero.stamina < 80)
	enemy.position = state.position + Vector3.LEFT * 2
	fight.receive_hit(enemy, 27)
	assert(state.hp == 68)
	enemy.position = state.position + Vector3.RIGHT * 2
	fight.shield_bash()
	assert(enemy.hp == 31 and fight.bash_delay > 0)
	fight.shield_bash()
	assert(enemy.hp == 31)
	hero.stamina = 0
	fight.receive_hit(enemy, 27)
	assert(not hero.guarding and fight.guard_break > 0 and state.hp == 41)
	fight.reset()
	fight.heavy_delay = 0
	fight.begin_heavy()
	assert(fight.charge == 0)
	hero.move(2, game.obstacles, false, false, game.field.monsters)
	assert(hero.stamina >= 32)
	var before := hero.stamina
	fight.begin_heavy()
	assert(hero.stamina == before - 32 and fight.charge > 0)
	fight.dodge(hero.position)
	assert(fight.charge == 0)
	enemy.position = state.position - Vector3.RIGHT * 1.75
	assert(not fight.within(enemy, true))
	enemy.position = state.position + Vector3.RIGHT * 1.75
	hero.pitch = 1.3
	assert(not fight.within(enemy))
	passed += 1
