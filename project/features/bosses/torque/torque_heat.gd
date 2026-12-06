class_name TorqueHeat
extends RefCounted
## Torque's overheat: a state of his own body, never a mark on the floor. Heat (0..1) rises with
## every tell, dash and hop and cools slowly; at 1 he is HOT for hot_s: faster on his feet, the
## gap between his attacks runs gap_k times as fast, and Rivet's hits and parries drain his
## stance x stance_k (the price). Then he VENTS for vent_s, standing in his own steam, and the
## heat is back at 0. Numbers: torque.json `heat`.

enum State { COOL, HOT, VENT }

const STANCE_KEYS: Array[String] = ["melee_k", "gun_k", "parry"]
## The first ticks after an attack belong to its chain (bosses.json follows within_s).
const CHAIN_TICKS: int = 20

var tuning: TorqueTuning
var level: float = 0.0
var state: State = State.COOL
var left: int = 0
var overheats: int = 0
var _base: Dictionary = {}
var _gap_owed: float = 0.0


func _init(p_tuning: TorqueTuning) -> void:
	tuning = p_tuning


## The fight's stance row becomes this fight's own (the heat scales it in place).
func own_stance(f: BossFight) -> void:
	f.spec.stance = f.spec.stance.duplicate()
	for key: String in STANCE_KEYS:
		_base[key] = BossAttack.opt(f.spec.stance, key, 0.0)


func add(amount: float, phase: int) -> void:
	if state == State.COOL:
		level = minf(level + amount * tuning.phase_k(phase), 1.0)


func hot() -> bool:
	return state == State.HOT


## Once per tick. HOT begins between attacks or in one; the vent waits for him to be idle.
func step(f: BossFight) -> void:
	match state:
		State.COOL:
			if level >= 1.0 and f.state != BossFight.State.TRANSITION:
				_enter(f, State.HOT, tuning.hot_ticks)
				overheats += 1
			else:
				level = maxf(level - tuning.cool_per_tick, 0.0)
		State.HOT:
			left -= 1
			_hurry(f)
			if left <= 0 and f.state == BossFight.State.IDLE:
				_enter(f, State.VENT, tuning.vent_ticks)
				f.dazed = tuning.vent_ticks
		State.VENT:
			left -= 1
			if left <= 0:
				level = 0.0
				_enter(f, State.COOL, 0)


func write_state(out: StreamPeerBuffer) -> void:
	out.put_float(level)
	out.put_32(state)
	out.put_32(left)


func _enter(f: BossFight, s: State, ticks: int) -> void:
	state = s
	left = ticks
	var k: float = 1.0 if s == State.COOL else tuning.hot_stance_k
	for key: String in STANCE_KEYS:
		if f.spec.stance.has(key):
			f.spec.stance[key] = _base[key] * k
	f.moves.speed_k = tuning.hot_speed_k if s == State.HOT else 1.0


## The idle gap runs gap_k times as fast (past a chain's window).
func _hurry(f: BossFight) -> void:
	if f.state != BossFight.State.IDLE or f.t <= CHAIN_TICKS:
		return
	_gap_owed += tuning.hot_gap_k - 1.0
	var whole: int = floori(_gap_owed)
	_gap_owed -= float(whole)
	f.t += whole
