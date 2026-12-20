extends SceneTree

const Game := preload("res://scripts/main.gd")
const Atlas := preload("res://scripts/atlas.gd")
const Chart := preload("res://scripts/field_map.gd")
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
	game.set_physics_process(false)
	state = game.state
	test_region()
	test_search()
	if passed != 2:
		await game.quit_game()
		quit(1)
		return
	print("PASS: expanded region, town routes, collision, vaults, relics and saved progress")
	game.quit_game()


func test_region() -> void:
	assert(State.LIMIT.x >= 96 and State.LIMIT.z >= 80, "Region still has the old boundaries")
	var towns := game.field.towns
	assert(towns.buildings.size() == 12)
	for i: int in 4:
		var guard := game.field.monsters[game.field.monsters.size() - 16 + i * 4]
		assert(guard.kind == 3 + i)
		game.loot.scatter(guard.kind, guard.position, false)
	state.save()
	var restored := State.new()
	restored.restore()
	assert(restored.drops.size() == 8)
	game.sunrise()
	for center: Vector3 in Atlas.CENTERS:
		var dir := center.normalized()
		for i: int in range(1, int(center.length()) + 1):
			var point := dir * i
			for rect: Rect2 in game.field.blockers:
				assert(
					not rect.has_point(Vector2(point.x, point.z)), "Blocked highway at %s" % point
				)
		game.caravan.position = center
		assert(game.caravan.parking_issue() != "")
	for b: Node3D in towns.buildings:
		var p := b.position
		warp(p + Vector3.BACK * 7.3)
		assert(b.cover.visible)
		for step: int in range(-9, 30):
			var at := p + Vector3.BACK * step * .25
			for rect: Rect2 in game.field.obstacles:
				assert(not rect.has_point(Vector2(at.x, at.z)), "Blocked entrance at %s" % at)
		warp(p)
		assert(not b.cover.visible and b.interior.visible)
		assert(towns.clear_line(p, p + Vector3.BACK * 6))
		assert(not towns.clear_line(p, p + Vector3.FORWARD * 7))
		assert(not towns.clear_line(p, p + Vector3.RIGHT * 7))
		assert(not towns.clear_line(p + Vector3(2, 0, 4), p + Vector3(2, 0, 6)))
		warp(p + Vector3.FORWARD * 5.6)
		assert(towns.nearby == null and not b.cover.visible)
	state.levels[State.MOTOR] = 1
	state.base_position = Vector3(68, 0, 41)
	warp(state.base_position + State.HOME)
	state.save()
	var copy := State.new()
	copy.restore()
	assert(copy.safe() and copy.base_position == state.base_position)
	state.base_position = Vector3.ZERO
	passed += 1


func warp(point: Vector3) -> void:
	state.position = point
	game.player.position = point
	game.update_ui(0)


func test_search() -> void:
	var towns := game.field.towns
	var atlas := state.atlas
	game.menus.open("Field map")
	var chart := game.hud.rows.get_child(1) as Chart
	assert(chart.get_child_count() == 4)
	game.hud.window.hide()
	for town: int in Atlas.NAMES.size():
		var pin := chart.get_child(town) as Button
		pin.pressed.emit()
		assert(atlas.pin == town and game.field.waypoint().is_finite())
		var vault := Atlas.site(town, Atlas.VAULT) + Atlas.BOX
		warp(vault)
		var gold := state.gold
		towns.search()
		assert(state.gold == gold and not atlas.connected(town, Atlas.VAULT))
		for room: int in 2:
			warp(Atlas.site(town, room) + Atlas.BOX)
			assert(towns.nearby and not towns.nearby.cover.visible)
			towns.search()
			towns.search()
			assert(state.gold == gold + 6 * (room + 1))
			assert(atlas.fuses(town) == room + 1 and atlas.empty(town, room))
			var saved := State.new()
			saved.restore()
			assert(
				(
					saved.atlas.data() == atlas.data()
					and saved.position.is_equal_approx(state.position)
				)
			)
			if room == 0:
				game.sunrise()
				assert(not atlas.empty(town, room) and atlas.fuses(town) == 1)
		warp(vault)
		assert(game.field.waypoint() == vault)
		towns.search()
		towns.search()
		assert(atlas.connected(town, Atlas.VAULT) and atlas.pin == -1 and state.gold == gold + 37)
		assert(atlas.equipped == 0)
	for town: int in Atlas.NAMES.size():
		game.menus.wear(town)
		var saved := State.new()
		saved.restore()
		assert(saved.atlas.equipped == town)
	game.hud.window.hide()
	game.sunrise()
	assert(atlas.searched == 0 and atlas.wired == 4095)
	warp(State.HOME)
	passed += 1
