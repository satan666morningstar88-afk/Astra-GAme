extends Node3D

const Atlas := preload("res://scripts/atlas.gd")
const State := preload("res://scripts/save_system.gd")
const Trader := preload("res://scripts/field_trader.gd")
const SPEED := 10.5
var state: State
var velocity := Vector3.ZERO
var body: Node3D
var engine := AudioStreamPlayer.new()
var exhaust := CPUParticles3D.new()


func set_up(world: Node) -> void:
	state = world.state
	body = world.model(self, "safehouse", Vector3.ZERO)
	world.model(body, "drivetrain", Vector3.ZERO)
	world.light(body, Color("ffd697"), 4.7)
	add_child(engine)
	var loop: AudioStreamWAV = preload("res://assets/audio/motor.wav").duplicate()
	loop.loop_mode = AudioStreamWAV.LOOP_FORWARD
	loop.loop_end = loop.mix_rate
	engine.stream = loop
	engine.volume_db = -15
	add_child(exhaust)
	exhaust.local_coords = false
	exhaust.position = Vector3(-3.21, 3.6, .78)
	exhaust.amount = 21
	exhaust.lifetime = .85
	exhaust.direction = Vector3(-.6, 1, 0)
	exhaust.gravity = Vector3(0, .3, 0)
	exhaust.initial_velocity_min = .45
	exhaust.initial_velocity_max = 1.2
	exhaust.scale_amount_min = .09
	exhaust.scale_amount_max = .25
	var particle := BoxMesh.new()
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("746e63")
	particle.material = material
	exhaust.mesh = particle
	refresh()


func refresh() -> void:
	visible = state.driving
	exhaust.emitting = visible
	velocity = Vector3.ZERO
	if visible:
		position = state.position
		rotation.y = state.heading
	else:
		engine.stop()


func parking_issue() -> String:
	if absf(position.x) > State.PARK_LIMIT.x or absf(position.z) > State.PARK_LIMIT.z:
		return "Too close to the boundary   •   Move inland"
	if Atlas.district(position, Atlas.PARK_RADIUS) >= 0:
		return "Town streets   •   Deploy on the outskirts"
	# Leave room for the largest perimeter and for the traders' alternate routes.
	for routes: Array in Trader.ROUTES:
		for site: Vector3 in routes:
			if position.distance_to(site) < 12.0:
				return "Trader territory   •   Drive farther away"
	return ""


func drive(delta: float, steer: Vector3, brake: bool, blockers: Array[Rect2]) -> void:
	var target := Vector3.ZERO if brake else steer.limit_length(1.0) * SPEED
	velocity = velocity.move_toward(target, delta * (38 if brake else 19))
	if velocity.length() > .1:
		rotation.y = rotate_toward(rotation.y, atan2(-velocity.z, velocity.x), delta * 5.3)
	for axis: int in [0, 2]:
		var next := position
		next[axis] += velocity[axis] * delta
		var blocked := absf(next[axis]) > State.LIMIT[axis] - 2.9
		for box: Rect2 in blockers:
			if box.has_point(Vector2(next.x, next.z)):
				blocked = true
				break
		if blocked:
			velocity[axis] = 0
		else:
			position = next
	var speed := velocity.length() / SPEED
	# The engine turns over on first movement, including after resuming a drive.
	if speed > .01 and not engine.playing:
		engine.play()
	body.position.y = speed * .039 * sin(Time.get_ticks_msec() * .013)
	engine.pitch_scale = .84 + .8 * speed
	state.heading = rotation.y
	state.position = position
