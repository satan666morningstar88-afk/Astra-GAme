extends CanvasLayer

const Gear := preload("res://scripts/gear.gd")
const Hero := preload("res://scripts/player.gd")
const State := preload("res://scripts/save_system.gd")

var game: Node
var state: State
var hero: Hero
var grip := Node3D.new()
var arm: Node3D
var shield: Node3D
var dashboard: Node3D
var weapons: Array[Node3D] = []
var key := DirectionalLight3D.new()
var sky := Environment.new()
var guard := 0.0
var recoil := 0.0
var bash := 0.0
var draw_time := 0.0
var equipped := -1


func set_up(world: Node) -> void:
	game = world
	hero = game.player
	state = game.state
	layer = 1
	var holder := SubViewportContainer.new()
	add_child(holder)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	holder.stretch = true
	var view := SubViewport.new()
	view.own_world_3d = true
	view.transparent_bg = true
	view.msaa_3d = Viewport.MSAA_2X
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	holder.add_child(view)
	view.gui_disable_input = true
	var lens := Camera3D.new()
	lens.fov = 65
	lens.near = .025
	lens.far = 3
	view.add_child(lens)
	lens.environment = sky
	sky.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	sky.ambient_light_energy = .56
	view.add_child(key)
	key.rotation_degrees = Vector3(-52, -33, 0)
	var rim := DirectionalLight3D.new()
	rim.light_color = Color("91c5cf")
	rim.light_energy = .45
	rim.rotation_degrees = Vector3(-25, 146, 0)
	view.add_child(rim)
	var mount := Node3D.new()
	view.add_child(mount)
	mount.add_child(grip)
	game.model(grip, "fp_glove", Vector3.ZERO)
	arm = game.model(mount, "fp_bracer", Vector3.ZERO)
	shield = game.model(mount, "fp_buckler", Vector3.ZERO)
	dashboard = game.model(mount, "fp_cab", Vector3.ZERO)
	for name_id: String in Gear.MODELS:
		weapons.append(game.model(grip, "fp_" + name_id, Vector3.ZERO))
	pose(0)


func pose(delta: float) -> void:
	var world_light: float = game.atmosphere.daylight
	sky.ambient_light_color = Color("788fbd").lerp(Color("d3e2ed"), world_light)
	key.light_color = game.sun.light_color
	key.light_energy = lerpf(.5, 1.06, world_light)
	hero.sway = hero.sway.lerp(Vector2.ZERO, 1 - exp(-9 * delta))
	if state.equipped != equipped:
		draw_time = .34 if equipped != -1 else 0
		equipped = state.equipped
		for i: int in weapons.size():
			weapons[i].visible = i == equipped
	dashboard.visible = state.driving
	for item: Node3D in [grip, arm, shield]:
		item.visible = not state.driving
	if state.driving:
		dashboard.position = Vector3(0, -hero.pitch * .24, 0)
		dashboard.rotation.z = hero.sway.x * .4
		return
	draw_time = maxf(0, draw_time - delta)
	guard = move_toward(guard, 1.0 if hero.guarding else 0.0, delta * 7.4)
	recoil = move_toward(recoil, 0, delta * 4.5)
	bash = move_toward(bash, 0, delta * 3.7)
	var dodge := sin(PI * hero.roll / .29)
	var bob := sin(hero.gait * 2) * hero.walking * .012 - dodge * .10
	var sway := sin(hero.gait) * hero.walking * .018 - hero.sway.x
	var shift := Vector3(sway, bob + hero.sway.y, -.012 * hero.walking)
	var lift := sin(PI * bash)
	shield.position = Vector3(-.565, -.435, -.686).lerp(Vector3(-.119, -.22, -.61), guard)
	shield.position += (
		shift + Vector3(.084 * lift, .092 * lift + .042 * recoil, -.27 * lift + .076 * recoil)
	)
	shield.rotation = Vector3(
		-.38 + .25 * guard, .57 - .47 * guard, -.32 + recoil * .19 + lift * .25
	)
	var start := Vector3(.383, -.264, -.659) + shift
	var angles := Vector3(-.42, .0, -.31)
	start += Vector3(.044 * guard, -.068 * guard - .32 * draw_time / .34, .037 * recoil)
	var fight: Node = game.combat
	# Start the follow-through at contact so hit-stop holds the edge on target.
	if fight.charge > 0 or fight.backswing > 0 or fight.swing > 0:
		var heavy: bool = fight.charge > 0 or (fight.swing > 0 and fight.sweeping)
		var thrust: bool = not heavy and equipped == Gear.PIKE
		var dir := -1.0 if fight.reverse else 1.0
		var raised := Vector3(.36, .017, -.52) if heavy else Vector3(.438, -.211, -.554)
		var pull := Vector3(-.28, .24, -1.14) if heavy else Vector3(-.32, 0, -.74)
		var contact := Vector3(.061, -.101, -.796)
		var cutting := Vector3(-.98, .22, .72)
		if thrust:
			contact = Vector3(.104, -.145, -1.071)
			cutting = Vector3(-1.32, .13, .16)
		elif heavy:
			contact = Vector3(.074, -.096, -.841)
			cutting = Vector3(-1.2, .14, .65)
		elif fight.reverse:
			raised = Vector3(.19, -.175, -.64)
			pull = Vector3(-.52, .21, 1.51)
			cutting = Vector3(-.88, .14, -.36)
		if fight.swing > 0:
			var t: float = 1.0 - fight.swing / (.31 if heavy else .21)
			var recovery := smoothstep(.13, 1.0, t)
			var sweep := sin(PI * t) * (1 - t)
			start = contact.lerp(start, recovery)
			angles = cutting.lerp(angles, recovery)
			if not thrust:
				start += Vector3(-.347 * dir, -.23 * dir, .025) * sweep
				angles += Vector3(-.66, .09, 1.62 * dir) * sweep
		else:
			var t: float = (
				1.0 - fight.charge / fight.WINDUP if heavy else 1.0 - fight.backswing / fight.DRAW
			)
			var prep := .7 if heavy else .42
			start = start.lerp(raised, smoothstep(0, prep, t)).lerp(contact, smoothstep(prep, 1, t))
			angles = angles.lerp(pull, smoothstep(0, prep, t)).lerp(cutting, smoothstep(prep, 1, t))
	grip.position = start
	grip.rotation = angles
	arm.position = grip.position + Vector3(.034, -.042, .04)
	var line := Vector3(.54, -.52, -.22) - arm.position
	arm.quaternion = Quaternion(Vector3.UP, line.normalized())
	arm.scale.y = line.length() / .45
