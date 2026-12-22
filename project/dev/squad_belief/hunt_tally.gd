extends RefCounted
## n43 hunters: reads the squad after each tick. An episode opens when no living member has had a
## line to Rivet for LOST ticks and closes when one has again. Read-only: no RNG, no writes.
##   near_m    how near the nearest member came to him while it was blind (did they walk to him?)
##   off_m     how far the spot the blind members work from lies from where he really is

const LOST: int = 45
const Shape = preload("res://dev/squad_belief/hunt_shape.gd")
const WALK_MOST: int = 120 * SimClock.TICK_RATE
const STALL: int = 60 * SimClock.TICK_RATE

var episodes: Array[Dictionary] = []
var plans: Dictionary[String, int] = {}
var plan_log: Array[Dictionary] = []
var habits: Array[Dictionary] = []
## Every sixth tick: what a habit could be read from (tools read it, the game does not).
var features: Array[Array] = []
var shape: Shape = Shape.new()
var live_ticks: int = 0
## Ticks since the last tick with a wave alive: a bot wedged on its walk to the next block.
var walk: int = 0
var member_ticks: int = 0
var blind_ticks: int = 0
var lost_ticks: int = 0
var quiet_max: int = 0
var attack_starts: int = 0
var _blind: int = 0
var _anchor: Vector2 = Vector2.INF
var _stayed: int = 0
var _quiet: int = 0
var _hp: Dictionary[int, float] = {}
var _tell: Dictionary[int, bool] = {}
var _open: Dictionary = {}
var _off: float = 0.0
var _near: float = INF
var _from: int = 0
var _plan: String = ""


func observe(arena: CombatArena) -> void:
	var squad: ArenaSquad = arena.squad_ai
	if squad == null or squad.pit.agents.is_empty() or not arena.rivet.alive():
		_close(arena.tick, "over")
		_blind = 0
		walk += 1
		return
	walk = 0
	live_ticks += 1
	var seen: bool = false
	var near: float = INF
	for e: EnemyAgent in squad.pit.agents:
		member_ticks += 1
		blind_ticks += int(not e.sees)
		seen = seen or e.sees
		near = minf(near, e.pos.distance_to(arena.rivet.pos))
	_watch_hits(arena)
	_blind = 0 if seen else _blind + 1
	if seen:
		shape.observe(arena, squad)
		_close(arena.tick, "seen")
	elif _blind > LOST:
		lost_ticks += 1
		_note(arena, squad, near)
	_note_plan(arena, squad)
	_note_features(arena, squad)


func _note(arena: CombatArena, squad: ArenaSquad, near: float) -> void:
	if _open.is_empty():
		_from = arena.tick - LOST
		_open = {"from": _from, "men": squad.pit.agents.size()}
		_off = 0.0
		_near = INF
	var spot: Vector2 = believed(squad)
	_off += spot.distance_to(arena.rivet.pos)
	_near = minf(_near, near)


## The spot the squad works from; Rivet himself on a tree without a memory.
static func believed(squad: ArenaSquad) -> Vector2:
	var tactics: SquadTactics = squad.pit.tactics
	if tactics == null:
		return squad.pit.rivet_pos
	if tactics.memory != null:
		return tactics.memory.spot
	if tactics.sight.searching():
		return tactics.sight.last
	return squad.pit.rivet_pos


func _close(tick: int, how: String) -> void:
	if _open.is_empty():
		return
	var n: int = maxi(tick - _from - LOST, 1)
	_open["ticks"] = tick - _from
	_open["off_m"] = snappedf(_off / n, 0.01)
	_open["near_m"] = snappedf(_near, 0.01)
	_open["end"] = how
	episodes.append(_open)
	_open = {}


func _watch_hits(arena: CombatArena) -> void:
	_quiet += 1
	for h: Fighter in arena.hostiles:
		var telling: bool = h.alive() and (h.swing_left > 0 or h.tell_left > 0 or h.burst_left > 0)
		var was: bool = _tell.get(h.id, false)
		attack_starts += int(telling and not was)
		_tell[h.id] = telling
		_hit(h)
	_hit(arena.rivet)
	quiet_max = maxi(quiet_max, _quiet)


func _hit(h: Fighter) -> void:
	if h.hp < _hp.get(h.id, h.hp):
		_quiet = 0
	_hp[h.id] = h.hp


func _note_plan(arena: CombatArena, squad: ArenaSquad) -> void:
	var tactics: SquadTactics = squad.pit.tactics
	if tactics == null or tactics.playbook == null or tactics.memory.blind > 0:
		return
	var play: SquadPlaybook = tactics.playbook
	plans[String(play.plan)] = plans.get(String(play.plan), 0) + 1
	if play.plan != _plan:
		_plan = play.plan
		plan_log.append({"tick": arena.tick, "plan": String(_plan)})
	if arena.tick % 120 == 0:
		var row: Dictionary = {"tick": arena.tick, "now": String(play.habits.now)}
		for id: StringName in SquadHabits.ALL:
			row[String(id)] = snappedf(play.habits.share[id], 0.01)
		habits.append(row)


## [tick, nearest member's metres, his speed, his speed toward it, ticks inside 2.2 m, flags, x, y].
func _note_features(arena: CombatArena, squad: ArenaSquad) -> void:
	var at: Vector2 = arena.rivet.pos
	if not _anchor.is_finite() or at.distance_to(_anchor) > 2.2:
		_anchor = at
		_stayed = 0
	_stayed += 1
	if arena.tick % 6 != 0:
		return
	var near: EnemyAgent = null
	for e: EnemyAgent in squad.pit.agents:
		if near == null or e.pos.distance_to(at) < near.pos.distance_to(at):
			near = e
	var vel: Vector2 = squad.pit.rivet_vel
	var read: RivetRead = RivetRead.of(arena)
	var flags: int = int(_blind == 0) + 2 * int(read.guarding) + 4 * int(read.swinging)
	flags += 8 * int(read.shooting) + 16 * int(read.sprinting) + 32 * int(read.rolling)
	var row: Array = [
		arena.tick, snappedf(near.pos.distance_to(at), 0.1), snappedf(vel.length(), 0.1)
	]
	row.append_array(
		[
			snappedf(vel.dot(at.direction_to(near.pos)), 0.1),
			_stayed,
			flags,
			snappedf(at.x, 0.1),
			snappedf(at.y, 0.1)
		]
	)
	features.append(row)


func to_dict() -> Dictionary:
	var lengths: Array[int] = []
	for row: Dictionary in episodes:
		var n: int = row["ticks"]
		lengths.append(n)
	lengths.sort()
	var out: Dictionary = {
		"live_ticks": live_ticks,
		"blind_share": snappedf(float(blind_ticks) / maxi(member_ticks, 1), 0.001),
		"lost_share": snappedf(float(lost_ticks) / maxi(live_ticks, 1), 0.001),
		"lost_median": lengths[lengths.size() / 2] if not lengths.is_empty() else 0,
		"lost_max": lengths[-1] if not lengths.is_empty() else 0,
		"quiet_max": quiet_max,
		"stalled": quiet_max >= STALL,
		"wedged": walk >= WALK_MOST,
		"attack_starts": attack_starts,
		"attacks_per_min": snappedf(attack_starts * 3600.0 / maxi(live_ticks, 1), 0.1),
		"episodes": episodes,
		"plans": plans,
		"features": features,
		"habits": habits,
		"plan_log": plan_log,
	}
	out.merge(shape.to_dict())
	return out
