class_name RoamRounds
extends ArenaHook
## Night n40 roam: the city police's rounds reach Rivet on foot. A sim cop's round (a city sim
## projectile: before, it stopped on his body and hurt nothing) that comes within REACH_M of him,
## still flying at him, is handed to the arena as an enemy pistol round at the same spot and speed,
## at the squad's own pistol damage (enemies.json squad.own_weapon_damage): the arena's rules land
## it, so the guard turns it, the roll's i-frames let it pass, and otherwise it hurts. Officers in
## the fight pocket are arena fighters already; these are the ones still on the street.

const REACH_M: float = 2.5
const WEAPON: StringName = &"pistol"
## No fighter: Rivet is 0 and the arena's hostiles count up from 1.
const SHOOTER_ID: int = -7
const LEFT_M: float = 4.0
const MIN_MPS: float = 5.0

## Rounds handed to the arena so far (probe and hash).
var handed: int = 0
var damage: float = 1.2
var _last: Dictionary[int, Vector2] = {}
var _done: Dictionary[int, bool] = {}


func setup(_stage: ArenaStage, _ctx: WorldContext) -> void:
	damage = EnemyRoster.shipped(EnemyRoster.TABLE, true).own_damage.get(WEAPON, damage)


func step(stage: ArenaStage, _tick: int) -> void:
	var rivet: Fighter = stage.arena.rivet
	var seated: bool = rivet.get_meta(ArenaCarSeat.SEATED, false)
	if stage.follow == null or seated or not rivet.alive():
		_last.clear()
		return
	stage.arena.shots.append_array(take(stage.follow.sim.snapshot(), rivet.pos))


## The rounds of sim snapshot `snap` that reached `at` this tick, still flying at it, as arena
## rounds (each sim round once); remembers where every round was for the next tick's speed.
func take(snap: PackedFloat64Array, at: Vector2) -> Array[Shot]:
	var out: Array[Shot] = []
	var now: Dictionary[int, Vector2] = {}
	var i: int = 0
	while i < snap.size() and snap[i] < SimConst.SNAP_PROJ_BASE:
		i += SimConst.SNAP_STRIDE
	while i + 2 < snap.size():
		var id: int = int(snap[i])
		var p: Vector2 = Vector2(snap[i + 1], snap[i + 2])
		now[id] = p
		if not _done.has(id) and _last.has(id) and p.distance_to(at) <= REACH_M:
			var v: Vector2 = (p - _last[id]) / SimClock.TICK_DT
			if v.length() >= MIN_MPS and v.dot(at - p) > 0.0:
				out.append(round_at(p, v, damage))
				_done[id] = true
		i += SimConst.SNAP_PROJ_STRIDE
	for id: int in _done.keys():
		if not now.has(id):
			@warning_ignore("return_value_discarded")
			_done.erase(id)
	_last = now
	handed += out.size()
	return out


## An enemy pistol round at `p` flying `v` (m/s) that deals `hp` to Rivet.
static func round_at(p: Vector2, v: Vector2, hp: float) -> Shot:
	var s: Shot = Shot.new()
	s.pos = p
	s.origin = p
	s.vel = v
	s.from_rivet = false
	s.weapon = WEAPON
	s.size = Shot.SMALL
	s.damage = hp
	s.left_m = LEFT_M
	s.shooter_id = SHOOTER_ID
	return s


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(handed)
