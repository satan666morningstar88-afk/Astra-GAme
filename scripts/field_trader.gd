extends Node3D

const Radio := preload("res://scripts/radio.gd")
const State := preload("res://scripts/save_system.gd")
const NAMES := ["Outfitter", "Medic", "Scrapper"]
const MODELS := ["outfitter", "medic", "scrapper"]
const ROUTES := [
	[Vector3(17, 0, -1.5), Vector3(20, 0, 1.5)],
	[Vector3(-23, 0, -14), Vector3(-17, 0, 19)],
	[Vector3(10, 0, 24), Vector3(27, 0, -17)]
]
const CLUES := [
	["East highway", "East highway"],
	["Northwest clinic", "Southwest clinic"],
	["Southern scrapyard", "Northeast scrapyard"]
]
# [item, bundle size, gold paid by the survivor]. Negative prices are sales.
const DEALS := [
	[[State.FOOD, 2, 8], [State.WOOD, 3, 11], [State.CELL, 1, -35], [State.BLADE, 1, -14]],
	[[State.MEDKIT, 1, 10], [State.STIM, 1, 8], [State.HERB, 2, 6], [State.CORE, 1, -13]],
	[[State.SCRAP, 3, 12], [State.WOOD, 2, 7], [State.BLADE, 1, -18], [State.CELL, 1, -42]]
]

var kind: int
var hidden: bool
var survivor: Node3D
var display_name: Label3D
var clue: String


func set_up(game: Node, index: int, state: State) -> void:
	kind = index
	var route := int(state.alternate_route)
	position = ROUTES[kind][route]
	clue = CLUES[kind][route]
	var concealed := kind == state.hidden_trader
	hidden = concealed and not state.contacts.has(kind)
	game.model(self, "barrels", Vector3(-1.4, 0, -1.4), .82)
	game.model(self, "relic_chest", Vector3(1.3, 0, -1.4), .92)
	survivor = game.model(self, MODELS[kind], Vector3.ZERO)
	game.light(survivor, Color("ffbd66"), 3.0)
	display_name = game.tag(survivor, Radio.CREW[kind] + "   /   " + NAMES[kind], 2.9)
	display_name.modulate = Color("ffde81")
	survivor.visible = not hidden


func discover(state: State) -> bool:
	var distance := position.distance_to(state.position)
	if hidden and distance <= 4.5 + state.levels[3]:
		hidden = false
		state.contacts.append(kind)
		survivor.show()
		return true
	return false


func nearby(state: State) -> bool:
	return (
		not state.driving
		and not hidden
		and state.position.distance_to(position) <= 3.0
		and not state.safe()
	)


func train(state: State, perk: int) -> bool:
	var radio := state.radio
	if not nearby(state) or perk not in Radio.OFFERS[kind] or radio.learned[kind] == perk:
		return false
	if not radio.ready(kind, state.inventory[State.CELL]):
		return false
	if kind == Radio.SCRAPPER and radio.learned[kind] == Radio.NONE:
		state.inventory[State.CELL] -= 1
	radio.learned[kind] = perk
	radio.advance_track()
	return true


func price_for(state: State, index: int) -> int:
	var price: int = DEALS[kind][index][2]
	if price > 0 and state.radio.learned[kind] != Radio.NONE:
		return maxi(1, price - 2)
	return price


func available(state: State, index: int) -> bool:
	if not nearby(state):
		return false
	var deal: Array = DEALS[kind][index]
	var item: int = deal[0]
	var amount: int = deal[1]
	var price := price_for(state, index)
	if price < 0:
		return owned(state, item) >= amount
	return (
		state.gold >= price
		and (item not in State.RAW or state.cargo.size() + amount <= state.capacity())
	)


func owned(state: State, item: int) -> int:
	return state.cargo.count(item) if item in State.RAW else state.inventory[item]


func exchange(state: State, index: int) -> bool:
	if not available(state, index):
		return false
	var deal: Array = DEALS[kind][index]
	var item: int = deal[0]
	var amount: int = deal[1]
	var price := price_for(state, index)
	if price > 0:
		state.receive(item, amount)
	elif item in State.RAW:
		for n: int in amount:
			state.cargo.erase(item)
	else:
		state.inventory[item] -= amount
	state.gold -= price
	return true
