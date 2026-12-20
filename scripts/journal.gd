extends RefCounted

const Atlas := preload("res://scripts/atlas.gd")
const State := preload("res://scripts/save_system.gd")
const Radio := preload("res://scripts/radio.gd")
const Trader := preload("res://scripts/field_trader.gd")
const Hud := preload("res://scripts/hud.gd")
const World := preload("res://scripts/wasteland.gd")
const REQUEST := [
	"“We left a call sign inside every highway lockbox.\nFind two and I can raise the courier crew.”",
	"“The Blighted spit right through our drone seals.\nBring me two samples. I can make a coating.”",
	"“I got the relay talking for about six seconds.\nBring a power cell and we can keep it talking.”"
]
const THANKS := [
	"“Heard my sister on the air tonight. First time in a year.”",
	"“The new coating held. Even the paint survived.”",
	"“Hear that hum? That’s fifty miles of highway talking.”"
]
const STEPS := [
	"Look for squares on the map and press E beside a lockbox.",
	"Defeat the Blighted and press E to search their satchels.",
	"Craft a power cell from 1 core and 1 scrap at the workbench."
]
var game: Node
var state: State
var hud: Hud
var field: World
var radio: Radio


func _init(world: Node) -> void:
	game = world
	state = world.state
	hud = world.hud
	field = world.field
	radio = state.radio


func ready(kind: int) -> bool:
	return radio.ready(kind, state.inventory[State.CELL])


func assignment(kind: int) -> String:
	if radio.learned[kind]:
		return "Ally    /    " + Radio.PERKS[radio.learned[kind]]
	if ready(kind):
		return "Meet %s    /    %s" % [Radio.CREW[kind], field.traders[kind].clue]
	return (
		"%s    %d / %d"
		% [
			Radio.GOALS[kind],
			radio.progress(kind, state.inventory[State.CELL]),
			Radio.REQUIRE[kind]
		]
	)


func update_tracker() -> void:
	var town := state.atlas.pin
	if town != -1:
		var point := field.waypoint()
		var offset := point - state.position
		var n := wrapi(roundi(atan2(offset.x, -offset.z) * 4 / PI), 0, 8)
		var fuses := state.atlas.fuses(town)
		var action := "Search both stores   %d / 2" % fuses if fuses < 2 else "Vault online"
		if state.atlas.empty(town, Atlas.VAULT):
			action = "Vault searched"
		hud.tracker.text = (
			"[M]   %s    %s %dm\n%s"
			% [
				Atlas.NAMES[town],
				["N", "NE", "E", "SE", "S", "SW", "W", "NW"][n],
				roundi(offset.length()),
				action
			]
		)
		return
	var kind := radio.tracked
	if kind < 0:
		var status := "Returns at dawn" if radio.dispatched else "[R]   Send pack home"
		hud.tracker.text = "[J]   Courier online     /     " + status
		return
	var point := field.radio_waypoint()
	var suffix := ""
	if point.is_finite():
		var offset := point - state.position
		var index := wrapi(roundi(atan2(offset.x, -offset.z) * 4 / PI), 0, 8)
		suffix = (
			"     %s  %dm"
			% [["N", "NE", "E", "SE", "S", "SW", "W", "NW"][index], roundi(offset.length())]
		)
		if offset.length() < 1:
			suffix = "     Nearby"
	elif not ready(kind):
		suffix = "     Deploy" if state.driving else "     At dawn"
	else:
		suffix = "     Search area [M]"
	hud.tracker.text = "[J]    " + Radio.JOBS[kind] + suffix + "\n" + assignment(kind)


func overview() -> void:
	hud.label_at(hud.rows, "Courier network     •     %d / 3 allies" % radio.allies(), 19, Hud.MINT)
	var tip := "Help all three to send your pack home once between dawns.\n"
	tip += "Every job counts while you explore. Pick one to track."
	if radio.allies() == 3:
		tip = "Press R on foot to send materials home once between dawns.\n"
		tip += "Visit any ally to change your training."
	hud.label_at(hud.rows, tip, 17)
	for kind: int in Radio.CREW.size():
		var prefix := "◆   " if kind == radio.tracked else ""
		hud.button(
			(
				prefix
				+ Radio.JOBS[kind]
				+ "    /    "
				+ Radio.CREW[kind]
				+ " the "
				+ Trader.NAMES[kind].to_lower()
			),
			detail.bind(kind)
		)
		hud.label_at(hud.rows, assignment(kind), 16, Hud.MINT if ready(kind) else Hud.CREAM)


func detail(kind: int) -> void:
	var trader := field.traders[kind]
	var ally := radio.learned[kind] != Radio.NONE
	var here := trader.nearby(state)
	hud.menu(Radio.JOBS[kind] + "    /    " + Radio.CREW[kind])
	hud.label_at(hud.rows, THANKS[kind] if ally else REQUEST[kind], 17)
	hud.label_at(hud.rows, assignment(kind), 18, Hud.MINT)
	if not ready(kind):
		hud.label_at(hud.rows, STEPS[kind], 16)
	if not ally:
		hud.label_at(
			hud.rows,
			"Ally reward     •     Save 2 G per purchase and learn one skill",
			16,
			Hud.GOLD
		)
		if kind == Radio.SCRAPPER:
			hud.label_at(hud.rows, "Choosing a skill hands over 1 power cell.", 16)
		var active_pin := kind == radio.tracked and state.atlas.pin < 0
		hud.button(
			"Tracking on map" if active_pin else "Track job on map", track.bind(kind), active_pin
		)
	else:
		hud.label_at(
			hud.rows, "Ally    •    Save 2 G per purchase. Retrain here for free.", 16, Hud.GOLD
		)
	if not here and ready(kind):
		hud.label_at(
			hud.rows,
			"Visit %s at the %s to train." % [Radio.CREW[kind], trader.clue.to_lower()],
			16
		)
	for perk: int in Radio.OFFERS[kind]:
		var active := perk == radio.learned[kind]
		var prefix := "Active    /    " if active else ""
		hud.button(
			prefix + Radio.PERKS[perk] + "    •    " + Radio.EFFECT[perk],
			train.bind(trader, perk),
			not here or active or not ready(kind)
		)
	if here:
		hud.button("Trade with " + Radio.CREW[kind], game.menus.trade.bind(trader))
	hud.button("All radio jobs", game.menus.open.bind("Radio jobs"))
	game.menus.close_button()


func track(kind: int) -> void:
	if radio.learned[kind]:
		return
	state.atlas.pin = -1
	radio.tracked = kind
	state.save()
	update_tracker()
	hud.window.hide()


func train(trader: Trader, perk: int) -> void:
	var count := radio.allies()
	if not trader.train(state, perk):
		return
	state.save()
	game.sound("upgrade")
	if count < 3 and radio.allies() == 3:
		hud.notice("Courier online   •   R sends materials home")
	else:
		hud.notice(Radio.PERKS[perk] + " active")
	update_tracker()
	detail(trader.kind)
