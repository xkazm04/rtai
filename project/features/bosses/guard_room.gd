class_name GuardRoom
extends RefCounted
## n45 (`--guard-room-n45`): a boss's helpers come at Rivet from different sides, with air between
## them. Each has a side (GuardSides); on the way they give each other the room their DRAWN bodies
## need, and nobody waits behind the boss's drawing (guard_room.json). Where, never when: a helper
## in reach swings as soon as he may, wherever he stands (when a blow may land is BossBeat's).

const FLAG: String = "--guard-room-n45"
## A pull or a push smaller than this is not worth a step.
const STILL: float = 0.2
## Coming in he gives way at most this much sideways for each metre forward.
const SWERVE: float = 0.6
## Air between a helper and the boss he walks past.
const PAST_M: float = 0.2
## A lane's width and what counts as crowded, in bodies as drawn; who belongs to a bunch, metres.
const LANE: float = 1.2
const CLOSE: float = 1.25
const BUNCH_M: float = 4.0
## The one ahead is this far off before he who trails hurries, in bodies as drawn.
const FREE: float = 2.0
## Sideways, for each metre forward and metre off the lane.
const LANE_PULL: float = 3.0

var rules: GuardRules = GuardRules.shipped()
var sides: GuardSides
var _boss: BossFight


func _init(boss: BossFight, ground: Rect2) -> void:
	_boss = boss
	sides = GuardSides.new(boss, ground)


## Null with the flag off.
static func enrol(boss: BossFight, ground: Rect2) -> GuardRoom:
	return GuardRoom.new(boss, ground) if LaunchArgs.on(FLAG) else null


## The walk of a new helper, in place of the straight one.
func walk_for(f: BossFight) -> void:
	var m: GuardMoves = GuardMoves.new()
	m.keep_m = f.moves.keep_m
	f.moves = m


## Before the helpers step: who goes where.
func step(helpers: Array[BossFight], tick: int, r: Fighter, walls: ArenaWalls) -> void:
	var up: Array[BossFight] = []
	for f: BossFight in helpers:
		if _up(f):
			up.append(f)
	if tick % rules.plan_ticks == 0:
		sides.plan(up, r.pos, walls)
	for f: BossFight in up:
		var m: GuardMoves = f.moves as GuardMoves
		if m != null:
			m.way = _way(f, up, r.pos) if sides.bearing.has(f.body.id) else Vector2.INF
			m.hurry = _hurry(f, m.way, up, r.pos)
		if f.state == BossFight.State.WINDUP and not f.locked:
			_sidestep(f, up, r.pos)


## His pace coming in: a step aside is on top of it, and whoever is not the nearest makes up for
## the longer way his lane is. In reach, and alone, he walks as ever.
func _hurry(f: BossFight, way: Vector2, up: Array[BossFight], r: Vector2) -> float:
	var far: float = f.body.pos.distance_to(r)
	if way == Vector2.INF or far <= rules.reach_m:
		return 1.0
	var behind: bool = false
	var free: bool = true
	for o: BossFight in up:
		if o.body.pos.distance_to(r) < far:
			behind = true
			free = free and rules.apart(f, o) > FREE
	var trail: float = rules.trail_k if behind and free else 1.0
	return minf(way.distance_to(f.body.pos) * trail, rules.hurry_k)


## Where he walks this tick. Out of reach he comes in, a little toward his side, and gives way only
## sideways: nobody loses a swing to good manners. In reach he goes round to his place.
func _way(f: BossFight, up: Array[BossFight], r: Vector2) -> Vector2:
	var at: Vector2 = f.body.pos
	var out: Vector2 = at - r
	var err: float = angle_difference(out.angle(), sides.bearing[f.body.id])
	if out.length() > rules.reach_m:
		var side: Vector2 = out.normalized().orthogonal()
		var lean: float = (
			clampf(err / rules.turn_rad, -1.0, 1.0) * rules.lean_k + _off_lane(f, up, r) * LANE_PULL
		)
		lean = _past(f, up, out, side, clampf(lean, -SWERVE, SWERVE))
		return at - out.normalized() + side * lean
	var ring: float = sides.ring[f.body.id]
	var a: float = out.angle() + clampf(err, -rules.turn_rad, rules.turn_rad)
	var far: float = ring if absf(err) <= rules.turn_rad else maxf(ring, out.length())
	var want: Vector2 = (r + Vector2.from_angle(a) * far - at).limit_length(1.0)
	var push: Vector2 = _push(f, up)
	if want.dot(push) < 0.0:  # never into somebody to get to his place
		want = want.slide(push.normalized())
	want += push
	return at + want if want.length() > STILL else at


## Coming in with others close by, each keeps a lane one drawn body wide: in the order they have
## from side to side, about the bunch's own middle. Metres he is off his lane (0: he has room).
func _off_lane(f: BossFight, up: Array[BossFight], r: Vector2) -> float:
	var bunch: Array[BossFight] = []
	var middle: Vector2 = Vector2.ZERO
	var crowded: bool = false
	for o: BossFight in up:
		if o.state == BossFight.State.IDLE and o.body.pos.distance_to(f.body.pos) <= BUNCH_M:
			bunch.append(o)
			middle += o.body.pos
			crowded = crowded or (o != f and rules.apart(f, o) < CLOSE)
	if not crowded:
		return 0.0
	middle /= bunch.size()
	var side: Vector2 = (middle - r).normalized().orthogonal()
	var mine: float = (f.body.pos - middle).dot(side)
	var rank: float = (1 - bunch.size()) * 0.5
	for o: BossFight in bunch:
		var his: float = (o.body.pos - middle).dot(side)
		rank += float(his < mine or (his == mine and o.body.id < f.body.id))
	return rank * LANE / (side / rules.body_m).length() - mine


## While he waits his turn with his arm up (BossBeat: his aim is free till he is let go) he steps
## aside, slowly and never out of his blow's reach, when somebody stands in front of him: a raised
## arm is there to be seen. A fixed aim never moves.
func _sidestep(f: BossFight, up: Array[BossFight], r: Vector2) -> void:
	var push: Vector2 = _push(f, up)
	if push.length() <= STILL:
		return
	var out: Vector2 = f.body.pos - r
	if out.length() > rules.reach_m and push.dot(out) > 0.0:
		push = push.slide(out.normalized())
	f.body.pos += push.normalized() * rules.sidestep_m


## Who stands between him and Rivet, he heads past from afar: a helper planted in his blow on the
## side he leans to, the boss in front of his drawing rather than behind it.
func _past(f: BossFight, up: Array[BossFight], out: Vector2, side: Vector2, lean: float) -> float:
	var way: float = lean
	var room: float = 1.0 / (side / rules.body_m).length()
	for o: BossFight in up:
		if (
			o != f
			and o.state != BossFight.State.IDLE
			and o.body.pos.distance_to(f.body.pos) < BUNCH_M
		):
			way = _round(f.body.pos, o.body.pos, o.body.pos, room, out, side, way)
	if not _up(_boss):
		return way
	room = _boss.body.radius_m + f.body.radius_m + PAST_M
	return _round(f.body.pos, _boss.body.pos, rules.shade(_boss), room, out, side, way)


## `lean`, or as much more as takes a man at `at` past `o` with `room` to spare, on the side away
## from `off`.
static func _round(
	at: Vector2, o: Vector2, off: Vector2, room: float, out: Vector2, side: Vector2, lean: float
) -> float:
	var ahead: float = (at - o).dot(out.normalized())
	if ahead <= 0.0 or ahead > out.length():
		return lean
	var hid: float = (off - at).dot(side)
	var way: float = -1.0 if hid > 0.0 or (hid == 0.0 and lean < 0.0) else 1.0
	var need: float = (room + (o - at).dot(side) * way) / maxf(ahead, 0.5)
	var own: float = lean * way
	return lean if own >= need else minf(need + maxf(own, 0.0), 1.0) * way


static func _up(f: BossFight) -> bool:
	return f.state != BossFight.State.DEFEATED


## The push off the other helpers and out of the boss's shade.
func _push(f: BossFight, up: Array[BossFight]) -> Vector2:
	var sum: Vector2 = Vector2.ZERO
	for o: BossFight in up:
		if o != f:
			sum += GuardRules.push_off(f.body.pos, o.body.pos, rules.body_m, f.body.id < o.body.id)
	if _up(_boss):
		sum += GuardRules.push_off(f.body.pos, rules.shade(_boss), rules.boss_m, false)
	return sum


func write_state(out: StreamPeerBuffer) -> void:
	sides.write_state(out)
