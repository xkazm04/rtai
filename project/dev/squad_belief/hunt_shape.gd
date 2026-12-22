extends RefCounted
## n43 hunters: the shape a squad takes round a Rivet it sees, so a plan can be told from no plan
## without knowing its name: is somebody at his back, is somebody ahead of his run, how far do the
## gunmen stand, and how many attack at once (that one must NOT move with a plan).

const BACK_RAD: float = 1.9
const AHEAD_RAD: float = 0.9
const NEAR_M: float = 14.0
const RUNS_MPS: float = 1.2
const FAR_AFTER: int = 480

var _ticks: int = 0
var _back: int = 0
var _runs: int = 0
var _ahead: int = 0
var _guns: int = 0
var _gun_m: float = 0.0
var _busy: int = 0
## One row per shouted order: plan, tick, men near, men on the far side then and FAR_AFTER later.
var _orders: Array[Dictionary] = []
var _side: float = NAN
## Flag off: a playbook that only watches, for the tick the order would have come.
var _ghost: SquadPlaybook = null
var _ghost_eyes: SquadMemory = null
var _men: int = 0
var _men_back: int = 0
var _busy_max: int = 0


func observe(arena: CombatArena, squad: ArenaSquad) -> void:
	_ticks += 1
	_follow(arena, squad)
	var at: Vector2 = arena.rivet.pos
	var vel: Vector2 = squad.pit.rivet_vel
	var back: bool = false
	var ahead: bool = false
	for e: EnemyAgent in squad.pit.agents:
		var to: Vector2 = e.pos - at
		if to.length() > NEAR_M:
			continue
		var behind: bool = absf(arena.rivet.facing.angle_to(to)) > BACK_RAD
		back = back or behind
		_men += 1
		_men_back += int(behind)
		ahead = ahead or absf(vel.angle_to(to)) < AHEAD_RAD
		if not e.melee():
			_guns += 1
			_gun_m += to.length()
	_back += int(back)
	if vel.length() > RUNS_MPS:
		_runs += 1
		_ahead += int(ahead)
	var busy: int = 0
	for h: Fighter in arena.hostiles:
		busy += int(h.alive() and (h.swing_left > 0 or h.tell_left > 0 or h.burst_left > 0))
	_busy += busy
	_busy_max = maxi(_busy_max, busy)


## Whether what was shouted happens: the far side is fixed at the shout.
func _follow(arena: CombatArena, squad: ArenaSquad) -> void:
	var tactics: SquadTactics = squad.pit.tactics
	var book: SquadPlaybook = _book(arena, squad.pit)
	if tactics == null or book == null:
		return
	if book.shout.since == arena.tick and book.shout.key == SquadShout.PLANS.get(book.plan, &""):
		_side = book.far_side()
		if not is_nan(_side):
			var men: Vector2i = _far(arena, squad)
			_orders.append({"plan": book.plan, "tick": arena.tick, "men": men.x, "at": men.y})
	if _orders.is_empty() or _orders[-1].has("later"):
		return
	var row: Dictionary = _orders[-1]
	var from: int = row["tick"]
	if arena.tick - from >= FAR_AFTER:
		var now: Vector2i = _far(arena, squad)
		row["later"] = now.y
		row["men_later"] = now.x


func _book(arena: CombatArena, pit: EnemyPit) -> SquadPlaybook:
	if LaunchArgs.on(SquadMemory.FLAG) and LaunchArgs.on(SquadPlaybook.FLAG):
		return pit.tactics.playbook
	if _ghost == null:
		_ghost = SquadPlaybook.new()
		_ghost_eyes = SquadMemory.new()
	_ghost_eyes.blind = pit.tactics.sight.blind
	_ghost.note(arena, pit, _ghost_eyes)
	return _ghost


func _far(arena: CombatArena, squad: ArenaSquad) -> Vector2i:
	var out: Vector2i = Vector2i.ZERO
	for e: EnemyAgent in squad.pit.agents:
		var to: Vector2 = e.pos - arena.rivet.pos
		if to.length() > NEAR_M + 2.0:
			continue
		out.x += 1
		out.y += int(Vector2.from_angle(_side).dot(to) > 0.0)
	return out


func to_dict() -> Dictionary:
	return {
		"back_share": snappedf(float(_back) / maxi(_ticks, 1), 0.001),
		"men_back": snappedf(float(_men_back) / maxi(_men, 1), 0.001),
		"ahead_share": snappedf(float(_ahead) / maxi(_runs, 1), 0.001),
		"orders": _orders,
		"gun_m": snappedf(_gun_m / maxi(_guns, 1), 0.01),
		"busy_mean": snappedf(float(_busy) / maxi(_ticks, 1), 0.001),
		"busy_max": _busy_max,
	}
