extends SceneTree

const Game := preload("res://scripts/main.gd")
const Radio := preload("res://scripts/radio.gd")
const Gear := preload("res://scripts/gear.gd")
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
	test_loot()
	test_combat()
	test_allies()
	if passed != 3:
		await game.quit_game()
		quit(1)
		return
	print("PASS: loot, equipment, save consistency, combat, radio jobs and courier")
	game.quit_game()


func test_loot() -> void:
	assert(state.drops.size() == 4)
	for cache: Gear.Drop in state.drops:
		for rect: Rect2 in game.field.obstacles:
			assert(not rect.has_point(Vector2(cache.location.x, cache.location.z)))
	var loot := game.loot
	var east := state.drops[0]
	loot.take(east)
	assert(state.drops.size() == 4)
	state.position = east.location
	loot.find_nearby()
	assert(loot.nearest == east and east.weapon == Gear.PIKE)
	loot.take(east)
	loot.take(east)
	loot.cycle()
	assert(state.drops.size() == 3 and state.equipped == Gear.PIKE)
	state.receive(State.SCRAP, 50)
	loot.scatter(1, state.position, true)
	var bag := state.drops.back() as Gear.Drop
	var item := bag.item
	var before := state.inventory[item]
	loot.take(bag)
	loot.take(bag)
	assert(bag.core and bag.count == 0 and state.inventory[item] == before + 1)
	state.save()
	var copy := State.new()
	copy.restore()
	assert(copy.equipped == Gear.PIKE and copy.weapons == state.weapons)
	assert(copy.drops.size() == 4 and not copy.restock)
	for i: int in state.drops.size():
		assert(copy.drops[i].data() == state.drops[i].data())
	state.cargo.pop_back()
	loot.take(bag)
	assert(state.cargo.count(State.CORE) == 1 and bag not in state.drops)
	state.position = State.HOME
	state.unload()
	game.sunrise()
	assert(state.drops.size() == 4 and state.equipped == Gear.PIKE)
	passed += 1


func test_combat() -> void:
	var fight := game.combat
	var hound := game.field.monsters[0]
	var blight := game.field.monsters[1]
	var brute := game.field.monsters[2]
	var hero := game.player
	fight.begin_heavy()
	assert(fight.charge == 0)
	state.position = Vector3(12, 0, 0)
	hero.position = state.position
	hero.rotation.y = PI / 2
	brute.position = state.position + Vector3.RIGHT * 3.4
	assert(fight.within(brute))
	game.loot.equip(Gear.KNIFE)
	assert(not fight.within(brute))
	brute.position = state.position + Vector3.RIGHT * 2
	brute.tick(.016, game.field.obstacles)
	assert(brute.warning.visible and brute.target == brute.position)
	for i: int in 3:
		fight.strike()
	assert(brute.hp == 18 and brute.stunned > 0 and fight.chain == 0)
	assert(not brute.warning.visible and brute.windup == 0)
	fight.reset()
	fight.begin_heavy()
	assert(fight.charge > 0 and brute.hp == 18)
	fight.tick(.27)
	assert(brute not in game.field.monsters and fight.heavy_delay > 3)
	assert(state.slain.has(2) and state.drops.size() == 5)
	fight.reset()
	fight.begin_heavy()
	assert(fight.charge == 0)
	hound.position = state.position + Vector3.RIGHT * 3.9
	hound.prepare(state.position)
	fight.dodge(state.position)
	assert(fight.counter == 0)
	var total := 0
	for i: int in 40:
		total += hound.tick(.016, game.field.obstacles)
	assert(
		(
			total == 14
			and hound.position.distance_to(state.position) > 1
			and hound.position.distance_to(state.position) < 1.36
		)
	)
	blight.position = hero.position + Vector3.RIGHT * 5
	blight.tick(.016, game.field.obstacles)
	blight.tick(.73, game.field.obstacles)
	assert(blight.windup > 0 and blight.projectile.visible)
	fight.dodge(state.position)
	assert(fight.counter > 0 and fight.heavy_delay == 0)
	state.position += Vector3.LEFT * 4
	assert(blight.tick(.21, game.field.obstacles) == 0)
	state.position = hero.position
	hero.rotation.y = PI / 2
	fight.strike()
	assert(hound not in game.field.monsters and fight.counter == 0)
	assert(state.drops.size() == 6 and state.cargo.count(State.CORE) == 2)
	fight.reset()
	fight.begin_heavy()
	fight.dodge(state.position)
	assert(fight.charge == 0 and hero.attack == 0)
	state.position = State.HOME
	hero.position = state.position
	state.unload()
	game.sunrise()
	passed += 1


func test_allies() -> void:
	var radio := state.radio
	assert(radio.codes == 1 and radio.samples == 1 and radio.allies() == 0)
	state.hidden_trader = 1
	game.field.repopulate()
	var nell := game.field.traders[0]
	var imani := game.field.traders[1]
	var otis := game.field.traders[2]
	assert(imani.hidden and not nell.hidden)
	warp(nell.position)
	assert(not nell.train(state, Radio.TIE_DOWNS))
	var cache := state.drops[0]
	warp(cache.location)
	var cash := state.gold
	game.loot.take(cache)
	assert(state.gold == cash + 10 and state.weapons.count(Gear.PIKE) == 1)
	assert(radio.codes == 2 and not nell.train(state, Radio.TIE_DOWNS))
	assert(game.field.waypoint() == nell.position)
	warp(nell.position)
	assert(not nell.train(state, Radio.FLYWHEEL))
	assert(nell.train(state, Radio.TIE_DOWNS))
	assert(not nell.train(state, Radio.TIE_DOWNS) and radio.tracked == 1)
	state.gold = 6
	assert(nell.exchange(state, 0) and state.gold == 0)
	assert(nell.price_for(state, 2) == -35)
	var before := state.inventory[State.HERB]
	state.receive(State.HERB, 4)
	assert(state.dispatch() == 0 and state.rescue() == 1)
	assert(state.inventory[State.HERB] == before + 3)
	warp(nell.position)
	assert(nell.train(state, Radio.TRAIL_COOK))
	state.food = 100
	game.survive(1)
	assert(is_equal_approx(state.food, 100 - .45 * .7))
	game.loot.scatter(1, state.position, false)
	game.loot.take(state.drops.back())
	assert(radio.samples == 2 and not game.field.waypoint().is_finite())
	state.position = imani.position
	assert(not imani.train(state, Radio.TRIAGE))
	warp(imani.position)
	assert(game.field.waypoint() == imani.position)
	assert(imani.train(state, Radio.TRIAGE))
	state.hp = 12
	game.consume(State.MEDKIT)
	assert(state.hp == 77 and radio.tracked == 2)
	assert(imani.train(state, Radio.SECOND_WIND))
	var enemy := game.field.monsters[0]
	game.combat.defeat(enemy)
	assert(state.hp == 82)
	warp(otis.position)
	assert(not otis.train(state, Radio.SPRINGS))
	warp(State.HOME)
	state.unload()
	assert(state.craft(State.CELL))
	assert(game.field.waypoint() == otis.position)
	warp(otis.position)
	assert(otis.train(state, Radio.SPRINGS))
	assert(state.inventory[State.CELL] == 0)
	assert(otis.train(state, Radio.FLYWHEEL))
	assert(state.inventory[State.CELL] == 0 and radio.tracked == -1 and radio.allies() == 3)
	game.combat.strike(true)
	assert(game.combat.heavy_delay == 2.25)
	assert(state.dispatch() == 0)
	var stock := state.inventory[State.WOOD]
	state.receive(State.WOOD, 3)
	game.call_courier()
	assert(state.inventory[State.WOOD] == stock + 3 and state.cargo.is_empty())
	state.receive(State.WOOD, 1)
	assert(state.dispatch() == 0)
	state.save()
	var copy := State.new()
	copy.restore()
	assert(copy.radio.data() == radio.data() and copy.dispatch() == 0)
	copy.dawn()
	assert(copy.dispatch() == 1 and copy.radio.allies() == 3)
	passed += 1


func warp(pos: Vector3) -> void:
	state.position = pos
	game.player.position = pos
	game.update_ui(0)
