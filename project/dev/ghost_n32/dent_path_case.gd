class_name DentPathCase
extends RefCounted
## n32 ghost 03 (dev only): one Dent path case in the gauntlet street (opened headless the way
## the n31/n32 labs open it): Rivet at P, the spot S AHEAD_M along +x, 4 patrol cops between.
## stand(): from the ram tick for WINDOW ticks, the share of ticks with no live foe body inside
## the lane (P-S, half LANE_HALF_M) and how many are outside it at the end. walk(): Rivet walks
## the lane from the ram tick; body contacts and damage taken until he reaches S.

const P: Vector2 = Vector2(13.0, 0.0)
const WINDOW: int = 90
const LANE_HALF_M: float = 1.3
const RAM_WAIT: int = 120
const WALK_CAP: int = 240

var seed_id: int = 1
var foe_kind: StringName = &"patrol_cop"
var _session: GauntletSession
var _input: DentPathInput
var _ram_tick: int = -1
var _dealt: float = 0.0


func _init(p_seed: int, p_foe: StringName) -> void:
	seed_id = p_seed
	foe_kind = p_foe


func stand() -> Dictionary:
	if not _open(false):
		return {"seed": seed_id, "opened": false}
	var clear: int = 0
	for _i: int in WINDOW:
		_session.step()
		clear += int(_inside() == 0)
	var row: Dictionary = {
		"seed": seed_id,
		"opened": true,
		"ram_tick": _ram_tick,
		"damage_dealt": _dealt,
		"clear_k": snappedf(float(clear) / WINDOW, 0.001),
		"left": DentPathInput.GROUP - _inside(),
		"dead": _dead(),
	}
	_close()
	return row


func walk() -> Dictionary:
	if not _open(true):
		return {"seed": seed_id, "opened": false}
	var rivet: Fighter = _session.stage.arena.rivet
	var hp0: float = rivet.hp
	var touching: Dictionary[int, bool] = {}
	var contacts: int = 0
	var drift: float = 0.0
	var ticks: int = 0
	while rivet.pos.x < _input.spot.x and ticks < WALK_CAP:
		_session.step()
		ticks += 1
		drift = maxf(drift, absf(rivet.pos.y - P.y))
		for foe: Fighter in _input.foes:
			var touch: bool = (
				foe.alive() and foe.pos.distance_to(rivet.pos) <= rivet.radius_m + foe.radius_m
			)
			if touch and not touching.get(foe.id, false):
				contacts += 1
			touching[foe.id] = touch
	var row: Dictionary = {
		"seed": seed_id,
		"walk_ticks": ticks,
		"reached": rivet.pos.x >= _input.spot.x,
		"contacts": contacts,
		"damage_taken": snappedf(hp0 - rivet.hp, 0.001),
		"drift_m": snappedf(drift, 0.01),
	}
	_close()
	return row


## Opens the street, presses Dent and steps to the ram tick (the strike's release_tick).
func _open(walking: bool) -> bool:
	var run: GauntletRun = GauntletRun.new()
	run.seed = 24
	_input = DentPathInput.new()
	_input.foe_kind = foe_kind
	RunMemory.restore({})  # what a boss learned in the seed before
	_session = GauntletSession.open_street(Events, Data, run, _input)
	if _session == null:
		return false
	_session.stage.arena.rivet.pos = P
	_input.bind(_session.stage, seed_id)
	_input.walk = walking
	_session.pilot.ghosts.forms.apply_locks([DentStage.GHOST])
	_session.pilot.ghosts.transform_unlocked = false
	var strike: GhostDeployStrike = _session.pilot.ghosts.deploy.strike
	var cap: int = DentPathInput.PRESS_TICK + RAM_WAIT
	var hp: float = _hp()
	while _session.tick() < cap:
		hp = _hp()
		_session.step()
		if _input.press_tick >= 0 and strike.release_tick >= _input.press_tick:
			break
	if strike.release_tick < _input.press_tick or _input.press_tick < 0:
		_close()
		return false
	_ram_tick = strike.release_tick
	_dealt = snappedf(hp - _hp(), 0.001)
	_input.walk_tick = _session.tick() + 1
	return true


func _hp() -> float:
	var total: float = 0.0
	for foe: Fighter in _input.foes:
		total += maxf(foe.hp, 0.0)
	return total


## Live foes whose body (centre distance minus radius) is inside the lane P-S.
func _inside() -> int:
	var count: int = 0
	for foe: Fighter in _input.foes:
		if not foe.alive():
			continue
		var near: Vector2 = Geometry2D.get_closest_point_to_segment(foe.pos, P, _input.spot)
		count += int(near.distance_to(foe.pos) - foe.radius_m < LANE_HALF_M)
	return count


func _dead() -> int:
	var count: int = 0
	for foe: Fighter in _input.foes:
		count += int(not foe.alive())
	return count


func _close() -> void:
	if _session != null:
		_input.stage = null
		_session.close()
		_session = null
