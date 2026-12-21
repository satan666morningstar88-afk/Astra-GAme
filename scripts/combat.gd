extends Node3D

const Atlas := preload("res://scripts/atlas.gd")
const Radio := preload("res://scripts/radio.gd")
const Gear := preload("res://scripts/gear.gd")
const State := preload("res://scripts/save_system.gd")
const World := preload("res://scripts/wasteland.gd")
const Hero := preload("res://scripts/player.gd")
const Hud := preload("res://scripts/hud.gd")
const Monster := preload("res://scripts/monster.gd")
const WINDUP := .26
const HEAVY_DELAY := 3.5

var game: Node
var hero: Hero
var field: World
var state: State
var freeze := 0.0
var shake := 0.0
var swing := 0.0
var charge := 0.0
var heavy_delay := 0.0
var counter := 0.0
var chain := 0
var chain_time := 0.0
var buffered := 0.0
var sweeping := false
var reverse := false
var edge := StandardMaterial3D.new()


func set_up(world: Node) -> void:
	game = world
	state = game.state
	hero = game.player
	field = game.field


func _unhandled_input(event: InputEvent) -> void:
	if (
		event is InputEventMouseButton
		and event.pressed
		and event.button_index == MOUSE_BUTTON_RIGHT
	):
		if not game.hud.window.visible and not state.safe() and not state.driving:
			buffered = .24 + hero.attack if heavy_delay <= 0 else .24


func reset() -> void:
	chain = 0
	chain_time = 0
	charge = 0
	swing = 0
	buffered = 0
	counter = 0
	hero.attack = 0
	animate_swing(0)


func dodge(origin: Vector3) -> void:
	charge = 0
	swing = 0
	buffered = 0
	hero.attack = 0
	for enemy: Monster in field.monsters:
		if enemy.threatens(origin, .21):
			if state.atlas.equipped == Atlas.MOSSBANK:
				state.hp = mini(100, state.hp + 12)
			counter = 2.0
			heavy_delay = 0
			game.popup(origin, "Perfect dodge   •   Counter!", Hud.MINT)
			game.sound("counter")
			return
	game.sound("dodge")


func tick(delta: float) -> void:
	chain_time = maxf(0, chain_time - delta)
	if chain_time <= 0:
		chain = 0
	counter = maxf(0, counter - delta)
	buffered = maxf(0, buffered - delta)
	heavy_delay = maxf(0, heavy_delay - delta)
	if state.safe():
		if charge > 0 or swing > 0 or chain or counter > 0 or buffered > 0:
			reset()
	elif charge > 0:
		charge = maxf(0, charge - delta)
		if charge <= 0:
			strike(true)
	elif hero.roll <= 0 and swing <= 0:
		if buffered > 0 and heavy_delay <= 0 and hero.attack <= 0:
			begin_heavy()
		elif Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and hero.attack <= 0:
			strike()
	animate_swing(delta)
	for enemy: Monster in field.monsters:
		var hit := enemy.tick(delta, field.obstacles)
		if hit > 0 and hero.invincible <= 0 and not state.safe():
			if state.atlas.equipped == Atlas.KILN:
				hit = roundi(hit * .75)
			if enemy.kind == Monster.BLOODWING:
				enemy.hp = mini(Monster.HEALTH[enemy.kind], enemy.hp + 8)
			elif enemy.kind == Monster.WRAITH:
				hero.cooldown = maxf(hero.cooldown, 1.4)
			state.hp -= hit
			hero.invincible = 1.1
			game.popup(hero.position, "-%d HP" % hit, Color.SALMON)
			impact("enemy_hit")
			if state.hp <= 0:
				return


func begin_heavy() -> void:
	if state.safe() or state.driving or heavy_delay > 0 or hero.attack > 0 or hero.roll > 0:
		return
	buffered = 0
	charge = WINDUP
	hero.attack = WINDUP
	sweeping = true
	reverse = false
	edge.albedo_color = Hud.GOLD


func animate_swing(delta: float) -> void:
	swing = maxf(0, swing - delta)


func within(target: Node3D, heavy: bool = false) -> bool:
	var offset := target.position - hero.position
	var reach: float = Gear.REACH[state.equipped] + (.5 if heavy else 0.0)
	var arc: float = 2.12 if heavy else Gear.ARC[state.equipped]
	return (
		offset.length() < reach
		and field.towns.clear_line(hero.position, target.position)
		and (offset.length() < .75 or hero.basis.z.dot(offset.normalized()) > cos(arc))
	)


func strike(heavy: bool = false) -> void:
	if state.safe() or state.driving or hero.roll > 0:
		return
	if heavy:
		if heavy_delay > 0:
			return
		heavy_delay = 2.25 if Radio.FLYWHEEL in state.radio.learned else HEAVY_DELAY
	var finisher := chain == 2 and not heavy
	var power := 2.5 if heavy else (2.0 if finisher else 1.0)
	if heavy and state.atlas.equipped == Atlas.NORTHSTAR:
		power *= 1.3
	var interrupt := heavy or finisher or counter > 0
	if counter > 0:
		power += 1.0
	edge.albedo_color = Hud.MINT if counter > 0 else (Hud.GOLD if interrupt else Color("effbff"))
	var damage := roundi(Gear.DAMAGE[state.equipped] * power)
	hero.attack = Gear.DELAY[state.equipped] * (1.24 if heavy else 1.0) / (1 + .2 * state.levels[1])
	sweeping = heavy
	reverse = chain == 1 and not heavy
	swing = .31 if heavy else .21
	game.sound("smash" if heavy else "sword_slash")
	var landed := false
	for enemy: Monster in field.monsters.duplicate():
		if not within(enemy, heavy):
			continue
		landed = true
		var dealt := damage
		if enemy.kind == Monster.CRAB and not interrupt:
			dealt = ceili(damage * .5)
		enemy.hurt(dealt, interrupt, (enemy.position - hero.position).normalized(), field.obstacles)
		sparks(enemy.position, edge.albedo_color)
		if enemy.hp == 0:
			defeat(enemy)
		else:
			game.popup(
				enemy.position, "%d%s" % [dealt, "!" if interrupt else ""], edge.albedo_color
			)
	if landed:
		impact("enemy_hit", interrupt)
		counter = 0
	chain = chain + 1 if landed and not heavy and not finisher else 0
	chain_time = 1.13
	if not heavy:
		gather()


func defeat(enemy: Monster) -> void:
	var gold := 3 + enemy.kind * 3
	state.gold += gold
	if Radio.SECOND_WIND in state.radio.learned:
		state.hp = mini(100, state.hp + 5)
	var amount := state.receive(State.CORE, 1)
	game.loot.scatter(enemy.kind, enemy.position, amount == 0)
	var line := "+%d gold" % gold
	line += "   +1 core" if amount else "   Pack full"
	game.popup(enemy.position, line, Hud.GOLD)
	state.slain.append(enemy.slot)
	field.monsters.erase(enemy)
	enemy.queue_free()
	game.sound("pickup")
	state.save()


func gather() -> void:
	for node: World.Supply in field.supplies.duplicate():
		if not node.visible or not within(node):
			continue
		var item: int = World.RESOURCES[node.kind]
		if item in State.RAW and state.cargo.size() >= state.capacity():
			game.hud.notice("Pack full   •   Return to base to store materials")
			continue
		node.hp -= 1
		impact("mine_hit" if node.kind < 2 else "pickup")
		if node.hp <= 0:
			var count := state.receive(item, World.YIELD[node.kind])
			game.popup(node.position, "+%d %s" % [count, State.ITEMS[item]], Hud.GOLD)
			state.scavenged.append(node.slot)
			field.supplies.erase(node)
			node.queue_free()
			state.save()
		else:
			game.popup(node.position, "◆ ".repeat(node.hp), Color.WHITE)


func impact(effect: String, strong: bool = false) -> void:
	freeze = maxf(freeze, .092 if strong else .045)
	shake = maxf(shake, .29 if strong else .135)
	game.sound(effect)


func sparks(pos: Vector3, color: Color) -> void:
	var particles := CPUParticles3D.new()
	particles.emitting = false
	particles.one_shot = true
	particles.explosiveness = 1.0
	particles.lifetime = .28
	particles.amount = 12
	particles.direction = Vector3.UP
	particles.spread = 88
	particles.initial_velocity_min = 3
	particles.initial_velocity_max = 6
	particles.gravity = Vector3.DOWN * 15
	var spark := BoxMesh.new()
	spark.size = Vector3(.078, .16, .07)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	spark.material = mat
	particles.mesh = spark
	add_child(particles)
	particles.position = pos + Vector3.UP * .9
	particles.finished.connect(particles.queue_free)
	particles.emitting = true
