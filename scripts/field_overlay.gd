extends Control

const Atlas := preload("res://scripts/atlas.gd")
const State := preload("res://scripts/save_system.gd")
const Gear := preload("res://scripts/gear.gd")
const Hero := preload("res://scripts/player.gd")
const Monster := preload("res://scripts/monster.gd")
const PAPER := Color("fff3d7")
const GOLD := Color("ffd087")
const MINT := Color("75ebce")
const RED := Color("fa7155")
const DARK := Color("0b131dde")
const MID := Vector2(640, 360)
const HEADINGS := ["N", "NE", "E", "SE", "S", "SW", "W", "NW"]
var game: Node
var state: State
var hero: Hero
var fight: Node
var heading := 0.0


func set_up(world: Node) -> void:
	game = world
	state = game.state
	hero = game.player
	fight = game.combat
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _process(_delta: float) -> void:
	queue_redraw()


func text_at(
	at: Vector2, value: String, size_px: int, color: Color = PAPER, align: float = .5
) -> void:
	var font := ThemeDB.fallback_font
	var width := font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, size_px).x
	at.x = roundf(at.x - width * align)
	draw_string_outline(
		font, at, value, HORIZONTAL_ALIGNMENT_LEFT, -1, size_px, 4, Color("09111ad1")
	)
	draw_string(font, at, value, HORIZONTAL_ALIGNMENT_LEFT, -1, size_px, color)


func diamond(p: Vector2, r: float, color: Color) -> void:
	var corners := PackedVector2Array(
		[p + Vector2.UP * r, p + Vector2.RIGHT * r, p + Vector2.DOWN * r, p + Vector2.LEFT * r]
	)
	draw_colored_polygon(corners, color)


func shade(top: float, bottom: float, tint: Color) -> void:
	var clear := Color(tint, 0)
	draw_polygon(
		PackedVector2Array(
			[Vector2(0, top), Vector2(1280, top), Vector2(1280, bottom), Vector2(0, bottom)]
		),
		PackedColorArray([tint, tint, clear, clear])
	)


func _draw() -> void:
	if game == null:
		return
	if game.hud.window.visible:
		draw_rect(Rect2(0, 0, 1280, 720), Color("080d16a6"))
		return
	shade(0, 137, Color("070e1bba"))
	shade(720, 548, Color("070e1bd9"))
	heading = atan2(hero.basis.z.x, -hero.basis.z.z)
	compass()
	vitals()
	if not state.driving:
		encounter()
		reticle()


func bearing(offset: Vector3) -> float:
	return wrapf(atan2(offset.x, -offset.z) - heading, -PI, PI)


func marker(offset: Vector3, color: Color, height: float) -> void:
	var angle := bearing(offset)
	var p := Vector2(640 + clampf(angle * 135, -199, 199), height)
	diamond(p, 8, DARK)
	diamond(p, 6, color)
	diamond(p, 2, DARK)
	if absf(angle) > 1.49:
		var step := Vector2.RIGHT * signf(angle) * 8
		draw_line(p + step + Vector2.UP * 4, p + step * 1.6, color, 2, true)
		draw_line(p + step + Vector2.DOWN * 4, p + step * 1.6, color, 2, true)


func compass() -> void:
	draw_line(Vector2(419, 46), Vector2(861, 46), Color("1a222bcb"), 4)
	draw_line(Vector2(419, 46), Vector2(861, 46), Color("e4ce9c"), 1.5, true)
	for side: int in [-1, 1]:
		diamond(Vector2(640 + side * 222, 46), 4, GOLD)
	for i: int in 32:
		var angle := wrapf(i * TAU / 32 - heading, -PI, PI)
		if absf(angle) > 1.55:
			continue
		var x := 640 + angle * 135
		draw_line(Vector2(x, 46), Vector2(x, 39 if i % 4 == 0 else 43), PAPER, 1.25, true)
		if i % 4 == 0:
			text_at(Vector2(x, 33), HEADINGS[i / 4], 17 if i % 8 == 0 else 13)
	draw_colored_polygon(
		PackedVector2Array([Vector2(635, 53), Vector2(645, 53), Vector2(640, 59)]), PAPER
	)
	if not state.safe() and not state.driving:
		marker(state.base_position - state.position, MINT, 55)
	var point: Vector3 = game.field.waypoint()
	if point.is_finite():
		marker(point - state.position, GOLD, 44)


func gauge(pos: Vector2, width: float, ratio: float, color: Color) -> void:
	draw_rect(Rect2(pos - Vector2(2, 2), Vector2(width + 4, 11)), DARK)
	draw_rect(Rect2(pos, Vector2(width, 7)), Color("4c4742"))
	var fill := width * clampf(ratio, 0, 1)
	draw_rect(Rect2(pos, Vector2(fill, 7)), color)
	draw_line(pos, pos + Vector2(fill, 0), color.lightened(.4), 1)
	for x: float in [pos.x - 3, pos.x + width + 3]:
		diamond(Vector2(x, pos.y + 3), 5, DARK)
		diamond(Vector2(x, pos.y + 3), 2.6, GOLD)


func vitals() -> void:
	var safe := state.safe()
	var zone := "CARAVAN" if state.driving else ("SAFE ZONE" if safe else "WASTELAND")
	var town := Atlas.district(state.position)
	if town >= 0:
		zone = Atlas.NAMES[town].to_upper()
	diamond(Vector2(34, 33), 7, MINT if safe else GOLD)
	text_at(Vector2(51, 40), zone, 20, PAPER, 0)
	text_at(Vector2(29, 66), state.phase() + "    /    " + state.time_label(), 16, GOLD, 0)
	var pack := "Pack  %d/%d" % [state.cargo.size(), state.capacity()]
	if not safe and not state.driving:
		pack += "     Home  %d m" % roundi(state.position.distance_to(state.base_position))
	if hero.haste > 0:
		pack += "     Haste  %ds" % ceili(hero.haste)
	text_at(Vector2(29, 91), pack, 15, MINT, 0)
	gauge(Vector2(34, 100), 147, float(state.cargo.size()) / state.capacity(), MINT)
	text_at(Vector2(29, 631), "Health   %d" % state.hp, 16, PAPER, 0)
	text_at(Vector2(263, 631), "Food   %d" % ceili(state.food), 15, GOLD, 1)
	gauge(Vector2(34, 642), 226, state.hp * .01, RED)
	gauge(Vector2(34, 665), 226, hero.stamina * .01, MINT if hero.stamina >= 18 else GOLD)
	text_at(Vector2(29, 696), "Stamina   %d" % ceili(hero.stamina), 15, MINT, 0)
	if not safe and not state.driving:
		var status: String = Gear.NAMES[state.equipped]
		if fight.guard_break > 0:
			status = "Guard broken"
		elif fight.counter > 0:
			status = "Counter    %.1f s" % fight.counter
		elif hero.guarding:
			status = "Guard    /    LMB to bash"
		elif fight.chain == 2:
			status = "Finishing strike ready"
		text_at(Vector2(1250, 631), status, 18, GOLD, 1)
		var heavy := "Ready" if fight.heavy_delay <= 0 else "%.1f s" % fight.heavy_delay
		if hero.stamina < 32:
			heavy = "Tired"
		var dodge := "Ready" if hero.cooldown <= 0 else "%.1f s" % hero.cooldown
		if hero.stamina < 18:
			dodge = "Tired"
		text_at(Vector2(1250, 661), "Heavy   %s      Dodge   %s" % [heavy, dodge], 15, PAPER, 1)
	text_at(
		Vector2(1250, 693),
		(
			"1  Med ×%d     2  Stim ×%d     3  Food ×%d     %d G"
			% [
				state.inventory[State.MEDKIT],
				state.inventory[State.STIM],
				state.inventory[State.FOOD],
				state.gold
			]
		),
		15,
		PAPER,
		1
	)


func reticle() -> void:
	if fight.hurt_flash > 0:
		var color := Color(RED, fight.hurt_flash * 1.26)
		shade(0, 205, color)
		shade(720, 515, color)
		alert(fight.incoming, RED, 67)
	if fight.guarded_flash > 0:
		draw_arc(MID, 32, -PI * .82, PI * .12, 32, MINT, 2.5, true)
	var gap := 6.0 + hero.walking * 2
	for i: int in 4:
		var axis := Vector2.RIGHT.rotated(i * PI / 2)
		draw_line(MID + axis * gap, MID + axis * (gap + 6), DARK, 3.5, true)
		draw_line(MID + axis * gap, MID + axis * (gap + 6), PAPER, 1.5, true)
		if fight.hit_flash > 0:
			var slash := axis.rotated(PI / 4)
			draw_line(MID + slash * 12, MID + slash * 22, fight.hit_color, 3, true)
	diamond(MID, 2.2, GOLD if hero.guarding else PAPER)
	if fight.charge > 0:
		draw_arc(
			MID, 20, -PI * .5, TAU * (1 - fight.charge / fight.WINDUP) - PI * .5, 42, GOLD, 3, true
		)


func alert(offset: Vector3, color: Color, radius: float) -> void:
	var angle := bearing(offset) - PI * .5
	draw_arc(MID, radius, angle - .19, angle + .19, 18, DARK, 6, true)
	draw_arc(MID, radius, angle - .19, angle + .19, 18, color, 3, true)


func encounter() -> void:
	if state.safe():
		return
	var best := .0
	var target: Monster
	for foe: Monster in game.field.monsters:
		var offset := foe.position - state.position
		if (
			offset.length_squared() > 144
			or not game.field.towns.clear_line(state.position, foe.position)
		):
			continue
		var distance := offset.length()
		var angle := absf(bearing(offset))
		if foe.windup > 0:
			alert(offset, GOLD if foe.windup <= .21 else RED, 47)
		if angle > 1.07:
			continue
		var score := 1.28 - angle - distance * .04 + (.4 if foe.windup > 0 else 0.0)
		if score > best:
			best = score
			target = foe
	if not target:
		return
	var kind := target.kind
	var label: String = Monster.NAMES[kind]
	if target.stunned > 0:
		label += "    /    Stunned"
	text_at(Vector2(640, 85), label, 18)
	gauge(Vector2(517, 96), 246, float(target.hp) / Monster.HEALTH[kind], RED)
	if target.windup > 0:
		var ratio: float = 1.0 - target.windup / Monster.WINDUP[kind]
		gauge(Vector2(557, 114), 166, ratio, GOLD)
		text_at(Vector2(640, 145), Monster.ACTION[kind], 15, GOLD)
