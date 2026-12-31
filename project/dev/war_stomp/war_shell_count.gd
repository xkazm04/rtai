class_name WarShellCount
extends RefCounted
## n45 war-shell (dev): the same for the machine's cannon (`GTAI_STOMP_SHELLS=1`). Rivet stands in
## its band; from the shot on he walks off, each time another way and faster (0 to 5.5 m/s). One
## row a shell: the ticks before the landing at which something was first seen, and the clear floor
## between Rivet's body and what is drawn when it hurts him (switch on: the ring is left out).

const BAND_M: float = 10.0
const WALK_STEP: float = 0.5
const SPOTS: PackedVector2Array = [
	Vector2.ZERO, Vector2(0.0, -1.7), Vector2(0.0, 1.7), Vector2(1.5, 0.8)
]
const TELL_AT: PackedInt32Array = [60, 30, 4]
const FLIGHT_AT: PackedInt32Array = [2, 12, 24, 36, 46]
const AFTER_AT: PackedInt32Array = [0, 4, 9, 20]
## The dust is asked for its place this many ticks after the hit, as n45 shell-shadow did.
const SOON: int = 8

var rows: Array[Dictionary] = []
var _row: Dictionary = {}
var _start: Vector2 = Vector2.INF
var _home: Vector2 = Vector2.INF
var _shell: FoeRocketFlight.Round = null
var _age: int = -1
var _hp: float = 0.0


## The name of the still to keep this tick ("" = none).
func watch(arena: CombatArena, foe: Fighter, mind: SquadMind, card: Sprite2D) -> String:
	var e: EnemyAgent = mind.agent
	if not _start.is_finite():
		_start = arena.rivet.pos
		_home = _start
	if e.state == EnemyAgent.State.WINDUP and not mind.walker.attack.melee:
		if _row.is_empty():
			_row = {"n": rows.size(), "tell": e.timer + 1, "body": 0, "flight": 0}
			_age = -1
		if _row["body"] == 0 and absf(card.rotation) > 0.03:
			_row["body"] = e.timer
		arena.rivet.pos = _home
		return "s%02d_tell_%02d" % [rows.size(), e.timer] if e.timer in TELL_AT else ""
	if _row.is_empty():
		return _after(arena, foe)
	for s: Shot in arena.shots:
		if s is FoeRocketFlight.Round and s.shooter_id == foe.id:
			_shell = s
			return _fly(arena)
	return _landed(arena) if _shell != null else ""


func _fly(arena: CombatArena) -> String:
	_row["flight"] += 1
	_hp = arena.rivet.hp
	var way: Vector2 = Vector2.from_angle(deg_to_rad(90.0 + 150.0 * rows.size()))
	arena.rivet.pos += way * WALK_STEP * rows.size() * SimClock.TICK_DT
	var n: int = _row["flight"]
	return "s%02d_fly_%02d" % [rows.size(), n] if n in FLIGHT_AT else ""


func _landed(arena: CombatArena) -> String:
	var b: Vector3 = arena.areas.blasts[-1]
	var at: Vector2 = Vector2(b.x, b.y)
	var off: float = at.distance_to(arena.rivet.pos) - arena.rivet.radius_m
	var shown: float = WarShell.shade(1.0).x if WarStomp.on() else b.z
	_row["from_m"] = snappedf(maxf(off, 0.0), 0.01)
	_row["hurt"] = arena.rivet.hp < _hp or arena.tick - arena.rivet.hurt_tick <= 1
	_row["off_tell"] = snappedf(maxf(off - shown, 0.0), 0.01)
	_row["off_burst"] = snappedf(maxf(minf(off - b.z * BlastRing.K, _dust(b, arena)), 0.0), 0.01)
	rows.append(_row)
	Log.info("war_shell", JSON.stringify(_row))
	_row = {}
	_shell = null
	_age = 0
	return "s%02d_hit_00" % (rows.size() - 1)


## Clear floor from Rivet to the nearest roll of dust in the first ticks.
func _dust(b: Vector3, arena: CombatArena) -> float:
	var near: float = INF
	if not WarStomp.on():
		return near
	var at: Vector2 = Vector2(b.x, b.y)
	var all: int = (
		WarStompDust.many(WarStompDust.PUFFS, b.z) + WarStompDust.many(WarStompDust.INNER, b.z)
	)
	for i: int in all:
		for age: int in SOON:
			var r: Vector3 = WarStompDust.roll_at(at, i, b.z, float(age))
			var gap: float = Vector2(r.x, r.y).distance_to(arena.rivet.pos) - r.z * 0.8
			near = minf(near, gap - arena.rivet.radius_m)
	return near


func _after(arena: CombatArena, foe: Fighter) -> String:
	if _age < 0:
		return ""
	_age += 1
	if _age == 40:  # another spot for the next one: not on the rubble of the last
		var n: int = rows.size()
		_home = _start + SPOTS[n / 3 % SPOTS.size()] + Vector2(3.0 * float(n % 3), 0.0)
		arena.rivet.pos = _home
		foe.pos = _home + Vector2.LEFT * BAND_M
	return "s%02d_hit_%02d" % [rows.size() - 1, _age] if _age in AFTER_AT else ""
