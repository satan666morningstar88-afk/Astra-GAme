extends RefCounted

enum { KILN, NORTHSTAR, MOSSBANK, DRY_WELLS }
const CENTERS := [Vector3(72, 0, 0), Vector3(0, 0, -56), Vector3(0, 0, 56), Vector3(-72, 0, 0)]
const NAMES := ["Kiln Row", "Northstar", "Mossbank", "Dry Wells"]
const COLORS := [Color("ff9b66"), Color("90cfff"), Color("b2ed89"), Color("ffcf78")]
const ROOMS := [
	["garage", "diner", "vault"],
	["clinic", "garage", "vault"],
	["mart", "clinic", "vault"],
	["diner", "mart", "vault"]
]
const TITLES := {
	"garage": "Repair shop",
	"clinic": "Clinic",
	"mart": "Market",
	"diner": "Diner",
	"vault": "Town vault"
}
const OFFSETS := [
	Vector3(-10, 0, -10), Vector3(10, 0, 10), Vector3(10, 0, -10), Vector3(-10, 0, 10)
]
const ROOMS_PER_TOWN := 3
const VAULT := 2
const BOX := Vector3(0, 0, -2.65)
const TOWN_RADIUS := 18
const PARK_RADIUS := 27
const RELICS := ["Furnace plate", "Storm coil", "Bloom heart", "Dust runners"]
const EFFECTS := [
	"25% less monster damage",
	"+30% heavy attack damage",
	"Perfect dodges heal 12 HP",
	"Walk 20% faster"
]

# Each building owns one bit. A fuse stays wired even after supplies replenish.
var wired := 0
var searched := 0
var equipped := -1
var pin := -1


static func district(pos: Vector3, radius: float = TOWN_RADIUS) -> int:
	for i: int in CENTERS.size():
		var diff: Vector3 = pos - CENTERS[i]
		if absf(diff.x) <= radius and absf(diff.z) <= radius:
			return i
	return -1


static func site(town: int, room: int) -> Vector3:
	var offset: Vector3 = OFFSETS[room]
	if town % 2:
		offset.x = -offset.x
	return CENTERS[town] + offset


static func id(town: int, room: int) -> int:
	return town * ROOMS_PER_TOWN + room


static func building_at(pos: Vector3) -> int:
	var town := district(pos)
	if town < 0:
		return -1
	for room: int in ROOMS_PER_TOWN:
		var d := pos - site(town, room)
		if absf(d.x) < 6 and absf(d.z) <= 5:
			return id(town, room)
	return -1


func connected(town: int, room: int) -> bool:
	return (wired & (1 << id(town, room))) != 0


func fuses(town: int) -> int:
	return int(connected(town, 0)) + int(connected(town, 1))


func empty(town: int, room: int) -> bool:
	return (searched & (1 << id(town, room))) != 0


func destination(from: Vector3) -> Vector3:
	var point := Vector3.INF
	if pin == -1:
		return point
	var need_fuses := fuses(pin) < 2
	for i: int in ROOMS_PER_TOWN:
		if need_fuses and (i == VAULT or connected(pin, i)):
			continue
		if not need_fuses and i != VAULT:
			continue
		var center := site(pin, i)
		var goal := center + BOX if building_at(from) == id(pin, i) else center + Vector3.BACK * 5.3
		if from.distance_squared_to(goal) < from.distance_squared_to(point):
			point = goal
	return point


func data() -> Dictionary:
	return {"wired": wired, "searched": searched, "equipped": equipped, "pin": pin}


func restore(values: Dictionary) -> void:
	wired = int(values.get("wired", 0)) & 0xfff
	searched = int(values.get("searched", 0)) & 0xfff
	equipped = clampi(int(values.get("equipped", -1)), -1, NAMES.size() - 1)
	if equipped >= 0 and not connected(equipped, VAULT):
		equipped = -1
	pin = clampi(int(values.get("pin", -1)), -1, NAMES.size() - 1)
