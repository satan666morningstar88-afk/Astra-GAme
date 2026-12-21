extends Node3D

enum { LIGHT, HEAVY, BASH }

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
const DRAW := .092
const HEAVY_COST := 32.0
const BASH_COST := 23.0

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
var hit_color := Color.WHITE
var request := LIGHT
var repeat_cut := false
var backswing := 0.0
var guarding_requested := false
var parry := 0.0
var parry_delay := 0.0
var guard_break := 0.0
var bash_delay := 0.0
var hit_flash := 0.0
var hurt_flash := 0.0
var guarded_flash := 0.0
var incoming := Vector3.ZERO


func set_up(world: Node) -> void:
	game = world
	state = game.state
	hero = game.player
	field = game.field


func _unhandled_input(event: InputEvent) -> void:
	if not event is InputEventMouseButton or game.hud.window.visible:
		return
	if event.button_index == MOUSE_BUTTON_RIGHT:
		guarding_requested = event.pressed and not state.safe() and not state.driving
		if not guarding_requested:
			lower_guard()
		return
	if event.button_index == MOUSE_BUTTON_LEFT:
		repeat_cut = false
		if event.pressed and not state.safe() and not state.driving:
			request = LIGHT
			if guarding_requested:
				request = BASH
			elif event.shift_pressed or Input.is_key_pressed(KEY_SHIFT):
				request = HEAVY
			repeat_cut = request == LIGHT
			buffered = .19 + minf(.21, hero.attack)


func release_buttons() -> void:
	buffered = 0
	repeat_cut = false
	guarding_requested = false
	lower_guard()


func lower_guard() -> void:
	hero.guarding = false
	parry = 0


func reset() -> void:
	chain = 0
	chain_time = 0
	charge = 0
	swing = 0
	backswing = 0
	counter = 0
	hero.attack = 0
	release_buttons()


func dodge(origin: Vector3) -> void:
	lower_guard()
	backswing = 0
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
	for timer: String in [
		"chain_time",
		"counter",
		"buffered",
		"heavy_delay",
		"parry",
		"parry_delay",
		"guard_break",
		"bash_delay",
		"hit_flash",
		"hurt_flash",
		"guarded_flash"
	]:
		set(timer, maxf(0, get(timer) - delta))
	if chain_time <= 0:
		chain = 0
	if state.safe():
		reset()
	else:
		attack_input(delta)
	swing = maxf(0, swing - delta)
	for enemy: Monster in field.monsters:
		var hit := enemy.tick(delta, field.obstacles)
		if hit > 0 and hero.invincible <= 0 and not state.safe():
			receive_hit(enemy, hit)
			if state.hp <= 0:
				return


func attack_input(delta: float) -> void:
	if charge > 0:
		charge = maxf(0, charge - delta)
		if charge <= 0:
			strike(true)
		return
	if backswing > 0:
		backswing = maxf(0, backswing - delta)
		if backswing <= 0:
			strike()
			hero.attack = maxf(.12, hero.attack - DRAW)
		return
	if hero.roll > 0 or swing > 0:
		return
	if guarding_requested and guard_break <= 0 and not hero.guarding:
		hero.guarding = true
		if parry_delay <= 0:
			parry = .21
			parry_delay = .52
	if hero.attack > 0:
		return
	if buffered > 0 and request == BASH:
		buffered = 0
		shield_bash()
	elif not hero.guarding:
		if buffered > 0 and request == HEAVY:
			buffered = 0
			begin_heavy()
		elif repeat_cut or (buffered > 0 and request == LIGHT):
			buffered = 0
			reverse = chain == 1
			backswing = DRAW
			hero.attack = DRAW


func receive_hit(enemy: Monster, hit: int) -> void:
	incoming = enemy.position - hero.position
	var front := hero.basis.z.dot(incoming.normalized()) > .42
	if hero.guarding and front:
		game.hands.recoil = 1
		if parry > 0:
			parry = 0
			hero.invincible = .33
			counter = 2.0
			heavy_delay = 0
			guarded_flash = .32
			hero.stamina = minf(100, hero.stamina + 14)
			enemy.hurt(0, true, incoming.normalized(), field.obstacles)
			enemy.stunned = 1.06
			sparks(enemy.position, Hud.MINT)
			impact("parry", true)
			game.popup(hero.position, "Parry   •   Counter ready", Hud.MINT)
			return
		if hero.expend(6 + hit * .72):
			hit = maxi(1, roundi(hit * .17))
			hero.invincible = .4
			guarded_flash = .23
			state.hp -= hit
			game.popup(hero.position, "Blocked    −%d HP" % hit, Hud.GOLD)
			impact("guard")
			return
		guard_break = 1.32
		lower_guard()
		game.hud.notice("Guard broken")
	if state.atlas.equipped == Atlas.KILN:
		hit = roundi(hit * .75)
	if enemy.kind == Monster.BLOODWING:
		enemy.hp = mini(Monster.HEALTH[enemy.kind], enemy.hp + 8)
	elif enemy.kind == Monster.WRAITH:
		hero.cooldown = maxf(hero.cooldown, 1.4)
	state.hp -= hit
	hurt_flash = .52
	hero.invincible = 1.1
	game.popup(hero.position, "−%d HP" % hit, Color.SALMON)
	impact("enemy_hit")


func shield_bash() -> void:
	if state.safe() or state.driving or not hero.guarding or bash_delay > 0:
		return
	if not hero.expend(BASH_COST):
		game.hud.notice("Too tired to bash")
		return
	game.hands.bash = 1
	bash_delay = 1.25
	hero.attack = .36
	parry = 0
	game.sound("bash")
	for enemy: Monster in field.monsters.duplicate():
		var offset := enemy.position - hero.position
		if offset.length() > 2.5 or hero.basis.z.dot(offset.normalized()) < .47:
			continue
		if not field.towns.clear_line(hero.position, enemy.position):
			continue
		enemy.hurt(7, true, offset.normalized(), field.obstacles)
		hit_color = Hud.GOLD
		hit_flash = .16
		sparks(enemy.position, Hud.GOLD)
		impact("guard")
		if enemy.hp == 0:
			defeat(enemy)
		else:
			game.popup(enemy.position, "Bash    7", Hud.GOLD)


func begin_heavy() -> void:
	if state.safe() or state.driving or heavy_delay > 0 or hero.attack > 0 or hero.roll > 0:
		return
	if not hero.expend(HEAVY_COST):
		game.hud.notice("Too tired for a heavy attack")
		return
	lower_guard()
	buffered = 0
	charge = WINDUP
	hero.attack = WINDUP
	sweeping = true
	reverse = false
	hit_color = Hud.GOLD


func within(target: Node3D, heavy: bool = false) -> bool:
	var offset := target.position - hero.position
	var reach: float = Gear.REACH[state.equipped] + (.5 if heavy else 0.0)
	var arc: float = 1.43 if heavy else Gear.ARC[state.equipped] * .68
	var vertical := atan2(
		(.48 if target is World.Supply else 1.02) - Hero.EYE, maxf(.6, offset.length())
	)
	return (
		offset.length() < reach
		and field.towns.clear_line(hero.position, target.position)
		and absf(hero.pitch - vertical) < (1.26 if heavy else 1.12)
		and (offset.length() < .32 or hero.basis.z.dot(offset.normalized()) > cos(arc))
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
	hit_color = Hud.MINT if counter > 0 else (Hud.GOLD if interrupt else Color("effbff"))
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
		sparks(enemy.position, hit_color)
		if enemy.hp == 0:
			defeat(enemy)
		else:
			game.popup(enemy.position, "%d%s" % [dealt, "!" if interrupt else ""], hit_color)
	if landed:
		hit_flash = .16
		impact("enemy_hit", interrupt)
		counter = 0
	chain = chain + 1 if landed and not heavy and not finisher else 0
	chain_time = 1.13
	if not heavy and not landed:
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


func gather_target() -> World.Supply:
	var target: World.Supply
	var nearest := INF
	for node: World.Supply in field.supplies:
		if not node.visible:
			continue
		var dist := hero.position.distance_squared_to(node.position)
		if dist < nearest and within(node):
			target = node
			nearest = dist
	return target


func gather_hint() -> String:
	if hero.guarding or charge > 0 or hero.roll > 0:
		return ""
	var node := gather_target()
	if node == null:
		return ""
	for enemy: Monster in field.monsters:
		if within(enemy):
			return ""
	return "[LMB]   Gather " + State.ITEMS[World.RESOURCES[node.kind]].to_lower()


func gather() -> void:
	var node := gather_target()
	if node == null:
		return
	var item: int = World.RESOURCES[node.kind]
	if item in State.RAW and state.cargo.size() >= state.capacity():
		game.hud.notice("Pack full   •   Return to base to store materials")
		return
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
