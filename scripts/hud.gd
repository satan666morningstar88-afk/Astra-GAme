extends CanvasLayer

const Atlas := preload("res://scripts/atlas.gd")
const Gear := preload("res://scripts/gear.gd")
const State := preload("res://scripts/save_system.gd")
const MINT := Color("71edd1")
const CREAM := Color("fff1cd")
const GOLD := Color("ffce69")
const INK := Color("13232bf7")
var tracker: Label
var fighting: Label
var title: Label
var goods: Label
var status: Label
var hint: Label
var prompt: Label
var message: Label
var pack: Label
var meter: ProgressBar
var life: ProgressBar
var hunger: ProgressBar
var window: PanelContainer
var rows: VBoxContainer
var notice_time: float = 0


func style(color: Color, edge: Color, radius: int = 12) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = color
	s.set_corner_radius_all(radius)
	s.border_color = edge
	s.set_border_width_all(2)
	s.content_margin_left = 14
	s.content_margin_right = 14
	s.content_margin_top = 7
	s.content_margin_bottom = 7
	s.shadow_color = Color(0, 0, 0, .24)
	s.shadow_size = 4
	s.shadow_offset = Vector2(0, 3)
	return s


func label_at(parent: Node, value: String, size: int, color: Color = CREAM) -> Label:
	var l := Label.new()
	parent.add_child(l)
	l.text = value
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func badge(x: float, y: float, size: int, color: Color = CREAM) -> Label:
	var l := label_at(self, "", size, color)
	l.position = Vector2(x, y)
	l.add_theme_stylebox_override("normal", style(INK, Color("557578")))
	return l


func _ready() -> void:
	tracker = badge(0, 76, 16, GOLD)
	fighting = badge(22, 571, 16, MINT)
	title = badge(22, 20, 19, MINT)
	goods = badge(0, 20, 18)
	status = badge(22, 620, 17)
	pack = badge(22, 70, 16)
	hint = badge(0, 650, 16)
	prompt = badge(0, 520, 19, GOLD)
	message = badge(0, 75, 18, GOLD)
	life = bar(Vector2(36, 674), Color("ff8265"))
	hunger = bar(Vector2(183, 674), GOLD)
	meter = bar(Vector2(34, 118), MINT)
	window = PanelContainer.new()
	add_child(window)
	window.add_theme_stylebox_override("panel", style(INK, GOLD, 18))
	window.custom_minimum_size.x = 520
	rows = VBoxContainer.new()
	rows.add_theme_constant_override("separation", 9)
	window.add_child(rows)
	window.hide()


func bar(at: Vector2, color: Color) -> ProgressBar:
	var result := ProgressBar.new()
	add_child(result)
	result.position = at
	result.show_percentage = false
	for key: String in ["background", "fill"]:
		var box := StyleBoxFlat.new()
		box.bg_color = INK if key == "background" else color
		box.set_corner_radius_all(4)
		result.add_theme_stylebox_override(key, box)
	result.size = Vector2(132, 10)
	return result


func refresh(state: State, haste: float) -> void:
	var safe := state.safe()
	var zone := "DRIVING" if state.driving else ("SAFE ZONE" if safe else "WASTELAND")
	var district := Atlas.district(state.position)
	if district >= 0 and not state.driving:
		zone = Atlas.NAMES[district].to_upper()
	title.text = "%s    /    %s   •   %s" % [zone, state.phase(), state.time_label()]
	title.add_theme_color_override("font_color", MINT if safe else Color("ff9b70"))
	goods.text = (
		"1  Medkit  ×%d      2  Stim  ×%d      3  Food  ×%d      ◆  %d G"
		% [
			state.inventory[State.MEDKIT],
			state.inventory[State.STIM],
			state.inventory[State.FOOD],
			state.gold
		]
	)
	status.text = "HP    %3d / 100         Food    %3d / 100" % [state.hp, ceili(state.food)]
	life.value = state.hp
	hunger.value = state.food
	pack.text = "Pack    %d / %d" % [state.cargo.size(), state.capacity()]
	if not safe and not state.driving:
		var offset := state.position - state.base_position
		var angle := wrapi(roundi(atan2(-offset.x, offset.z) * 4 / PI), 0, 8)
		pack.text += (
			"     Home   %s  %dm"
			% [["N", "NE", "E", "SE", "S", "SW", "W", "NW"][angle], roundi(offset.length())]
		)
	meter.value = state.cargo.size() * 100.0 / state.capacity()
	if haste > 0:
		pack.text += "     Sprint   %ds" % ceili(haste)
	hint.text = (
		"WASD   Move     E   Use     B   Bag     M   Map     Esc   Guide"
		if safe
		else "LMB  Swing    RMB  Heavy    Space  Dodge    Q  Swap    E  Use    B  Bag    M  Map"
	)

	if state.driving:
		hint.text = "WASD   Drive     Space   Brake     F   Deploy     M   Map     Esc   Pause"
	elif safe and state.motor_ready():
		hint.text = "WASD   Move     E   Use     F   Drive     B   Bag     M   Map     Esc   Guide"


func combat_info(state: State, chain: int, counter: float, heavy: float, roll: float) -> void:
	fighting.text = ""
	if state.safe() or state.driving:
		return
	var action: String = Gear.NAMES[state.equipped]
	if counter > 0:
		action = "COUNTER   %.1fs" % counter
	elif chain == 2:
		action = "FINISHER"
	elif chain == 1:
		action += "   ×1"
	var ready := "Ready" if heavy <= 0 else "%.1fs" % heavy
	var dodge := "Ready" if roll <= 0 else "%.1fs" % roll
	fighting.text = "%s     Heavy   %s     Roll   %s" % [action, ready, dodge]


func _process(delta: float) -> void:
	var space := not window.visible or window.size.x < 760
	for control: Control in [life, hunger, status, meter, pack]:
		control.visible = space
	tracker.visible = tracker.text != "" and not window.visible
	fighting.visible = fighting.text != "" and not window.visible
	for l: Label in [tracker, fighting, goods, hint, prompt, message, title, status, pack]:
		l.reset_size()
	for l: Label in [tracker, goods, hint]:
		l.position.x = 1258 - l.size.x
	for l: Label in [prompt, message]:
		l.position.x = 640 - l.size.x * .5
	notice_time -= delta
	message.visible = notice_time > 0
	if window.visible:
		var left := title.position.x + title.size.x + 6
		var room := goods.position.x - left - 6
		message.visible = message.visible and message.size.x <= room
		message.position = Vector2(left + (room - message.size.x) / 2, 21)
	else:
		message.position.y = (
			148 if message.position.x + message.size.x > tracker.position.x - 5 else 75
		)
	prompt.visible = prompt.text != "" and not window.visible
	if window.visible:
		window.reset_size()
		window.position = Vector2(640, 360) - window.size / 2


func notice(value: String) -> void:
	message.text = value
	notice_time = 3.5


func menu(value: String) -> void:
	for child: Node in rows.get_children():
		rows.remove_child(child)
		child.queue_free()
	label_at(rows, value, 26, GOLD)
	window.show()


func button(value: String, action: Callable, disabled: bool = false) -> void:
	var b := Button.new()
	b.text = value
	b.disabled = disabled
	b.custom_minimum_size.y = 43
	b.add_theme_font_size_override("font_size", 17)
	b.add_theme_color_override("font_color", CREAM)
	b.add_theme_color_override("font_disabled_color", Color("afbcc2"))
	b.add_theme_stylebox_override("normal", style(Color("294451"), Color("446170"), 8))
	b.add_theme_stylebox_override("hover", style(Color("24675e"), GOLD, 8))
	b.add_theme_stylebox_override("disabled", style(Color("25303e"), Color("303e4d"), 8))
	b.pressed.connect(action)
	rows.add_child(b)
