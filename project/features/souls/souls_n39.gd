class_name SoulsN39
extends RefCounted
## Night n39 ghosts: the lane's flag and its table (data/tables/ghost_n39.json). On with
## --souls-n39=on or under the umbrella --n39=on; an explicit --souls-n39=off wins.

const FLAG: String = "--souls-n39"
const UMBRELLA: String = "--n39"
const PATH: String = "res://data/tables/ghost_n39.json"
const SCHEMA: String = "gtai.ghost_n39/1"

## Tests: 1 forces on, 0 forces off, -1 reads the launch flags.
static var forced: int = -1
static var _table: SoulsN39 = null

var chain_cuts: int = 0
var chain_reach_m: float = 0.0
var chain_half_m: float = 0.0
var chain_gap_ticks: int = 1
var chain_hold_ticks: int = 0
var dread_reach_m: float = 0.0
var dread_flee_m: float = 0.0
var dread_flee_ticks: int = 0
var dread_behold_ticks: int = 0
var dread_react_ticks: int = 0
var bowl_reach_m: float = 0.0
var bowl_damage: float = 0.0
var bowl_push_m: float = 0.0
var bowl_stagger_ticks: int = 0
var answer_window_ticks: int = 0
var answer_rearm_ticks: int = 0
var answer_graze_m: float = 0.0
var answer_blow_m: float = 0.0
var answer_gap_ticks: int = 0
var answer_refund_ticks: int = 0
var answer_reach_m: float = 0.0
var answer_ring_m: float = 0.0
var answer_ring_damage: float = 0.0
var answer_ring_push_m: float = 0.0
var answer_ring_stagger_ticks: int = 0
var answer_ohm_hold_ticks: int = 0
var fuse_min_k: float = 1.0
var fuse_max_k: float = 1.0
var fuse_lane_ticks: int = 0
var relay_ticks: int = 0
var circuit_half_m: float = 0.0
var pin_hold_ticks: int = 0
var duel_hold_ticks: int = 0
var duel_wait_ticks: int = 0
var car_reach_m: float = 0.0
var _errors: Array[String] = []


static func on() -> bool:
	if forced >= 0:
		return forced == 1
	if LaunchArgs.has(FLAG):
		return LaunchArgs.on(FLAG)
	return LaunchArgs.on(UMBRELLA)


static func shipped() -> SoulsN39:
	if _table == null:
		_table = from_table(DataTable.open(PATH, SCHEMA))
	return _table


static func from_table(t: DataTable) -> SoulsN39:
	var s: SoulsN39 = SoulsN39.new()
	var chain: Dictionary = t.object(t.raw, "kerf_chain")
	s.chain_cuts = t.integer(chain, "cuts")
	s.chain_reach_m = t.num(chain, "reach_m")
	s.chain_half_m = t.num(chain, "half_m")
	s.chain_gap_ticks = maxi(1, t.integer(chain, "gap_ticks"))
	s.chain_hold_ticks = t.integer(chain, "hold_ticks")
	var dread: Dictionary = t.object(t.raw, "dread")
	s.dread_reach_m = t.num(dread, "reach_m")
	s.dread_flee_m = t.num(dread, "flee_m")
	s.dread_flee_ticks = t.integer(dread, "flee_ticks")
	s.dread_behold_ticks = t.integer(dread, "behold_ticks")
	s.dread_react_ticks = t.integer(dread, "react_ticks")
	var bowl: Dictionary = t.object(t.raw, "dent_bowl")
	s.bowl_reach_m = t.num(bowl, "reach_m")
	s.bowl_damage = t.num(bowl, "damage")
	s.bowl_push_m = t.num(bowl, "push_m")
	s.bowl_stagger_ticks = t.integer(bowl, "stagger_ticks")
	_answer(t, s)
	s._errors = t.errors()
	return s


static func _answer(t: DataTable, s: SoulsN39) -> void:
	var answer: Dictionary = t.object(t.raw, "answer")
	s.answer_window_ticks = t.integer(answer, "window_ticks")
	s.answer_rearm_ticks = t.integer(answer, "rearm_ticks")
	s.answer_graze_m = t.num(answer, "graze_m")
	s.answer_blow_m = t.num(answer, "blow_m")
	s.answer_gap_ticks = t.integer(answer, "gap_ticks")
	s.answer_refund_ticks = t.integer(answer, "refund_ticks")
	s.answer_reach_m = t.num(answer, "reach_m")
	s.answer_ring_m = t.num(answer, "ring_m")
	s.answer_ring_damage = t.num(answer, "ring_damage")
	s.answer_ring_push_m = t.num(answer, "ring_push_m")
	s.answer_ring_stagger_ticks = t.integer(answer, "ring_stagger_ticks")
	s.answer_ohm_hold_ticks = t.integer(answer, "ohm_hold_ticks")
	_round2(t, s)


## Round 2's blocks: Dent's fuse, Ohm's circuit, Tonnage's pin, the hold in a boss duel.
static func _round2(t: DataTable, s: SoulsN39) -> void:
	var fuse: Dictionary = t.object(t.raw, "dent_fuse")
	s.fuse_min_k = t.num(fuse, "min_k")
	s.fuse_max_k = t.num(fuse, "max_k")
	s.fuse_lane_ticks = t.integer(fuse, "lane_ticks")
	s.relay_ticks = t.integer(t.object(t.raw, "ohm_circuit"), "relay_ticks")
	s.circuit_half_m = t.num(t.object(t.raw, "ohm_circuit"), "half_m")
	s.pin_hold_ticks = t.integer(t.object(t.raw, "tonnage_pin"), "hold_ticks")
	s.duel_hold_ticks = t.integer(t.object(t.raw, "duel"), "hold_ticks")
	s.duel_wait_ticks = t.integer(t.object(t.raw, "duel"), "wait_ticks")
	s.car_reach_m = t.num(t.object(t.raw, "dent_car"), "reach_m")


func ok() -> bool:
	return _errors.is_empty()
