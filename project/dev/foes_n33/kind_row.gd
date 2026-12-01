extends RefCounted
## n33 foes: one archetype's pooled tallies within a run (gtai.foes-kinds/1 `kinds.<id>`).

const Classes = preload("res://dev/foes_n33/kind_class.gd")
## Distance histogram: 0.5 m bins, the last bin holds everything at or beyond its edge.
const BIN_M: float = 0.5
const BINS: int = 161

var n: int = 0
var alive_ticks: int = 0
var stun_ticks: int = 0
var side_ticks: int = 0
var counts: Dictionary[String, int] = {}
var dist_hist: PackedInt32Array = PackedInt32Array()
var first_s: Array[float] = []
var never_released: int = 0
var releases: int = 0
var damage: float = 0.0
var life_s: Array[float] = []
var survived: int = 0
var removed: int = 0
var causes: Dictionary[String, int] = {}
var death_m: Array[float] = []
## wk 04 AI-01 (kind_rush.gd); close_strikes: AI-02 close-strike blows (FoeClose).
var rush_entries: int = 0
var rush_answered: int = 0
var rush_free_kills: int = 0
var back_near_ticks: int = 0
var close_strikes: int = 0


func _init() -> void:
	if dist_hist.resize(BINS) != OK:
		Log.error("foes-kinds", "cannot size the distance histogram")
	for c: String in Classes.CLASSES:
		counts[c] = 0


func note_distance(d: float) -> void:
	dist_hist[mini(int(d / BIN_M), BINS - 1)] += 1


func to_dict() -> Dictionary:
	return {
		"n": n,
		"alive_ticks": alive_ticks,
		"stun_ticks": stun_ticks,
		"side_ticks": side_ticks,
		"counts": counts,
		"dist_bin_m": BIN_M,
		"dist_hist": Array(dist_hist),
		"first_release_s": first_s,
		"never_released": never_released,
		"releases": releases,
		"damage_to_rivet": snappedf(damage, 0.001),
		"life_s": life_s,
		"survived": survived,
		"removed": removed,
		"death_causes": causes,
		"death_m": death_m,
		"rush_entries": rush_entries,
		"rush_answered": rush_answered,
		"rush_free_kills": rush_free_kills,
		"back_near_ticks": back_near_ticks,
		"close_strikes": close_strikes,
	}
