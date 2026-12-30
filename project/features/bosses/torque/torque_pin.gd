class_name TorquePin
extends RefCounted
## --torque-pin-n45: Torque leaves Rivet a side. Beside a car, a crate or the kerb his own body can
## be the last wall of a corner. He looks which ways the walls leave open from Rivet's spot to the
## middle of the street (TorqueWaysOut). If he stands across all of them he walks, at his prowl and
## facing Rivet, to the nearest spot that frees one, in his tell too until he plants, and as he
## recovers. A step of his own that would shut the last way is not taken, and his spin lands beside
## the way. His blows, reach and speeds stay.

const FLAG: String = "--torque-pin-n45"
const RAYS: int = 16
## From further off he shuts nothing, wherever his next leap lands.
const NEAR_M: float = 7.0
## Room he leaves beside his body.
const SPARE_M: float = 0.12
const SPOTS_M: Array[float] = [1.7, 1.9, 2.1, 2.3, 2.5, 2.9, 3.4, 3.9]
## Kept inside his blow's reach by this.
const REACH_SPARE_M: float = 0.1
## The walls are asked again when Rivet has moved this far, or after this long (a car came).
const MOVED_M: float = 0.15
const STALE_TICKS: int = 10

var on: bool = LaunchArgs.on(FLAG)
## Where he is going to free a way (INF: none is shut).
var goal: Vector2 = Vector2.INF
## Ticks spent giving way, for the numbers.
var given: int = 0
var _tuning: TorqueTuning
var _rivet: Vector2 = Vector2.INF
var _ways: Array[PackedVector2Array] = []
var _asked_at: Vector2 = Vector2.INF
var _asked: int = 0


func _init(tuning: TorqueTuning) -> void:
	_tuning = tuning


## Every tick before he acts: looks, and in a tell or a recovery takes the step.
func step(f: BossFight, rivet: Vector2, rivet_r: float) -> void:
	var was: Vector2 = goal
	goal = Vector2.INF
	_rivet = rivet
	if not on or TorqueGround.walls_of(f) == null or f.body.pos.distance_to(rivet) > NEAR_M:
		_ways.clear()
		_asked_at = Vector2.INF
		return
	if _asked_at.distance_to(rivet) > MOVED_M or f.now() - _asked >= STALE_TICKS:
		_asked_at = rivet
		_asked = f.now()
		var ground: Rect2 = f.track.walk.route().floor_rect()
		_ways = TorqueWaysOut.of(TorqueGround.walls_of(f), ground, rivet, rivet_r)
	if _ways.is_empty() or leaves_way(f.body.pos):
		return
	goal = was if was != Vector2.INF and _fits(f, was) else _spot(f)
	if goal != Vector2.INF and _on_his_feet(f):
		f.body.pos = _toward(f)
		given += 1


## The spin comes down where its ring holds Rivet as before and Torque is not in the way out.
func land(f: BossFight) -> void:
	if _ways.is_empty() or f.attack.id != TorqueMoves.SPIN or leaves_way(f.origin):
		return
	var best: Vector2 = Vector2.INF
	for at: Vector2 in _round_rivet(f, f.attack.radius_m - REACH_SPARE_M):
		if at.distance_to(f.origin) >= best.distance_to(f.origin):
			continue
		if at.distance_to(f.body.pos) > f.attack.leap_m or not _fits(f, at):
			continue
		if TorqueGround.clear(f, f.body.pos, at):
			best = at
	f.origin = best if best != Vector2.INF else f.origin


## Between blows, after his own step from `from`.
func hold(f: BossFight, from: Vector2) -> void:
	if _ways.is_empty() or f.state != BossFight.State.IDLE or f.brain.mover.dashing():
		return
	if goal != Vector2.INF:
		f.body.pos = from
		f.body.pos = _toward(f)
		given += 1
	elif not leaves_way(f.body.pos):
		f.body.pos = from


## Does he leave a way when he stands at `at`?
func leaves_way(at: Vector2) -> bool:
	return TorqueWaysOut.any_clear(_ways, at, touch_m() + SPARE_M)


## How far apart their centres are when he and Rivet touch.
static func touch_m() -> float:
	var t: BodyTable = ArenaBodies.table()
	return t.radius(RivetBody.CLASS) + t.radius(&"boss")


## A blow pushed Rivet into a gap narrower than he is (a prop a metre off the kerb). The guard of
## his walk (PlayerVault.guard_move) would hold his feet there for good, since no step in it ends
## clear: in there he walks as the walls let him.
static func wedged(probe: VaultProbe, me: Fighter) -> bool:
	return LaunchArgs.on(FLAG) and not probe.clear_at(me.pos, me.radius_m)


func write_state(out: StreamPeerBuffer) -> void:
	if on:
		out.put_32(given)
		out.put_float(goal.x)
		out.put_float(goal.y)


## The nearest spot round Rivet that frees a way.
func _spot(f: BossFight) -> Vector2:
	var best: Vector2 = Vector2.INF
	for at: Vector2 in _round_rivet(f, SPOTS_M[-1]):
		if at.distance_to(f.body.pos) < best.distance_to(f.body.pos) and _fits(f, at):
			best = at
	return best


## Spots round Rivet, those past the edge of his floor drawn in to it.
func _round_rivet(f: BossFight, most: float) -> Array[Vector2]:
	var floor_in: Rect2 = f.track.walk.route().floor_rect().grow(-f.body.radius_m)
	var out: Array[Vector2] = []
	for m: float in SPOTS_M:
		for i: int in RAYS if m <= most else 0:
			var at: Vector2 = _rivet + Vector2.from_angle(TAU * i / RAYS) * m
			out.append(at.clamp(floor_in.position, floor_in.end))
	return out


func _fits(f: BossFight, at: Vector2) -> bool:
	var off: float = at.distance_to(_rivet)
	if off < touch_m() or off > SPOTS_M[-1] + SPARE_M or not leaves_way(at):
		return false
	return TorqueGround.room(f, at) and not TorqueGround.walls_of(f).blocks(f.body.pos, at)


## A tick of the walk there, round Rivet and never into him; in a tell never out of his reach.
func _toward(f: BossFight) -> Vector2:
	var from: Vector2 = f.body.pos
	var had: float = from.distance_to(_rivet)
	var pace: float = _tuning.prowl_mps * SimClock.TICK_DT
	var off: Vector2 = from.move_toward(goal, pace) - _rivet
	if off.length() < 0.01:
		return from
	var least: float = minf(touch_m(), had + pace)
	var most: float = INF
	if f.state == BossFight.State.WINDUP:
		most = maxf(f.attack.range_m - REACH_SPARE_M, had)
	var next: Vector2 = _rivet + off.normalized() * clampf(off.length(), least, maxf(least, most))
	return f.track.walk.route().legal(f, from, next)


## A tell of a hand he has not planted yet, or the way out of a blow. Leaps keep their own feet.
func _on_his_feet(f: BossFight) -> bool:
	if f.state in [BossFight.State.RECOVER, BossFight.State.CHECK]:
		return true
	if f.state != BossFight.State.WINDUP or f.locked:
		return false
	return f.attack.shape in [BossAttack.Shape.CONE, BossAttack.Shape.LINE]
