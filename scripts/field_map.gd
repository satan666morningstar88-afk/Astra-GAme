extends Control

const Atlas := preload("res://scripts/atlas.gd")
const Gear := preload("res://scripts/gear.gd")
const State := preload("res://scripts/save_system.gd")
const World := preload("res://scripts/wasteland.gd")
const Trader := preload("res://scripts/field_trader.gd")
const Hud := preload("res://scripts/hud.gd")
const CENTER := Vector2(253, 205)
const SCALE := 2.4
var field: World
var state: State


func _init(world: World) -> void:
	field = world
	state = field.state
	custom_minimum_size = Vector2(875, 410)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var hud: Hud = field.game.hud
	for i: int in Atlas.CENTERS.size():
		var button := Button.new()
		add_child(button)
		button.position = Vector2(505, 42 + i * 48)
		button.size = Vector2(350, 42)
		button.add_theme_font_size_override("font_size", 16)
		button.add_theme_color_override("font_color", Atlas.COLORS[i])
		button.add_theme_stylebox_override("normal", hud.style(Color("253a44"), Color("49626a"), 7))
		button.add_theme_stylebox_override("hover", hud.style(Color("2d4855"), Atlas.COLORS[i], 7))
		button.pressed.connect(pin.bind(i))
		button.tooltip_text = Atlas.RELICS[i] + "    /    " + Atlas.EFFECTS[i]
	labels()


func labels() -> void:
	for i: int in Atlas.CENTERS.size():
		var button := get_child(i) as Button
		var status := "Fuses   %d/2" % state.atlas.fuses(i)
		if state.atlas.fuses(i) == 2:
			status = "Vault online"
		if state.atlas.empty(i, Atlas.VAULT):
			status = "Searched"
		var prefix := "◆    " if i == state.atlas.pin else ""
		button.text = "%s%s     /     %s" % [prefix, Atlas.NAMES[i], status]


func pin(index: int) -> void:
	state.atlas.pin = index if state.atlas.pin != index else -1
	state.save()
	field.game.menus.journal.update_tracker()
	labels()
	queue_redraw()


func chart(p: Vector3) -> Vector2:
	return CENTER + Vector2(p.x, p.z) * SCALE


func caption(point: Vector2, value: String, color: Color, size_px: int = 16) -> void:
	draw_string(ThemeDB.fallback_font, point, value, HORIZONTAL_ALIGNMENT_LEFT, -1, size_px, color)


func _draw() -> void:
	var extent := Vector2(State.LIMIT.x, State.LIMIT.z) * SCALE
	var bounds := Rect2(CENTER - extent, extent * 2)
	draw_rect(bounds, Color("101d23"))
	for x: int in range(-12, 13):
		var road := x == 0 or absi(x) == 9
		var col := Color("46535a") if road else Color("203039")
		draw_line(
			chart(Vector3(x * 8, 0, -State.LIMIT.z)),
			chart(Vector3(x * 8, 0, State.LIMIT.z)),
			col,
			5 if road else 1
		)
	for z: int in range(-10, 11):
		var road := z == 0 or absi(z) == 7
		var col := Color("46535a") if road else Color("203039")
		draw_line(
			chart(Vector3(-State.LIMIT.x, 0, z * 8)),
			chart(Vector3(State.LIMIT.x, 0, z * 8)),
			col,
			5 if road else 1
		)
	draw_rect(bounds, Color("839699"), false, 1)
	if state.driving:
		draw_rect(bounds.grow(-8 * SCALE), Hud.MINT, false, 1.5)
		for routes: Array in Trader.ROUTES:
			for site: Vector3 in routes:
				draw_circle(chart(site), 12 * SCALE, Color("ee854347"))
	else:
		var home := chart(state.base_position)
		draw_circle(home, state.radius() * SCALE, Color("26695d"))
		draw_arc(home, state.radius() * SCALE, 0, TAU, 56, Hud.MINT, 1.5, true)
		caption(home + Vector2(-16, -8), "BASE", Hud.MINT, 12)
	caption(Vector2(30, 33), "N ↑", Color.WHITE)
	draw_towns()
	draw_local()
	draw_traders()
	var goal := field.waypoint()
	if goal.is_finite():
		draw_arc(chart(goal), 13, 0, TAU, 36, Color.WHITE, 2, true)
	draw_circle(chart(state.position), 7, Color("0a1f21"))
	draw_circle(chart(state.position), 5, Hud.MINT)


func draw_towns() -> void:
	caption(Vector2(507, 28), "TOWNS     /     Select to pin or clear", Hud.GOLD)
	for i: int in Atlas.CENTERS.size():
		var town := chart(Atlas.CENTERS[i])
		var hue: Color = Atlas.COLORS[i]
		if state.driving:
			var r := Atlas.PARK_RADIUS * SCALE
			draw_rect(Rect2(town - Vector2.ONE * r, Vector2.ONE * r * 2), Color("ed844a43"))
		for j: int in Atlas.ROOMS_PER_TOWN:
			var p := chart(Atlas.site(i, j))
			var box := Rect2(p - Vector2(12, 10), Vector2(24, 20))
			draw_rect(box, Color("202e35"))
			draw_rect(box, hue, false, 1.6)
			var glyph := "V" if j == Atlas.VAULT else "+"
			if state.atlas.empty(i, j):
				glyph = "–"
			caption(p + Vector2(-5, 5), glyph, hue, 14)
		var pos := town + Vector2(-41, -39)
		if i == Atlas.NORTHSTAR:
			pos = town + Vector2(-129, 5)
		elif i == Atlas.MOSSBANK:
			pos = town + Vector2(47, 5)
		draw_rect(Rect2(pos - Vector2(3, 15), Vector2(88, 20)), Color("101d23ef"))
		caption(pos, Atlas.NAMES[i], hue, 15)


func draw_local() -> void:
	for supply: World.Supply in field.supplies:
		if supply.visible and supply.position.distance_to(state.position) < 15:
			draw_circle(chart(supply.position), 2.2, Color("b6c7c1"))
	for enemy: World.Monster in field.monsters:
		if enemy.position.distance_to(state.position) < 15:
			draw_circle(chart(enemy.position), 3.5, Color("fc7456"))
	for drop: Gear.Drop in state.drops:
		if not state.driving and not drop.uncovered(state.base_position):
			continue
		var cache := drop.source == Gear.CACHE
		if cache or drop.location.distance_to(state.position) < 15:
			var width := 9.0 if cache else 6.5
			var tile := Rect2(chart(drop.location) - Vector2.ONE * width / 2, Vector2.ONE * width)
			draw_rect(tile.grow(1.2), Color("0a1f21"))
			draw_rect(tile, Gear.COLORS[Gear.TIER[drop.weapon]])
	caption(Vector2(507, 246), "+   Store        V   Vault        –   Searched", Hud.CREAM, 15)
	draw_circle(Vector2(514, 389), 5, Hud.MINT)
	caption(Vector2(526, 394), "You", Hud.MINT, 15)
	draw_circle(Vector2(583, 389), 4, Color("fc7456"))
	caption(Vector2(595, 394), "Threat", Color("fc7456"), 15)
	draw_circle(Vector2(671, 389), 3, Color("b6c7c1"))
	caption(Vector2(682, 394), "Supplies", Color("b6c7c1"), 15)
	draw_rect(Rect2(764, 385, 8, 8), Gear.COLORS[1])
	caption(Vector2(780, 394), "Loot", Gear.COLORS[1], 15)


func draw_traders() -> void:
	for trader: Trader in field.traders:
		var n := trader.kind
		var pos := chart(trader.position)
		var marker := str(n + 1) if not trader.hidden else "?"
		if trader.hidden:
			var sector := pos.snapped(Vector2(22, 22))
			draw_arc(sector, 17, 0, TAU, 36, Hud.GOLD, 1.4, true)
			caption(sector + Vector2(-4, 5), marker, Hud.GOLD)
		else:
			draw_circle(pos, 9, Hud.GOLD)
			caption(pos + Vector2(-4, 5), marker, Color("122426"), 13)
		var origin := Vector2(507, 276 + n * 32)
		caption(origin, marker + "   " + Trader.NAMES[n], Hud.GOLD)
		caption(origin + Vector2(137, 0), trader.clue, Color("b3c7c5"), 15)
