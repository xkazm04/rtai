class_name SquadEars
extends RefCounted
## n43 hunters: what the squad hears of Rivet while nobody sees him. A noise reaches the members
## inside its radius and says roughly where: the farther the nearest ear, the rougher.
##   shot      his gun (the roster's hearing_m): it draws them, from any cover
##   landing   a bottle or canister he threw, where it LANDS: the throw itself is silent
##   hit       a member hurt out of sight calls where it came from
##   sprint, roll, swing   close by only; walking and standing still are silent
##   hum       nobody heard anything for HUM_AFTER ticks: his servos carry. A wide guess that
##             narrows each time, so a fight cannot stall on a squad that never finds him.

const LANDING_M: float = 20.0
const HIT_M: float = 14.0
const ROLL_M: float = 9.0
const SPRINT_M: float = 8.0
const SWING_M: float = 9.0
const CAR_M: float = 24.0
## Metres of error with an ear beside the noise, and per metre to the nearest ear.
const ERROR_M: float = 0.6
const ERROR_K: float = 0.12
## A gun in a held burst is one place: a new report at most this often.
const AGAIN_TICKS: int = 30
const HUM_AFTER: int = 6 * SimClock.TICK_RATE
const HUM_TICKS: int = 3 * SimClock.TICK_RATE
const HUM_ERROR_M: Array[float] = [6.0, 4.5, 3.0, 1.5]


class Report:
	extends RefCounted
	var at: Vector2
	var guess: bool = false


## The last noise the squad acted on (views draw it), and its kind.
var last_kind: StringName = &""
var last_tick: int = -1000
var _flying: Dictionary[Shot, Vector2] = {}
var _hurt: Dictionary[int, int] = {}
var _hums: int = 0
var _quiet: int = 0


## Once per tick. Null: nothing heard (or somebody sees him: then ears do not matter, but what is
## in the air and who is hurt is still followed).
func listen(arena: CombatArena, pit: EnemyPit, truth: Vector2, blind: int) -> Report:
	var landed: Vector2 = _landing(arena)
	var hit: bool = _member_hit(arena, pit)
	if blind == 0:
		_quiet = 0
		_hums = 0
		return null
	_quiet += 1
	var out: Report = null
	if landed.is_finite():
		out = _heard(pit, landed, LANDING_M, &"landing", true)
	if out == null and hit:
		out = _heard(pit, truth, HIT_M, &"hit")
	if out == null:
		out = _heard(pit, truth, _loud(arena, pit), &"rivet")
	if out != null:
		_quiet = 0
		_hums = 0
		return out
	return _hum(pit, truth)


## How far Rivet himself is heard this tick.
func _loud(arena: CombatArena, pit: EnemyPit) -> float:
	if arena.rivet.get_meta(ArenaCarSeat.SEATED, false):
		return CAR_M
	var read: RivetRead = RivetRead.of(arena)
	if read == null:
		return 0.0
	if read.shooting:
		return pit.roster.hearing_m
	if read.rolling:
		return ROLL_M
	if read.swinging:
		return SWING_M
	return SPRINT_M if read.sprinting else 0.0


func _heard(
	pit: EnemyPit, at: Vector2, reach: float, kind: StringName, now: bool = false
) -> Report:
	if reach <= 0.0 or (not now and pit.tick - last_tick < AGAIN_TICKS):
		return null
	var near: float = INF
	for e: EnemyAgent in pit.agents:
		if e.alive():
			near = minf(near, e.pos.distance_to(at))
	if near > reach:
		return null
	last_kind = kind
	last_tick = pit.tick
	return _noise(pit, at, ERROR_M + ERROR_K * near)


func _hum(pit: EnemyPit, truth: Vector2) -> Report:
	if _quiet < HUM_AFTER + _hums * HUM_TICKS:
		return null
	var out: Report = _noise(pit, truth, HUM_ERROR_M[mini(_hums, HUM_ERROR_M.size() - 1)])
	out.guess = true
	_hums += 1
	last_kind = &"hum"
	last_tick = pit.tick
	return out


## `at` put off by `error` metres, the way drawn from the tick (no RNG stream is touched).
func _noise(pit: EnemyPit, at: Vector2, error: float) -> Report:
	var out: Report = Report.new()
	var a: float = TAU * float(hash(Vector2i(pit.tick, 43)) & 0xffff) / 65536.0
	out.at = (at + Vector2.from_angle(a) * error).clamp(pit.bounds.position, pit.bounds.end)
	return out


## Where a thrown weapon of his came down this tick (INF: none did).
func _landing(arena: CombatArena) -> Vector2:
	var out: Vector2 = Vector2.INF
	var now: Dictionary[Shot, Vector2] = {}
	for s: Shot in arena.shots:
		if s.from_rivet and s.spec != null and s.spec.kind == WeaponSpec.Kind.THROWN:
			now[s] = s.pos
	for s: Shot in _flying:
		if not now.has(s):
			out = s.pos
	_flying = now
	return out


## True when a member lost health since the last tick.
func _member_hit(arena: CombatArena, pit: EnemyPit) -> bool:
	var any: bool = false
	for h: Fighter in arena.hostiles:
		if not arena.squad_ai.owns(h):
			continue
		var was: int = _hurt.get(h.id, -1)
		any = any or (h.hurt_tick > was and h.hurt_tick >= pit.tick - 1)
		_hurt[h.id] = h.hurt_tick
	return any
