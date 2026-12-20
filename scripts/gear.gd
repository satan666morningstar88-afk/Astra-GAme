extends RefCounted

enum { KNIFE, PIKE, MAUL, ARCLIGHT }
const NAMES := ["Road knife", "Relay pike", "Breaker maul", "Arclight"]
const MODELS := ["road_knife", "relay_pike", "breaker_maul", "arclight"]
const DAMAGE := [10, 11, 18, 14]
const REACH := [2.8, 3.8, 2.65, 3.05]
const ARC := [1.28, .68, 1.5, 1.34]
const DELAY := [.44, .46, .67, .38]
const TIER := [0, 1, 1, 2]
const QUALITY := ["Common", "Rare", "Relic"]
const COLORS := [Color("b6f6dd"), Color("86dfff"), Color("ffce69")]
const CACHE := -1


class Drop:
	extends RefCounted
	var location: Vector3
	var source: int
	var item: int
	var count: int
	var weapon: int
	var core: bool

	func uncovered(base_position: Vector3) -> bool:
		return location.distance_to(base_position) > 8.6

	func data() -> Array:
		return [location.x, location.z, source, item, count, weapon, core]

	func restore(row: Array, item_count: int, bounds: Vector3) -> bool:
		if row.size() != 7:
			return false
		location = Vector3(float(row[0]), 0, float(row[1])).clamp(-bounds, bounds)
		source = int(row[2])
		item = int(row[3])
		count = clampi(int(row[4]), 0, 5)
		weapon = int(row[5])
		core = bool(row[6])
		return (
			source >= CACHE
			and source < 7
			and item >= 0
			and item < item_count
			and weapon >= 0
			and weapon < NAMES.size()
			and (count > 0 or core)
		)
