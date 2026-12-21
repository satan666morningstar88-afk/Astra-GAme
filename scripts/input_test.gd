extends SceneTree

const Gear := preload("res://scripts/gear.gd")
const State := preload("res://scripts/save_system.gd")
const Game := preload("res://scripts/main.gd")
var game: Game


func key(code: int, value: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = value
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func click(button: MouseButton, value: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = button
	event.position = Vector2(940, 380)
	event.pressed = value
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _initialize() -> void:
	if OS.get_environment("RELIC_TEST") != "1" or FileAccess.file_exists(State.PATH):
		printerr("Use RELIC_TEST=1 and a fresh XDG_DATA_HOME")
		quit(1)
		return
	change_scene_to_file("res://scenes/main.tscn")
	await scene_changed
	game = current_scene
	await process_frame
	key(KEY_J, true)
	key(KEY_J, false)
	await process_frame
	assert(game.hud.window.visible)
	key(KEY_ESCAPE, true)
	key(KEY_ESCAPE, false)
	await process_frame
	assert(not game.hud.window.visible)
	key(KEY_D, true)
	for i: int in 127:
		await physics_frame
	key(KEY_D, false)
	await physics_frame
	assert(game.state.position.x > 10.0 and not game.state.safe())
	click(MOUSE_BUTTON_RIGHT, true)
	await physics_frame
	await physics_frame
	assert(game.player.guarding)
	click(MOUSE_BUTTON_RIGHT, false)
	key(KEY_SHIFT, true)
	click(MOUSE_BUTTON_LEFT, true)
	click(MOUSE_BUTTON_LEFT, false)
	key(KEY_SHIFT, false)
	for i: int in 4:
		await physics_frame
	assert(game.combat.charge > 0)
	for i: int in 20:
		await physics_frame
	assert(game.combat.heavy_delay > 0)
	key(KEY_SPACE, true)
	for i: int in 3:
		await physics_frame
	assert(game.player.roll > 0 and game.player.invincible > 0)
	key(KEY_SPACE, false)
	for i: int in 23:
		await physics_frame
	click(MOUSE_BUTTON_LEFT, true)
	for i: int in 4:
		await physics_frame
	click(MOUSE_BUTTON_LEFT, false)
	assert(game.player.attack > 0 and game.combat.backswing > 0)
	for i: int in 45:
		await physics_frame
	game.player.position = game.state.drops[0].location + Vector3.LEFT
	for i: int in 3:
		await physics_frame
	assert(game.loot.nearest and game.loot.nearest.weapon == Gear.PIKE)
	key(KEY_E, true)
	key(KEY_E, false)
	key(KEY_Q, true)
	key(KEY_Q, false)
	await process_frame
	assert(game.state.equipped == Gear.PIKE and game.state.radio.codes == 1)
	key(KEY_M, true)
	key(KEY_M, false)
	await process_frame
	assert(game.hud.window.visible)
	print("PASS: keyboard, movement, guard, heavy swing, dodge, looting, quick swap and map")
	game.quit_game()
