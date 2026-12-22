extends RefCounted
## n43 hunters: the shape a squad takes round a Rivet it sees, so a plan can be told from no plan
## without knowing its name: is somebody at his back, is somebody ahead of his run, how far do the
## gunmen stand, and how many attack at once (that one must NOT move with a plan).

const BACK_RAD: float = 1.9
const AHEAD_RAD: float = 0.9
const NEAR_M: float = 14.0
const RUNS_MPS: float = 1.2

var _ticks: int = 0
var _back: int = 0
var _runs: int = 0
var _ahead: int = 0
var _guns: int = 0
var _gun_m: float = 0.0
var _busy: int = 0
var _men: int = 0
var _men_back: int = 0
var _busy_max: int = 0


func observe(arena: CombatArena, squad: ArenaSquad) -> void:
	_ticks += 1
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


func to_dict() -> Dictionary:
	return {
		"back_share": snappedf(float(_back) / maxi(_ticks, 1), 0.001),
		"men_back": snappedf(float(_men_back) / maxi(_men, 1), 0.001),
		"ahead_share": snappedf(float(_ahead) / maxi(_runs, 1), 0.001),
		"gun_m": snappedf(_gun_m / maxi(_guns, 1), 0.01),
		"busy_mean": snappedf(float(_busy) / maxi(_ticks, 1), 0.001),
		"busy_max": _busy_max,
	}
