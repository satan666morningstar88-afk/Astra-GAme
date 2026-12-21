extends Node3D

const State := preload("res://scripts/save_system.gd")
var daylight := 1.0
var env := Environment.new()
var sky := ProceduralSkyMaterial.new()
var sun: DirectionalLight3D
var clouds := Node3D.new()
var last_clock := -10.0
var beam := SpotLight3D.new()
var state: State


func set_up(game: Node) -> void:
	state = game.state
	game.camera.add_child(beam)
	beam.position = Vector3(0, -.12, 0)
	beam.rotation.x = -.115
	beam.light_color = Color("ffda9d")
	beam.light_specular = .18
	beam.spot_attenuation = .63
	beam.spot_angle_attenuation = 1.28
	sun = game.sun
	sun.shadow_enabled = true
	sun.light_specular = .16
	sun.shadow_blur = 1.35
	sun.shadow_bias = .046
	sun.directional_shadow_max_distance = 55
	sun.directional_shadow_blend_splits = true
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = sky
	env.sky.radiance_size = Sky.RADIANCE_SIZE_64
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.fog_enabled = true
	env.fog_sky_affect = .12
	env.fog_sun_scatter = .095
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.05
	env.tonemap_white = 3.0
	sky.sky_curve = .16
	sky.sun_angle_max = 12
	sky.sun_curve = .13
	game.camera.environment = env
	game.model(self, "distant_ridge", Vector3.ZERO)
	game.model(self, "silent_city", Vector3.ZERO)
	add_child(clouds)
	var rng := RandomNumberGenerator.new()
	rng.seed = 28462
	for i: int in 18:
		var a := i * TAU / 18
		var p := Vector3(sin(a), 0, cos(a)) * rng.randf_range(83, 186)
		p.y = rng.randf_range(35, 73)
		var cloud: Node3D = game.model(clouds, "cirrus", p, rng.randf_range(.81, 1.57))
		cloud.rotation.y = a
		for mesh: MeshInstance3D in cloud.find_children("*", "MeshInstance3D", true, false):
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	illuminate(game.state.clock)


func illuminate(clock: float) -> void:
	if absf(last_clock - clock) < .075:
		return
	last_clock = clock
	var angle := TAU * clock / State.DAY_SECONDS
	var elevation := sin(angle)
	daylight = smoothstep(-.18, .28, elevation)
	beam.visible = daylight < .95
	beam.spot_range = 24.0 if state.driving else 12.0
	beam.spot_angle = 32.0 if state.driving else 45.0
	beam.light_energy = (2.15 if state.driving else 1.25) * (1.0 - daylight)
	var dusk := 1.0 - smoothstep(.0, .53, absf(elevation))
	clouds.rotation.y = angle
	sun.rotation_degrees = Vector3(-12 - 51 * absf(elevation), -96 + 91 * (1 - cos(angle)), 0)
	sun.light_energy = lerpf(.27, .77, daylight)
	sun.light_color = Color("87a8ee").lerp(Color("fff0d8"), daylight).lerp(Color("ff9157"), dusk)
	env.ambient_light_color = Color("7189b2").lerp(Color("d7e4fc"), daylight)
	env.ambient_light_energy = lerpf(.36, .38, daylight)
	var haze := Color("243552").lerp(Color("a3bdd1"), daylight).lerp(Color("e78864"), dusk)
	sky.sky_top_color = Color("080f2a").lerp(Color("16589b"), daylight)
	sky.sky_horizon_color = haze
	sky.ground_horizon_color = haze
	sky.ground_bottom_color = Color("383242")
	sky.sky_energy_multiplier = lerpf(.42, 1.04, daylight)
	env.fog_light_color = haze
	env.fog_density = .0058 + .0028 * (1 - daylight)
	env.fog_light_energy = lerpf(.36, .68, daylight)
