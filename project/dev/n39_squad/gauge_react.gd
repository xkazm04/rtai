extends RefCounted
## n39 squad gauge: what the foes that saw something Rivet did show in the next half second. A
## VISIBLE change is a heading turned more than TURN_RAD, a start or stop, or a new tell. Per
## event: the share of watching foes that changed (`changed_share`) and the ticks to the first.
## `control` samples the same with no event: a kind whose share matches control's is not
## answered, the change is the foes' ordinary wander. Plus: a melee parry and the next swing.

const WINDOW: int = SimClock.TICK_RATE / 2
const SAME_COUNTER: int = 45
const FED_TICKS: int = 48
const TURN_RAD: float = 1.2
const MOVING_MPS: float = 0.5
const DASH_MPS: float = 9.0
const FIRE_GAP: int = 90
const LOS_HELD: int = 30
const CONTROL_EVERY: int = 4 * SimClock.TICK_RATE


class Snap:
	extends RefCounted
	var vel: Vector2
	var telling: bool


class Open:
	extends RefCounted
	var kind: String
	var tick: int
	var foes: Dictionary[int, Snap] = {}
	var first: int = -1
	var changed: Dictionary[int, bool] = {}


var _open: Dictionary[String, Open] = {}
var _lat: Dictionary[String, Array] = {}
var _vel: Dictionary[int, Vector2] = {}
var _pos: Dictionary[int, Vector2] = {}
var _rivet_pos: Vector2 = Vector2.INF
var _rivet_fast: bool = false
var _shots: int = 0
var _last_fire: int = -1000
var _parries: int = 0
var _seen_run: int = 0
var _blocks: int = 0
var _block_tick: int = -1
var _swinging: Dictionary[int, bool] = {}
var _counter: Dictionary[String, int] = {"melee_parries": 0, "swing_within_45": 0}
var _parry_tick: int = -1000
var _fed: Dictionary[String, int] = {"parries": 0, "rounds_into_guard": 0, "swings_into_guard": 0}


func observe(stage: ArenaStage, living: Array[Fighter], seen: Array[Fighter]) -> void:
	var arena: CombatArena = stage.arena
	for h: Fighter in living:
		_vel[h.id] = (h.pos - _pos.get(h.id, h.pos)) / SimClock.TICK_DT
		_pos[h.id] = h.pos
	_close(arena, living)
	for kind: String in _events(stage, seen):
		if not _open.has(kind) and not seen.is_empty():
			_open[kind] = _snapshot(kind, arena.tick, seen)
	if living.is_empty():
		_open.clear()


func _events(stage: ArenaStage, seen: Array[Fighter]) -> Array[String]:
	var arena: CombatArena = stage.arena
	var out: Array[String] = []
	if stage.shots_fired > _shots:
		if arena.tick - _last_fire > FIRE_GAP:
			out.append("fire")
		_last_fire = arena.tick
	_shots = stage.shots_fired
	var speed: float = 0.0
	if _rivet_pos.is_finite():
		speed = arena.rivet.pos.distance_to(_rivet_pos) / SimClock.TICK_DT
	_rivet_pos = arena.rivet.pos
	if speed >= DASH_MPS and not _rivet_fast:
		out.append("dash")
	_rivet_fast = speed >= DASH_MPS
	var parries: int = arena.guard.deflects + arena.guard.melee_blocks if arena.guard else 0
	if parries > _parries:
		out.append("parry")
		_fed["parries"] += 1
		_parry_tick = arena.tick
	_parries = parries
	_note_fed(arena)
	if seen.is_empty() and _seen_run >= LOS_HELD:
		out.append("los_break")
	_seen_run = 0 if seen.is_empty() else _seen_run + 1
	if arena.tick % CONTROL_EVERY == 0 and _open.is_empty():
		out.append("control")
	return out


## Rounds and swings that members inside the arc of the still-raised guard start in the 0.8 s
## after it parried: the wave feeding the same counter again.
func _note_fed(arena: CombatArena) -> void:
	var g: PlayerGuard = arena.guard
	if g == null or not g.up() or arena.tick - _parry_tick > FED_TICKS or arena.squad_ai == null:
		return
	for h: Fighter in arena.hostiles:
		var mind: SquadMind = arena.squad_ai.minds.get(h.id, null)
		if mind == null or not h.alive() or not g.faces(arena.rivet, h.pos):
			continue
		_fed["rounds_into_guard"] += int(
			not mind.agent.melee() and mind.agent.shot_tick == arena.tick
		)
		_fed["swings_into_guard"] += int(h.swing_tick == arena.tick)


## A sight break is watched on every living foe near; the others on the foes that saw it.
func _snapshot(kind: String, tick: int, seen: Array[Fighter]) -> Open:
	var o: Open = Open.new()
	o.kind = kind
	o.tick = tick
	for h: Fighter in seen:
		var s: Snap = Snap.new()
		s.vel = _vel.get(h.id, Vector2.ZERO)
		s.telling = h.swing_left > 0 or h.tell_left > 0
		o.foes[h.id] = s
	return o


func _close(arena: CombatArena, living: Array[Fighter]) -> void:
	_note_swings(arena, living)
	for kind: String in _open.keys():
		var o: Open = _open[kind]
		var age: int = arena.tick - o.tick
		for h: Fighter in living:
			if o.foes.has(h.id) and changed(o.foes[h.id], _vel[h.id], h):
				o.changed[h.id] = true
				o.first = age if o.first < 0 else o.first
		if age >= WINDOW:
			var row: Array = _lat.get_or_add(kind, [])
			row.append(Vector2(o.first, float(o.changed.size()) / o.foes.size()))
			@warning_ignore("return_value_discarded")
			_open.erase(kind)


## After Rivet blocks a blow: does the next swing start inside SAME_COUNTER ticks all the same?
func _note_swings(arena: CombatArena, living: Array[Fighter]) -> void:
	var blocks: int = arena.guard.melee_blocks if arena.guard else 0
	if blocks > _blocks:
		_block_tick = arena.tick
		_counter["melee_parries"] += 1
	_blocks = blocks
	for h: Fighter in living:
		var swinging: bool = h.swing_left > 0
		var started: bool = swinging and not _swinging.get(h.id, false)
		_swinging[h.id] = swinging
		if started and _block_tick >= 0 and arena.tick > _block_tick:
			_counter["swing_within_45"] += int(arena.tick - _block_tick <= SAME_COUNTER)
			_block_tick = -1


static func changed(s: Snap, vel: Vector2, h: Fighter) -> bool:
	var moving: bool = vel.length() >= MOVING_MPS
	var was: bool = s.vel.length() >= MOVING_MPS
	if moving != was:
		return true
	if moving and absf(s.vel.angle_to(vel)) > TURN_RAD:
		return true
	return not s.telling and (h.swing_left > 0 or h.tell_left > 0)


func to_dict() -> Dictionary:
	var out: Dictionary = {
		"after_melee_parry": _counter.duplicate(), "after_parry": _fed.duplicate()
	}
	for kind: String in _lat:
		var firsts: Array[int] = []
		var share: float = 0.0
		for row: Vector2 in _lat[kind]:
			share += row.y
			if row.x >= 0.0:
				firsts.append(int(row.x))
		firsts.sort()
		out[kind] = {
			"n": _lat[kind].size(),
			"first_median_ticks": firsts[firsts.size() / 2] if not firsts.is_empty() else -1,
			"changed_share": snappedf(share / _lat[kind].size(), 0.001),
		}
	return out
