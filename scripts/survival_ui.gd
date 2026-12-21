extends RefCounted

const Atlas := preload("res://scripts/atlas.gd")
const Gear := preload("res://scripts/gear.gd")
const State := preload("res://scripts/save_system.gd")
const Hud := preload("res://scripts/hud.gd")
const Trader := preload("res://scripts/field_trader.gd")
const Map := preload("res://scripts/field_map.gd")
const Journal := preload("res://scripts/journal.gd")
const Radio := preload("res://scripts/radio.gd")
const GUIDE := """Move with WASD and turn with the mouse.
Follow the gold compass marker to your goal. Mint points home.

Hold left click to strike three times or gather supplies.
Shift + left click unleashes a heavy sweep.
Hold right click to block in front. Left click while blocking to bash.
Raise your shield or dodge with Space as the warning turns gold.
You have two seconds to counter. Release your guard to strike.
Save stamina for defense. An exhausted guard can break.

E interacts or loots. Q switches weapons. B opens your pack.
J shows radio jobs. M opens the map. Eat with 3.
Return to the beacons to store materials and heal.
Install the drivetrain, then press F at base to drive."""
const EFFECTS := {
	State.FOOD: "Restore food",
	State.MEDKIT: "+45 health",
	State.STIM: "Sprint for 14 s",
	State.BLADE: "Trade with survivor crews",
	State.CELL: "High-value trade goods"
}
var journal: Journal
var game: Node
var state: State
var hud: Hud


func _init(world: Node) -> void:
	game = world
	journal = Journal.new(world)
	hud = world.hud
	state = world.state


func close_button() -> void:
	hud.button("Close    [Esc]", hud.window.hide)


func open(panel: String) -> void:
	hud.refresh(state, game.player.haste)
	hud.menu(panel)
	match panel:
		"Base upgrades":
			construction()
		"Workbench":
			crafting()
		"Radio jobs":
			journal.overview()
		"Inventory":
			inventory()
		"Relics":
			relics()
		"Armory":
			armory()
		"Campfire":
			var note := "Sleep to heal. Monsters and traders return at dawn."
			hud.label_at(hud.rows, note, 17)
			hud.button("Sleep until morning", game.rest)
		"Field map":
			hud.rows.add_child(Map.new(game.field))
			var note := "White ring marks your target. Search both stores in a town to power its vault."
			if state.driving:
				note = "Deploy inside the green border, clear of orange zones and buildings."
			elif state.contacts.is_empty() and state.atlas.pin < 0:
				note = "Yellow circle marks a hidden trader. Select a town to track its stores and vault."
			hud.label_at(hud.rows, note, 16)
		"Survival guide":
			hud.label_at(hud.rows, GUIDE, 17)
			hud.button("Save & quit", game.quit_game)
	close_button()


func inventory() -> void:
	hud.label_at(
		hud.rows,
		"Stored at base      /      In pack   %d of %d" % [state.cargo.size(), state.capacity()],
		18,
		Hud.GOLD
	)
	for item: int in State.RAW:
		hud.label_at(
			hud.rows,
			(
				"%s     %d   /   %d"
				% [State.ITEMS[item], state.inventory[item], state.cargo.count(item)]
			),
			17
		)
	hud.label_at(hud.rows, "Carried supplies and trade goods", 18, Hud.GOLD)
	for item: int in [State.FOOD, State.MEDKIT, State.STIM, State.BLADE, State.CELL]:
		hud.label_at(hud.rows, "%s    × %d" % [State.ITEMS[item], state.inventory[item]], 17)

	hud.button("Armory    /    " + Gear.NAMES[state.equipped], open.bind("Armory"))

	var name: String = (
		Atlas.RELICS[state.atlas.equipped] if state.atlas.equipped >= 0 else "None equipped"
	)
	hud.button("Relics    /    " + name, open.bind("Relics"))


func relics() -> void:
	var line := "Search both stores in a town to power its vault."
	hud.label_at(hud.rows, line, 17)
	for i: int in Atlas.CENTERS.size():
		var found := state.atlas.connected(i, Atlas.VAULT)
		var active := i == state.atlas.equipped
		var action := "Equipped" if active else ("Equip" if found else "Undiscovered")
		hud.label_at(hud.rows, Atlas.NAMES[i] + "   •   " + Atlas.EFFECTS[i], 16, Atlas.COLORS[i])
		hud.button(Atlas.RELICS[i] + "    /    " + action, wear.bind(i), active or not found)
	hud.button("Back to inventory", open.bind("Inventory"))


func wear(index: int) -> void:
	if not state.atlas.connected(index, Atlas.VAULT):
		return
	state.atlas.equipped = index
	state.save()
	game.sound("craft")
	open("Relics")


func armory() -> void:
	hud.label_at(hud.rows, "Find weapons in highway caches and monster loot.", 17)
	for i: int in Gear.NAMES.size():
		var info := (
			"%s    •    %d damage     %.2f m     %.2f s per swing"
			% [
				Gear.QUALITY[Gear.TIER[i]],
				Gear.DAMAGE[i],
				Gear.REACH[i],
				Gear.DELAY[i] / (1 + .2 * state.levels[1])
			]
		)
		hud.label_at(hud.rows, info, 16, Gear.COLORS[Gear.TIER[i]])
		var action := "Equip" if i in state.weapons else "Undiscovered"
		if state.equipped == i:
			action = "Equipped"
		hud.button(
			Gear.NAMES[i] + "    /    " + action,
			equip.bind(i),
			i not in state.weapons or state.equipped == i or state.driving
		)
	hud.button("Back to inventory", open.bind("Inventory"))


func equip(weapon: int) -> void:
	game.loot.equip(weapon)
	open("Armory")


func cost_text(required: Dictionary) -> String:
	var pieces := PackedStringArray()
	for item: int in required:
		var name: String = State.ITEMS[item].to_lower()
		if required[item] == 1:
			name = name.trim_suffix("s")
		pieces.append("%d %s" % [required[item], name])
	return "  +  ".join(pieces)


func storage() -> void:
	hud.label_at(
		hud.rows,
		(
			"Timber  %d     Scrap  %d     Herbs  %d     Cores  %d"
			% [
				state.inventory[State.WOOD],
				state.inventory[State.SCRAP],
				state.inventory[State.HERB],
				state.inventory[State.CORE]
			]
		),
		17,
		Hud.GOLD
	)


func construction() -> void:
	storage()
	for i: int in State.BUILDS.size():
		var required := state.cost(i)
		var level := state.levels[i]
		var limit: int = State.MAX_TIERS[i]
		var full := level >= limit
		hud.button(
			(
				"%s    %d/%d      •      %s"
				% [State.BUILDS[i], level, limit, "Complete" if full else cost_text(required)]
			),
			build.bind(i),
			full or not state.can_pay(required)
		)
		hud.label_at(hud.rows, State.BENEFITS[i], 15, Color("acdacf"))


func build(i: int) -> void:
	if not state.upgrade(i):
		return
	game.sound("upgrade")
	game.refresh_base()
	state.save()
	hud.notice(
		(
			"Drivetrain ready   •   Press F at base"
			if i == State.MOTOR
			else "Built %s   •   Tier %d" % [State.BUILDS[i], state.levels[i]]
		)
	)
	open("Base upgrades")


func crafting() -> void:
	storage()
	for item: int in State.RECIPES:
		var recipe: Dictionary = State.RECIPES[item]
		hud.button(
			(
				"%s    × %d      •      %s"
				% [State.ITEMS[item], state.inventory[item], cost_text(recipe)]
			),
			craft.bind(item),
			not state.can_pay(recipe)
		)
		var effect: String = EFFECTS[item]
		if item == State.MEDKIT and Radio.TRIAGE in state.radio.learned:
			effect = "+65 health"
		hud.label_at(hud.rows, effect, 15, Color("acdacf"))


func craft(item: int) -> void:
	if state.craft(item):
		state.save()
		game.sound("craft")
		hud.notice("+1 " + State.ITEMS[item])
		open("Workbench")


func trade(trader: Trader) -> void:
	hud.refresh(state, game.player.haste)
	var kind := trader.kind
	hud.menu(Radio.CREW[kind] + "    /    " + Trader.NAMES[kind])
	var caption: String = "Radio job    /    " + Radio.JOBS[kind]
	if state.radio.learned[kind]:
		caption = "Ally    •    Save 2 G per purchase    /    Retrain"
	elif journal.ready(kind):
		caption = "Complete job    /    Choose a skill"
	hud.button(caption, journal.detail.bind(kind))
	hud.label_at(
		hud.rows,
		"◆  %d gold     •     Pack   %d / %d" % [state.gold, state.cargo.size(), state.capacity()],
		19,
		Hud.GOLD
	)
	var selling := false
	for i: int in Trader.DEALS[kind].size():
		var deal: Array = Trader.DEALS[kind][i]
		var item: int = deal[0]
		var price := trader.price_for(state, i)
		if not selling and price < 0:
			selling = true
			hud.label_at(hud.rows, "Sell from your pack or trade goods", 16)
		var text := (
			"%s   %d × %s      /      %d G      •      Have %d"
			% [
				"Sell" if selling else "Buy",
				deal[1],
				State.ITEMS[item],
				absi(price),
				trader.owned(state, item)
			]
		)
		hud.button(text, transaction.bind(trader, i), not trader.available(state, i))
	close_button()


func transaction(trader: Trader, index: int) -> void:
	if trader.exchange(state, index):
		state.save()
		game.sound("coin_sell")
		var amount := -trader.price_for(state, index)
		hud.notice("%+d gold" % amount)
		trade(trader)
