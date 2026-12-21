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
	if passed != 1:
		await game.quit_game()
		quit(1)
		return
	print("PASS: perspective, mouse look, menu focus, save and cab view")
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
