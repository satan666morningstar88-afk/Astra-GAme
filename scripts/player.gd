extends Node3D

const Monster := preload("res://scripts/monster.gd")
const State := preload("res://scripts/save_system.gd")
const SENSITIVITY := .00245
const EYE := 1.66

var roll := 0.0
var cooldown := 0.0
var invincible := 0.0
var haste := 0.0
var attack := 0.0
var pitch := -.09
var direction := Vector3.FORWARD
var gait := 0.0
var walking := 0.0
var sway := Vector2.ZERO
var step_distance := 0.0
var guarding := false
var stamina := 100.0
var regen_delay := 0.0


func look(motion: Vector2, driving: bool) -> void:
	rotation.y = wrapf(rotation.y - motion.x * SENSITIVITY, -PI, PI)
	var limit := .48 if driving else 1.39
	pitch = clampf(pitch - motion.y * SENSITIVITY, -limit, limit)
	sway = (sway + motion * .00036).limit_length(.034)


func local_input() -> Vector3:
	var x := float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A))
	var z := float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_W))
	return Vector3(x, 0, z).normalized().rotated(Vector3.UP, rotation.y - PI)


func expend(amount: float) -> bool:
	if stamina < amount:
		return false
	stamina -= amount
	regen_delay = .86
	return true


func move(
	delta: float, obstacles: Array[Rect2], springs: bool, runners: bool, monsters: Array[Monster]
) -> bool:
	var input := local_input()
	var started := cooldown <= 0 and Input.is_key_pressed(KEY_SPACE) and expend(18)
	if started:
		roll = .29
		cooldown = .65 if springs else .95
		invincible = maxf(invincible, .38)
		direction = input if input != Vector3.ZERO else basis.z
	for timer: String in ["roll", "cooldown", "invincible", "haste", "attack", "regen_delay"]:
		set(timer, maxf(0, get(timer) - delta))
	if regen_delay <= 0:
		stamina = minf(100, stamina + delta * (9 if guarding else 25))
	var velocity := direction * 12 if roll > 0 else input * (7.6 if haste > 0 else 5.2)
	if roll <= 0:
		if runners:
			velocity *= 1.2
		if guarding:
			velocity *= .57
	var start := position
	var bounds := State.LIMIT
	for axis: int in [0, 2]:
		var target := position
		target[axis] = clampf(target[axis] + velocity[axis] * delta, -bounds[axis], bounds[axis])
		var clear := true
		for rect: Rect2 in obstacles:
			if rect.has_point(Vector2(target.x, target.z)):
				clear = false
				break
		if clear and target != position:
			for foe: Monster in monsters:
				if foe.blocks_step(position, target, foe.position):
					clear = false
					break
		if clear:
			position = target
	var travelled := start.distance_to(position) if roll <= 0 else 0.0
	walking = move_toward(walking, 1.0 if travelled > .001 else 0.0, delta * 7)
	gait += travelled * 1.48
	step_distance += travelled
	return started
