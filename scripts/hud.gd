extends CanvasLayer

const Overlay := preload("res://scripts/field_overlay.gd")
const State := preload("res://scripts/save_system.gd")
const MINT := Color("71edd1")
const CREAM := Color("fff1cd")
const GOLD := Color("ffce69")
const INK := Color("13232bf7")
var overlay := Overlay.new()
var tracker: Label
var prompt: Label
var message: Label
var hint: Label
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


func _ready() -> void:
	add_child(overlay)
	overlay.set_up(get_parent())
	tracker = label_at(self, "", 16, GOLD)
	tracker.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	tracker.position.y = 21
	hint = label_at(self, "", 14)
	hint.position.y = 665
	prompt = label_at(self, "", 18, CREAM)
	prompt.position.y = 464
	prompt.add_theme_stylebox_override("normal", style(Color("0e1922d9"), Color("d4ab72ab"), 6))
	message = label_at(self, "", 18, GOLD)
	for label: Label in [tracker, hint, message]:
		label.add_theme_color_override("font_outline_color", Color("08131ce8"))
		label.add_theme_constant_override("outline_size", 5)
	window = PanelContainer.new()
	add_child(window)
	window.add_theme_stylebox_override("panel", style(INK, GOLD, 18))
	window.custom_minimum_size.x = 520
	rows = VBoxContainer.new()
	rows.add_theme_constant_override("separation", 9)
	window.add_child(rows)
	window.hide()


func refresh(state: State, _haste: float) -> void:
	if state.driving:
		hint.text = "WASD   Drive      Space   Brake      F   Deploy      M   Map"
	elif state.safe():
		hint.text = "E   Use      B   Pack      J   Jobs      M   Map      Esc   Guide"
	else:
		hint.text = "LMB   Strike      RMB   Guard      Shift + LMB   Heavy      Space   Dodge"


func _process(delta: float) -> void:
	for label: Label in [hint, tracker, prompt, message]:
		label.reset_size()
		label.position.x = 640 - label.size.x / 2
	tracker.position.x = 1251 - tracker.size.x
	hint.visible = not window.visible
	tracker.visible = not window.visible
	notice_time -= delta
	message.visible = notice_time > 0
	message.position.y = 20 if window.visible else 157
	prompt.visible = prompt.text != "" and not window.visible
	if window.visible:
		window.reset_size()
		window.position = Vector2(640, 360) - window.size / 2


func popup(value: String, color: Color, at: Vector2) -> void:
	var line := label_at(self, value, 20, color)
	line.add_theme_color_override("font_outline_color", Color("0a101b"))
	line.add_theme_constant_override("outline_size", 5)
	line.reset_size()
	line.position = at - Vector2(line.size.x * .5, 0)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tween := line.create_tween()
	tween.tween_property(line, "position:y", line.position.y - 57, .76)
	tween.parallel().tween_property(line, "modulate:a", 0, .35).set_delay(.41)
	tween.tween_callback(line.queue_free)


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
