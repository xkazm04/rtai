class_name GuardApart
extends RefCounted
## n45 (`--cult-apart-n45`, a part of BossBeat): two of a boss's helpers are two men. A helper whose
## aim is fixed, who lunges or gets his breath back does not move out of anybody's way, so whoever
## is still free to walk does: when he stands in another's drawn body, or walks into it, he takes
## the open way that clears it and keeps Rivet in reach (guard_room.json `apart`). The last word on
## a walk, after GuardRoom and HelperSeen; never when he strikes, and nobody waits.

const FLAG: String = "--cult-apart-n45"
const DIRS: int = 16
## What a way is worth: clear of the other man (1 = wholly), along his own way, nearer Rivet while
## he is out of reach (for each metre), the way he took last tick; and what the boss's shade costs.
const CLEAR_K: float = 4.0
const OWN_K: float = 0.5
const NEAR_K: float = 1.0
const KEEP_K: float = 0.25
const SHADE_K: float = 1.0

var rules: GuardRules = GuardRules.shipped()
## Ticks a helper walked another way than he would have, over all of them (the dev lab's).
var turned: int = 0
var _way: Dictionary[int, int] = {}
var _gave: Dictionary[int, Vector2] = {}
var _floor: Rect2


## Null with the flag off.
static func enrol(ground: Rect2) -> GuardApart:
	if not LaunchArgs.on(FLAG):
		return null
	var a: GuardApart = GuardApart.new()
	a._floor = ground
	return a


## `seen` may be null: what the boss's drawing hides then costs nothing.
func step(helpers: Array[BossFight], r: Vector2, walls: ArenaWalls, seen: HelperSeen) -> void:
	for f: BossFight in helpers:
		var m: GuardMoves = f.moves as GuardMoves
		if f.state != BossFight.State.IDLE or m == null:
			_way[f.body.id] = -1
			continue
		if m.way == _gave.get(f.body.id, Vector2.INF):  # nobody has said anything newer
			m.way = Vector2.INF
			m.hurry = 1.0
		_gave[f.body.id] = Vector2.INF
		_one(f, helpers, r, walls, seen)


func _one(
	f: BossFight, helpers: Array[BossFight], r: Vector2, walls: ArenaWalls, seen: HelperSeen
) -> void:
	var m: GuardMoves = f.moves as GuardMoves
	var at: Vector2 = f.body.pos
	var own: Vector2 = Vector2.ZERO
	if m.way != Vector2.INF:
		own = (m.way - at).limit_length(1.0)
	elif at.distance_to(r) > m.keep_m:
		own = (r - at).normalized()
	var here: float = clear(f, at, helpers)
	if minf(here, clear(f, at + own * rules.apart_look_m, helpers)) >= rules.apart_near:
		_way[f.body.id] = -1
		return
	var was: int = _way.get(f.body.id, -1)
	var best: int = -1
	var most: float = -INF
	for i: int in DIRS:
		var dir: Vector2 = Vector2.from_angle(TAU * i / DIRS)
		var p: Vector2 = at + dir * rules.apart_look_m
		if not _open(p, f.body.radius_m, walls):
			continue
		var worth: float = CLEAR_K * minf(clear(f, p, helpers), 1.0) + OWN_K * dir.dot(own)
		worth -= NEAR_K * maxf(p.distance_to(r) - reach(f), 0.0)
		worth += KEEP_K * float(i == was)
		worth -= SHADE_K * float(seen != null and seen.covered(p, rules.seen_air_m))
		if worth > most:
			most = worth
			best = i
	_way[f.body.id] = best
	if best < 0:
		return
	turned += 1
	m.way = at + Vector2.from_angle(TAU * best / DIRS)
	m.hurry = maxf(m.hurry, rules.hurry_k)
	_gave[f.body.id] = m.way


## How clear of the nearest other helper a drawn body at `p` is (1: they do not touch).
func clear(f: BossFight, p: Vector2, helpers: Array[BossFight]) -> float:
	var least: float = INF
	for o: BossFight in helpers:
		if o != f and o.state != BossFight.State.DEFEATED:
			least = minf(least, rules.apart_at(p, o.body.pos))
	return least


## How far from Rivet he can swing.
static func reach(f: BossFight) -> float:
	return f.spec.attacks[f.spec.phases[f.phase].attacks[0]].max_m


func _open(p: Vector2, radius: float, walls: ArenaWalls) -> bool:
	if not _floor.grow(-radius).has_point(p):
		return false
	return walls == null or walls.push_out(p, radius) == p


func write_state(out: StreamPeerBuffer) -> void:
	for id: int in _way:
		out.put_32(id)
		out.put_32(_way[id])
