class_name BossFeel
extends RefCounted
## What the owner calls "he spams 2-3 attacks like a machine", as numbers (BossMeter owns one;
## telemetry only, never hashed). Move variety: how often a pick repeats the one before and the
## Shannon entropy of the picks. Reaction: ticks from Rivet's latest action (a swing start, a roll,
## the first shot of a burst) to the boss's next pick, read from the sim without BossBrain.
## Dead time: calm stretches (no tell, no attack, no late hazard on Rivet) bucketed by length.

## Upper edges (ticks) of the dead-time buckets: <0.5 s, 0.5-1 s, 1-2 s, then 2 s and more.
const DEAD_EDGES: Array[int] = [30, 60, 120]
## An action older than this (ticks) before a pick is not what the pick answers.
const REACT_WINDOW: int = 120
## Shots closer than this (ticks) belong to the same burst.
const BURST_GAP: int = 30

var picks: Dictionary[StringName, int] = {}
var repeats: int = 0
var n_picks: int = 0
var dead: Array[int] = [0, 0, 0, 0]
var _last_pick: StringName = &""
var _last_pick_tick: int = -1
var _was_winding: bool = false
## Tick of Rivet's latest action and of his last shot.
var _act_tick: int = -1
var _shot_tick: int = -1000
var _was: Dictionary[StringName, int] = {}
var _lat: Array[int] = []


## BossHook, each tick before the fight steps: Rivet's hands, as counter edges.
func hands(stage: ArenaStage, tick: int) -> void:
	if stage.pilot == null:
		return
	var swung: bool = _edge(&"starts", stage.pilot.melee.combo.starts)
	var rolled: bool = _edge(&"rolls", stage.pilot.motion.rolls)
	var shot: bool = _edge(&"shots", stage.shots_fired)  # n38: every fire path, not only a GunHand
	if shot:
		shot = tick - _shot_tick > BURST_GAP
		_shot_tick = tick
	if swung or rolled or shot:
		acted(tick)


## Rivet did something the boss may answer, at `tick`.
func acted(tick: int) -> void:
	_act_tick = tick


## BossMeter.step: sees the pick (a tell begins) and its reaction latency.
func pick(f: BossFight, tick: int) -> void:
	var winding: bool = f.state == BossFight.State.WINDUP and f.attack != null
	if winding and not _was_winding:
		var id: StringName = f.attack.id
		picks[id] = picks.get(id, 0) + 1
		repeats += 1 if n_picks > 0 and id == _last_pick else 0
		n_picks += 1
		_last_pick = id
		if _act_tick > _last_pick_tick and tick - _act_tick <= REACT_WINDOW:
			_lat.append(tick - _act_tick)
		_last_pick_tick = tick
	_was_winding = winding


## A calm stretch of `ticks` ended (or the fight did).
func stretch(ticks: int) -> void:
	if ticks <= 0:
		return
	dead[_bucket(ticks)] += 1


func _bucket(ticks: int) -> int:
	var i: int = 0
	while i < DEAD_EDGES.size() and ticks >= DEAD_EDGES[i]:
		i += 1
	return i


## `open_idle`: the calm stretch still running (it counts in the histogram, not stored).
func telemetry(open_idle: int = 0) -> Dictionary:
	var hist: Array[int] = dead.duplicate()
	if open_idle > 0:
		hist[_bucket(open_idle)] += 1
	var sorted: Array[int] = _lat.duplicate()
	sorted.sort()
	var sum: int = 0
	for v: int in sorted:
		sum += v
	return {
		"picks": picks.duplicate(),
		"n_picks": n_picks,
		"repeat_share": snappedf(float(repeats) / float(maxi(n_picks - 1, 1)), 0.001),
		"entropy_bits": snappedf(entropy(), 0.001),
		"react_n": sorted.size(),
		"react_mean_ticks": snappedf(float(sum) / float(maxi(sorted.size(), 1)), 0.1),
		"react_p50_ticks": sorted[sorted.size() / 2] if not sorted.is_empty() else -1,
		"dead_hist": hist,
	}


## Shannon entropy (bits) of the picks by attack id.
func entropy() -> float:
	var h: float = 0.0
	for id: StringName in picks:
		var p: float = float(picks[id]) / float(maxi(n_picks, 1))
		h -= p * log(p) / log(2.0)
	return h


func _edge(key: StringName, value: int) -> bool:
	var changed: bool = _was.has(key) and _was[key] != value
	_was[key] = value
	return changed
