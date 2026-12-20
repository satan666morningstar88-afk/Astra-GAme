extends Node3D

const State := preload("res://scripts/save_system.gd")
const MODULES := ["rack", "grinder", "kitchen", "antenna"]
const LOCATIONS := [
	Vector3(-4.7, 0, 3.45),
	Vector3(-4.38, 0, -3.55),
	Vector3(2.28, 0, 4.35),
	Vector3(5.71, 0, -3.67)
]
var game: Node
var state: State
var fire: Node3D
var camper: Node3D
var motor: Node3D
var boundary := Node3D.new()
var stations: Dictionary = {}
var attachments: Array[Node3D] = []
var posts: Array[Node3D] = []
var fixtures: Array[Rect2] = []


func set_up(world: Node) -> void:
	game = world
	state = game.state
	game.model(self, "yard", Vector3.ZERO)
	camper = game.model(self, "safehouse", Vector3(0, 0, -4.55))
	motor = game.model(camper, "drivetrain", Vector3.ZERO)
	fixtures.append(Rect2(-3.29, -6.28, 6.58, 3.48))
	station("Workbench", "workbench", Vector3(-4.86, 0, -.45), 2.42, 1.98)
	station("Base upgrades", "board", Vector3(4.72, 0, -.55), 2.48, 1.31)
	station("Campfire", "fire", Vector3(0, 0, 4.3), 1.96, 1.15)
	fire = stations["Campfire"]
	game.light(fire, Color("ff8325"), 4.6)
	for s: int in [-1, 1]:
		var obj: Node3D = game.model(self, "barrier", Vector3(s * 4.56, 0, 5.38), .81)
		fixtures.append(Rect2(obj.position.x - 1.5, 4.66, 3, 1.36))
		game.model(self, "herb_cluster", Vector3(s * 6.4, 0, 2.7), .76)
		game.model(self, "herb_cluster", Vector3(s * 6.75, 0, 2.07), .55)
		game.model(self, "herb_cluster", Vector3(s * 6.08, 0, -3), .77)
	var drums: Node3D = game.model(self, "barrels", Vector3(-2.7, 0, 3.25), .87)
	fixtures.append(Rect2(drums.position.x - 1, 2.56, 2, 1.52))
	add_child(boundary)
	game.model(boundary, "perimeter", Vector3.ZERO)
	for i: int in 12:
		var angle := TAU * (i + .5) / 12
		var post: Node3D = game.model(boundary, "beacon", Vector3(sin(angle), 0, cos(angle)) * 8)
		posts.append(post)
		if i % 2 == 0:
			game.light(post, Color("5effd9"), 2.77)
	for i: int in MODULES.size():
		attachments.append(game.model(self, MODULES[i], LOCATIONS[i]))
	refresh()


func station(key: String, asset: String, pos: Vector3, height: float, width: float) -> void:
	var obj: Node3D = game.model(self, asset, pos)
	stations[key] = obj
	game.tag(obj, key, height)
	fixtures.append(Rect2(pos.x - width, pos.z - 1, width * 2, 2))


func refresh() -> void:
	position = state.base_position
	visible = not state.driving
	motor.visible = state.motor_ready()
	boundary.scale = Vector3(state.radius() / 8.0, 1, state.radius() / 8.0)
	for post: Node3D in posts:
		post.scale = Vector3.ONE / boundary.scale
	for i: int in attachments.size():
		var obj := attachments[i]
		obj.visible = state.levels[i] > 0
		obj.scale = Vector3.ONE * (.8 + state.levels[i] * .11)


func blocked() -> Array[Rect2]:
	var rects: Array[Rect2] = fixtures.duplicate()
	for obj: Node3D in attachments:
		if obj.visible:
			rects.append(Rect2(obj.position.x - 1, obj.position.z - .8, 2, 1.6))
	if state.motor_ready():
		rects.append(Rect2(2.9, -6.24, 1.64, 3.29))
	for i: int in rects.size():
		rects[i].position += Vector2(position.x, position.z)
	return rects


func nearest() -> String:
	var selected := ""
	var best := 2.8
	for key: String in stations:
		var distance := state.position.distance_to(stations[key].global_position)
		if distance < best:
			best = distance
			selected = key
	return selected


func tick() -> void:
	var offset := state.position - position
	camper.visible = not (offset.z < -6.1 and offset.z > -10.2 and absf(offset.x) < 3.25)
	fire.scale.y = 1 + .12 * sin(Time.get_ticks_msec() * .016)
