extends Node3D

const Gear := preload("res://scripts/gear.gd")
const State := preload("res://scripts/save_system.gd")
var roll: float = 0
var cooldown: float = 0
var invincible: float = 0
var haste: float = 0
var attack: float = 0
var direction := Vector3.FORWARD
var body: Node3D
var blade: Node3D


func _ready() -> void:
	body = preload("res://assets/models/merchant_hero.glb").instantiate()
	add_child(body)
	blade = Node3D.new()
	body.find_child("WeaponSocket", true, false).add_child(blade)
	blade.rotation = Vector3(.19, 0, -.56)


func equip(weapon: int) -> void:
	for old: Node in blade.get_children():
		old.queue_free()
	var asset: PackedScene = load("res://assets/models/" + Gear.MODELS[weapon] + ".glb")
	blade.add_child(asset.instantiate())


static func move_input() -> Vector3:
	var x := float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A))
	var z := float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_W))
	return Vector3(x, 0, z).normalized()


func move(delta: float, obstacles: Array[Rect2], springs: bool, runners: bool) -> bool:
	var input := move_input()
	var started := cooldown <= 0 and Input.is_key_pressed(KEY_SPACE)
	if started:
		roll = .29
		cooldown = .65 if springs else .95
		invincible = .38
		direction = input if input != Vector3.ZERO else basis.z
	for timer: String in ["roll", "cooldown", "invincible", "haste", "attack"]:
		set(timer, maxf(0, get(timer) - delta))
	var velocity := direction * 12 if roll > 0 else input * (7.6 if haste > 0 else 5.2)
	if runners and roll <= 0:
		velocity *= 1.2
	var bounds := State.LIMIT
	for axis: int in [0, 2]:
		var target := position
		target[axis] = clampf(target[axis] + velocity[axis] * delta, -bounds[axis], bounds[axis])
		var clear := true
		for rect: Rect2 in obstacles:
			if rect.has_point(Vector2(target.x, target.z)):
				clear = false
		if clear:
			position = target
	if input != Vector3.ZERO and attack <= 0:
		rotation.y = atan2(input.x, input.z)
	body.position.y = (
		sin(roll * PI / .29) * .93
		if roll > 0
		else absf(sin(Time.get_ticks_msec() * .012)) * .105 * input.length()
	)
	body.rotation.x = -roll * TAU / .29
	body.rotation.z = sin(Time.get_ticks_msec() * .012) * .061 * input.length()
	body.visible = invincible <= 0 or roll > 0 or int(invincible * 16) % 2 == 0
	return started
