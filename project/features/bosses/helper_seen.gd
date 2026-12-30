class_name HelperSeen
extends RefCounted
## n45 (`--seen-helper-n45`, a part of BossBeat): the helper who strikes is one the player can see.
## A boss is drawn tall, so the floor north of him is behind him. A helper who would come to stand
## there, or where the boss is about to walk, goes past on the side that frees him, and one who
## could swing from there takes the step first (guard_room.json `seen`), then raises his arm. What
## the step costs comes off the idle end of his cooldown, and after `patience` he strikes from
## where he is. Places only, never the drawing.

const FLAG: String = "--seen-helper-n45"
## A place another helper stands on costs this many metres of walking.
const TAKEN_M: float = 2.0
## The way out he has chosen looks this much (m) nearer to him: he does not turn on his heel.
const KEEP_M: float = 1.2
## He looks this far ahead of his own walk (m).
const AHEAD_M: float = 0.5
## He is asked this far (m) before he is in reach: he swings on the tick he gets there.
const EDGE_M: float = 0.15

var rules: GuardRules = GuardRules.shipped()
## The floor the boss hides now and on his next steps at Rivet (look()).
var shade: Rect2 = Rect2()
## Ticks a helper has put his blow off for the step, and over all of them (the dev lab's).
var waited: Dictionary[int, int] = {}
var steps: int = 0
## The way out each one has chosen: 0 left, 1 right, 2 over the top; -1 none.
var _side: Dictionary[int, int] = {}
var _boss: BossFight
var _floor: Rect2


## Null with the flag off, or for a boss without a row.
static func enrol(boss: BossFight, ground: Rect2) -> HelperSeen:
	if not LaunchArgs.on(FLAG) or not GuardRules.shipped().hides.has(boss.spec.id):
		return null
	var s: HelperSeen = HelperSeen.new()
	s._boss = boss
	s._floor = ground
	return s


## First of all each tick: where his drawing covers more than half of a helper, with Rivet at `r`.
func look(r: Vector2) -> void:
	shade = Rect2()
	if _boss.state == BossFight.State.DEFEATED:
		return
	var hide: Vector3 = rules.hides[_boss.spec.id]
	var b: Vector2 = _boss.body.pos
	shade = Rect2(b.x - hide.x, b.y - hide.y, hide.x * 2.0, hide.y)
	var walk: Vector2 = (r - b).limit_length(hide.z)
	shade = shade.merge(Rect2(shade.position + walk, shade.size))


## A helper who stands at `at`, or `air` metres beside it, is hidden or soon will be.
func covered(at: Vector2, air: float = 0.0) -> bool:
	return shade.has_area() and shade.grow_individual(air, air, air, 0.0).has_point(at)


## After BossBeat and GuardRoom, before the helpers step: he who is hidden, or walks into it, goes
## for free ground.
func step(helpers: Array[BossFight], tick: int, r: Vector2, walls: ArenaWalls) -> void:
	for f: BossFight in helpers:
		match f.state:
			BossFight.State.IDLE:
				_idle(f, helpers, tick, r, walls)
			BossFight.State.WINDUP:
				_back_date(f)
				if not f.locked and covered(f.body.pos, rules.seen_air_m):  # BossBeat holds him
					var to: Vector2 = free_spot(f, helpers, r, walls) - f.body.pos
					f.body.pos += to.limit_length(rules.sidestep_m)
			_:
				waited[f.body.id] = 0


func _idle(
	f: BossFight, helpers: Array[BossFight], tick: int, r: Vector2, walls: ArenaWalls
) -> void:
	var m: GuardMoves = f.moves as GuardMoves
	if m == null:
		return
	var swing: BossAttack = f.spec.attacks[f.spec.phases[f.phase].attacks[0]]
	var out: Vector2 = f.body.pos - r
	var near: bool = out.length() <= swing.max_m + EDGE_M
	var way: Vector2 = m.way if m.way != Vector2.INF else r
	var next: Vector2 = f.body.pos + (way - f.body.pos).limit_length(AHEAD_M)
	if not near:  # where he will be when he can swing
		next = r + out.normalized() * swing.max_m
	if not covered(next, rules.seen_air_m) and not covered(f.body.pos, rules.seen_air_m):
		_side[f.body.id] = -1
		return
	var to: Vector2 = free_spot(f, helpers, r, walls)
	if to == f.body.pos and covered(to):
		return
	m.way = to
	m.hurry = rules.hurry_k
	if near and covered(f.body.pos) and _could(f, swing, tick) and _wait(f):
		f.t = f.spec.phases[f.phase].gap - 2


## One more tick before his blow; false when his patience is out.
func _wait(f: BossFight) -> bool:
	var n: int = waited.get(f.body.id, 0)
	if n >= rules.seen_wait:
		return false
	waited[f.body.id] = n + 1
	steps += 1
	return true


static func _could(f: BossFight, swing: BossAttack, tick: int) -> bool:
	return tick >= f.ready_at.get(swing.id, 0) and f.t + 1 >= f.spec.phases[f.phase].gap


## His cooldown runs from the tick he could have swung, so the next blow comes when it would have.
func _back_date(f: BossFight) -> void:
	f.ready_at[f.attack.id] -= waited.get(f.body.id, 0)
	waited[f.body.id] = 0


## The nearest place he can swing from where the boss does not hide him: past either side of the
## drawing or over its top, open floor, no other helper on it. His own place when there is none.
func free_spot(f: BossFight, helpers: Array[BossFight], r: Vector2, walls: ArenaWalls) -> Vector2:
	var at: Vector2 = f.body.pos
	var edge: Rect2 = shade.grow(rules.seen_air_m + 0.05)
	var spots: Array[Vector2] = [
		_within(Vector2(edge.position.x, at.y), r, true),
		_within(Vector2(edge.end.x, at.y), r, true),
		_within(Vector2(at.x, edge.position.y), r, false),
	]
	var best: Vector2 = at
	var least: float = INF
	var was: int = _side.get(f.body.id, -1)
	for i: int in spots.size():
		var p: Vector2 = spots[i]
		if p == Vector2.INF or not _open(p, f.body.radius_m, walls):
			continue
		var cost: float = p.distance_to(at) - (KEEP_M if i == was else 0.0)
		for o: BossFight in helpers:
			if (
				o != f
				and o.state != BossFight.State.DEFEATED
				and rules.apart_at(p, o.body.pos) < 1.0
			):
				cost += TAKEN_M
		if cost < least:
			least = cost
			best = p
			_side[f.body.id] = i
	return best


## `p` moved along the edge it stands on until Rivet is in a blow's reach; INF when he never is.
func _within(p: Vector2, r: Vector2, upright: bool) -> Vector2:
	var off: float = absf(p.x - r.x) if upright else absf(p.y - r.y)
	if off > rules.seen_reach_m:
		return Vector2.INF
	var room: float = sqrt(rules.seen_reach_m * rules.seen_reach_m - off * off)
	if upright:
		return Vector2(p.x, clampf(p.y, r.y - room, r.y + room))
	return Vector2(clampf(p.x, r.x - room, r.x + room), p.y)


func _open(p: Vector2, radius: float, walls: ArenaWalls) -> bool:
	if not _floor.grow(-radius).has_point(p):
		return false
	return walls == null or walls.push_out(p, radius) == p


func write_state(out: StreamPeerBuffer) -> void:
	for id: int in waited:
		out.put_32(id)
		var side: int = _side.get(id, -1)
		out.put_32(waited[id])
		out.put_32(side)
