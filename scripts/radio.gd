extends RefCounted

enum { OUTFITTER, MEDIC, SCRAPPER }
enum { NONE, TRAIL_COOK, TIE_DOWNS, TRIAGE, SECOND_WIND, FLYWHEEL, SPRINGS }

const CREW := ["Nell", "Imani", "Otis"]
const JOBS := ["Call signs", "Blood work", "Dead air"]
const GOALS := ["Search highway caches", "Loot the Blighted", "Bring a power cell"]
const REQUIRE := [2, 2, 1]
const OFFERS := [[TRAIL_COOK, TIE_DOWNS], [TRIAGE, SECOND_WIND], [FLYWHEEL, SPRINGS]]
const PERKS := ["", "Trail cook", "Tie-downs", "Triage", "Second wind", "Flywheel", "Springs"]
const EFFECT := [
	"",
	"Food drains 30% slower",
	"Keep 75% of your pack on rescue",
	"Medkits restore 65 HP",
	"Recover 5 HP per kill",
	"Heavy attack recharges in 2.25 s",
	"Dodge recharges in 0.65 s"
]
var learned: Array[int] = [NONE, NONE, NONE]
var codes := 0
var samples := 0
var tracked := OUTFITTER
var dispatched := false


func allies() -> int:
	return learned.size() - learned.count(NONE)


func progress(kind: int, cells: int) -> int:
	return [codes, samples, mini(1, cells)][kind]


func ready(kind: int, cells: int) -> bool:
	return learned[kind] != NONE or progress(kind, cells) >= REQUIRE[kind]


func advance_track() -> void:
	if tracked < 0 or learned[tracked] != NONE:
		tracked = learned.find(NONE)


func data() -> Dictionary:
	return {
		"learned": learned,
		"codes": codes,
		"samples": samples,
		"tracked": tracked,
		"dispatched": dispatched
	}


func restore(saved: Dictionary) -> void:
	codes = clampi(int(saved.get("codes", 0)), 0, REQUIRE[OUTFITTER])
	samples = clampi(int(saved.get("samples", 0)), 0, REQUIRE[MEDIC])
	dispatched = bool(saved.get("dispatched", false))
	var values: Array = saved.get("learned", [])
	for i: int in learned.size():
		var id := int(values[i]) if i < values.size() else NONE
		learned[i] = id if id in OFFERS[i] else NONE
	tracked = clampi(int(saved.get("tracked", 0)), -1, CREW.size() - 1)
	advance_track()
