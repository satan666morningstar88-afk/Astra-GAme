extends Node3D

enum { HOUND, BLIGHT, BRUTE, CRAB, WRAITH, BLOODWING, BOAR }
const State := preload("res://scripts/save_system.gd")
const NAMES := [
	"Ash hound", "Blighted", "Iron brute", "Slag crab", "Flux wraith", "Bloodwing", "Razorback"
]
const MODELS := [
	"hound", "blight", "ruin_guardian", "slag_crab", "flux_wraith", "bloodwing", "razorback"
]
const SPEED := [3.3, 2.25, 1.65, 2.05, 2.75, 4.1, 2.9]
const HEALTH := [20, 34, 58, 54, 44, 38, 66]
const DAMAGE := [14, 19, 27, 23, 20, 16, 32]
const WINDUP := [.59, .91, 1.14, .68, 1.28, .51, .92]
const REACH := [1.36, 1.85, 3.15, 1.68, 3.85, 1.35, 1.94]
const START_RANGE := [4.2, 6.2, 2.45, 2.1, 3.32, 2.14, 5.6]
# Leave space between the eye and the leading edge of each mesh at melee range.
const BODY_SCALE := [.64, .91, .94, .68, .85, .61, .65]
const SPACING := [1.27, 1.35, 1.78, 1.73, 1.58, 1.67, 1.84]
const ACTION := ["POUNCE", "ACID", "QUAKE", "PINCH", "DISCHARGE", "DRAIN", "CHARGE"]
const COLORS := [
	Color("ff593a"),
	Color("d5ff52"),
	Color("ff3655"),
	Color("ffc648"),
	Color("d384ff"),
	Color("ff435d"),
	Color("ff722b")
]

var kind: int
var slot: int
var hp: int
var home: Vector3
var state: State
var progress: float = 0
var windup: float = 0
var recovery: float = 0
var target: Vector3
var warning: MeshInstance3D
var body: Node3D
var ring: MeshInstance3D
var projectile: MeshInstance3D
var flash := StandardMaterial3D.new()
var game: Node
var launch: Vector3
var stunned := 0.0


func set_up(world: Node, index: int, location: Vector3, species: int) -> void:
	game = world
	state = game.state
	slot = index
	kind = species
	hp = HEALTH[kind]
	home = location
	position = home
	body = game.model(self, MODELS[kind], Vector3.ZERO, BODY_SCALE[kind])
	flash.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	flash.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	flash.albedo_color = Color(1, .86, .63, 0)
	for m: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
		m.material_overlay = flash
	warning = MeshInstance3D.new()
	var disk := CylinderMesh.new()
	disk.top_radius = REACH[kind]
	disk.bottom_radius = REACH[kind]
	disk.height = .025
	var mat := StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(COLORS[kind], .39)
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	disk.material = mat
	warning.mesh = disk
	add_child(warning)
	warning.top_level = true
	warning.hide()
	ring = MeshInstance3D.new()
	var rim := TorusMesh.new()
	rim.inner_radius = REACH[kind] - .122
	rim.outer_radius = REACH[kind]
	rim.rings = 48
	rim.ring_segments = 5
	var bright := StandardMaterial3D.new()
	bright.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bright.albedo_color = COLORS[kind]
	rim.material = bright
	ring.mesh = rim
	var border := MeshInstance3D.new()
	border.mesh = rim
	warning.add_child(border)
	warning.add_child(ring)
	if kind == 1:
		projectile = MeshInstance3D.new()
		var orb := SphereMesh.new()
		orb.height = .45
		orb.radius = .225
		orb.material = bright
		projectile.mesh = orb
		warning.add_child(projectile)


func hurt(damage: int, interrupt: bool, direction: Vector3, obstacles: Array[Rect2]) -> void:
	hp = maxi(0, hp - damage)
	flash.albedo_color.a = .85
	if interrupt and hp > 0:
		retreat()
		stunned = .62
		recovery = .86
		var angle := rotation.y
		advance(position + direction, 1, .56, state.radius() + .72, obstacles)
		rotation.y = angle


func threatens(point: Vector3, seconds: float) -> bool:
	return windup > 0 and windup <= seconds and target.distance_to(point) < REACH[kind]


func prepare(hero: Vector3) -> void:
	windup = WINDUP[kind]
	launch = position
	target = position if kind in [BRUTE, WRAITH] else hero
	rotation.y = atan2(hero.x - position.x, hero.z - position.z)
	warning.global_position = target + Vector3.UP * .13
	ring.scale = Vector3.ONE * .04
	if projectile:
		projectile.hide()
	warning.show()
	game.sound("windup")


func resolve_attack(delta: float, limit: float, obstacles: Array[Rect2]) -> int:
	windup = maxf(0, windup - delta)
	var progress_ratio: float = 1.0 - windup / WINDUP[kind]
	ring.scale = Vector3.ONE * maxf(.04, progress_ratio)
	match kind:
		HOUND, BOAR:
			if progress_ratio > .58:
				var stop: float = REACH[kind] - .04
				var gap := position.distance_to(target)
				if gap > stop:
					advance(target, 19, minf(delta, (gap - stop) / 19), limit, obstacles)
				body.position.y = (
					(.08 if kind == BOAR else .72) * sin(PI * (progress_ratio - .58) / .42)
				)
		1:
			var flight := clampf((progress_ratio - .34) / .66, 0, 1)
			projectile.visible = flight > 0
			projectile.global_position = (
				(launch + Vector3.UP * 1.55).lerp(target, flight)
				+ Vector3.UP * 1.3 * sin(flight * PI)
			)
		CRAB:
			body.rotation.z = .24 * sin(TAU * progress_ratio)
		WRAITH, BLOODWING:
			body.position.y = .58 * sin(PI * progress_ratio)
		BRUTE:
			body.position.y = .86 * sin(progress_ratio * PI)
	if windup > 0:
		return 0
	warning.hide()
	body.position.y = 0
	recovery = 1.45 if kind == 1 else 1.05
	if kind in [HOUND, BOAR] and position.distance_to(target) > REACH[kind]:
		return 0
	if (
		target.distance_to(state.position) < REACH[kind]
		and game.field.towns.clear_line(position, state.position)
	):
		return DAMAGE[kind] + (5 if state.night() else 0)
	return 0


func retreat() -> void:
	windup = 0
	warning.hide()
	body.position.y = 0


func blocks_step(start: Vector3, end: Vector3, other: Vector3) -> bool:
	var gap := end.distance_squared_to(other)
	var radius: float = SPACING[kind]
	return gap < radius * radius and gap < start.distance_squared_to(other)


func advance(
	goal: Vector3, speed: float, delta: float, boundary: float, obstacles: Array[Rect2]
) -> void:
	var step := (goal - position).limit_length(delta * speed)
	if step.is_zero_approx():
		return
	rotation.y = atan2(step.x, step.z)
	for axis: int in [0, 2]:
		var next := position
		next[axis] += step[axis]
		if boundary > 0 and blocks_step(position, next, state.position):
			continue
		if next.distance_to(state.base_position) < boundary:
			continue
		var blocked := false
		for rect: Rect2 in obstacles:
			if rect.has_point(Vector2(next.x, next.z)):
				blocked = true
				break
		if not blocked:
			position = next.clamp(-State.LIMIT, State.LIMIT)
	body.rotation.z = sin(progress * 8) * .082
	body.position.y = absf(sin(progress * 9)) * .11


func keep_clear() -> void:
	var offset := position - state.base_position
	var limit := state.radius() + .72
	if not state.driving and offset.length() < limit:
		var outward := offset.normalized() if offset.length() > .001 else Vector3.BACK
		position = state.base_position + outward * limit
		retreat()


func tick(delta: float, obstacles: Array[Rect2]) -> int:
	var hero := state.position
	if windup <= 0 and position.distance_squared_to(hero) > 784:
		return 0
	var night := state.night()
	flash.albedo_color.a = maxf(0, flash.albedo_color.a - delta * 7.5)
	stunned = maxf(0, stunned - delta)
	progress += delta
	recovery -= delta
	var distance := hero.distance_to(position)
	var safe := state.safe() or state.driving
	if not safe and distance < SPACING[kind] and windup <= 0:
		var old := rotation.y
		var escape := (position - hero).normalized() if distance > .01 else -basis.z
		advance(hero + escape * SPACING[kind], 6, delta, state.radius() + .72, obstacles)
		rotation.y = old
	var hunting := not safe and distance < (11.5 if night else 8.0)
	var limit := 0.0 if state.driving else state.radius() + .72
	keep_clear()
	if hunting and not game.field.towns.clear_line(position, hero):
		hunting = false
	if safe or (not hunting and windup <= 0):
		retreat()
		var angle := progress * .64 + slot * 4.2
		var patrol := home + Vector3(sin(angle), 0, cos(angle)) * 1.65
		advance(patrol, 2.2 if position.distance_to(home) > 2 else 1.0, delta, limit, obstacles)
		return 0
	if stunned > 0:
		body.rotation.z = sin(stunned * 26) * .17
		return 0
	if windup > 0:
		return resolve_attack(delta, limit, obstacles)
	if recovery <= 0:
		if distance < START_RANGE[kind]:
			prepare(hero)
		else:
			advance(hero, SPEED[kind] * (1.22 if night else 1.0), delta, limit, obstacles)
	return 0
