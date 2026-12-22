class_name SquadSlots
extends RefCounted
## n39 squad: slots around Rivet. Every wave member that sees him from inside RANGE_M gets its own
## bearing, spread evenly over the bearings that are open (inside the street, no wall in between),
## so the wave closes from all sides instead of arriving as one queue. The match keeps the
## members' order around him and takes the rotation with the least walking. A member at its slot
## weaves about it (WEAVE_RAD): a waiting foe threatens, it never stands. A gunman far from its
## slot is a runner: it lowers the gun and runs the arc past Rivet (a third of the wave at most,
## the rest keep shooting), so a wave that came down one end of the street closes the other.

const DIRS: int = 16
const PLAN_TICKS: int = 12
const RANGE_M: float = 13.0
const PROBE_M: float = 3.0
const WEAVE_RAD: float = 0.3
const WEAVE_TICKS: int = 96
const ARC_GAIN: float = 2.0
const RUN_RAD: float = 0.6
const ARRIVED_RAD: float = 0.3
const RUN_STEP_RAD: float = 0.8
const RUN_MIN_M: float = 5.0
## A slot change's cost per radian next to walking's (a runner half-way round is not turned back).
const KEEP_GAIN: float = 1.0
## Weapons whose carrier is driven by its own step (FoeRocket, FoeTurret, FoeWalker).
const OWN_GROUND: Array[StringName] = [&"rocket", &"turret_gun", &"war_cannon"]

var held: SquadRing = SquadRing.new()
var _bearing: Dictionary[int, float] = {}
var _runs: Dictionary[int, bool] = {}
var _spin: SquadSpin = SquadSpin.new()


func bearing(id: int) -> float:
	return _bearing.get(id, NAN)


func plan(pit: EnemyPit, map: GuardRouteMap) -> void:
	if pit.tick % PLAN_TICKS != 0:
		return
	var before: Dictionary[int, float] = _bearing.duplicate()
	_bearing.clear()
	var at: Dictionary[int, float] = {}
	var members: Array[EnemyAgent] = _members(pit, at)
	var all: PackedFloat32Array = SquadPlaybook.narrowed(pit, open_bearings(pit, map), members)
	var open: PackedFloat32Array = held.thin(_spin.turn(all, pit), members)
	if members.size() < 2 or open.is_empty():
		return _runs.clear()
	var best: int = 0
	var best_cost: float = INF
	for r: int in open.size():
		var cost: float = 0.0
		for k: int in members.size():
			var slot: float = _pick(open, r, k, members.size())
			cost += absf(angle_difference(at[members[k].id], slot))
			if before.has(members[k].id):
				cost += KEEP_GAIN * absf(angle_difference(before[members[k].id], slot))
		if cost < best_cost - 0.0001:
			best_cost = cost
			best = r
	for k: int in members.size():
		_bearing[members[k].id] = _pick(open, best, k, members.size())
	_pick_runners(members, at)


## Runners keep running until they arrive; free places go to whoever is farthest from its slot.
func _pick_runners(members: Array[EnemyAgent], at: Dictionary[int, float]) -> void:
	var off: Dictionary[int, float] = {}
	var far: Array[EnemyAgent] = []
	var kept: Dictionary[int, bool] = {}
	for e: EnemyAgent in members:
		off[e.id] = absf(angle_difference(at[e.id], _bearing[e.id]))
		if e.melee() or e.arch.speed_mps <= 0.0:
			continue
		if _runs.has(e.id) and off[e.id] > ARRIVED_RAD:
			kept[e.id] = true
		elif off[e.id] > RUN_RAD:
			far.append(e)
	far.sort_custom(
		func(a: EnemyAgent, b: EnemyAgent) -> bool:
			return off[a.id] > off[b.id] or (off[a.id] == off[b.id] and a.id < b.id)
	)
	var cap: int = maxi(1, members.size() / 3)
	for e: EnemyAgent in far:
		if kept.size() >= cap:
			break
		kept[e.id] = true
	_runs = kept


func slotted(id: int) -> bool:
	return _bearing.has(id)


func runs(id: int) -> bool:
	return _runs.has(id) and _bearing.has(id)


## The next stretch of a runner's arc: RUN_STEP_RAD round Rivet toward its slot, no closer than
## RUN_MIN_M (the route map and the street's edge bend it along the kerb).
func waypoint(e: EnemyAgent, pit: EnemyPit) -> Vector2:
	var out: Vector2 = e.pos - pit.rivet_pos
	var err: float = angle_difference(out.angle(), _bearing[e.id])
	var a: float = out.angle() + clampf(err, -RUN_STEP_RAD, RUN_STEP_RAD)
	var r: float = clampf(out.length(), RUN_MIN_M, maxf(RUN_MIN_M, e.arch.preferred_m))
	return pit.rivet_pos + Vector2.from_angle(a) * r


## A member that goes where its slot is: it strafes (no signature of its own), or its signature
## asks the slots (the thug's waiting circle, the contractor's shift). The planted, walled,
## paired and mounted kinds keep their own ground and take no slot from the others; nor do the
## n39 kinds whose own brains move them (all but the pouncer).
static func steerable(e: EnemyAgent, roster: EnemyRoster) -> bool:
	return steers(e.arch, roster)


static func steers(a: EnemyRoster.Archetype, roster: EnemyRoster) -> bool:
	if a.speed_mps <= 0.0 or a.id == &"shield_robot" or a.weapon.id in OWN_GROUND:
		return false
	if NewFoes.is_kind(a.id):  # n39 foes: only the pouncer walks to a slot
		return NewFoes.takes_slot(a.id)
	if a.sig == null or not FoeSig.on(roster, a.id):
		return true
	return a.sig.kind == &"charge" or a.sig.kind == &"shift"


## +1 or -1: the way round Rivet (the bearing grows or shrinks) that leads `e` to its slot; its
## own strafe side when it has no slot or stands on it.
func side(e: EnemyAgent, pit: EnemyPit) -> float:
	if not _bearing.has(e.id):
		return e.strafe_sign
	var err: float = angle_difference((e.pos - pit.rivet_pos).angle(), _bearing[e.id])
	return e.strafe_sign if absf(err) < WEAVE_RAD else signf(err)


## The members that see Rivet from inside RANGE_M, in their order round him, starting after the
## widest gap between two of them (a clump is never split by where the angle wraps). `at` gets
## each one's bearing from him.
static func _members(pit: EnemyPit, at: Dictionary[int, float]) -> Array[EnemyAgent]:
	var found: Array[EnemyAgent] = []
	for e: EnemyAgent in pit.agents:
		if not e.alive() or not e.sees or not steerable(e, pit.roster):
			continue
		if pit.tactics != null and pit.tactics.busy(e.id):
			continue
		if e.pos.distance_to(pit.rivet_pos) <= RANGE_M:
			found.append(e)
			at[e.id] = fposmod((e.pos - pit.rivet_pos).angle(), TAU)
	found.sort_custom(
		func(a: EnemyAgent, b: EnemyAgent) -> bool:
			return at[a.id] < at[b.id] or (at[a.id] == at[b.id] and a.id < b.id)
	)
	var start: int = 0
	var widest: float = -1.0
	for i: int in found.size():
		var gap: float = fposmod(at[found[i].id] - at[found[i - 1].id], TAU)
		if gap > widest + 0.0001:
			widest = gap
			start = i
	var out: Array[EnemyAgent] = []
	for i: int in found.size():
		out.append(found[(start + i) % found.size()])
	return out


static func _pick(open: PackedFloat32Array, r: int, k: int, n: int) -> float:
	return open[(r + (k * open.size()) / n) % open.size()]


## The bearings (radians, ascending) a body can stand on PROBE_M from Rivet.
static func open_bearings(pit: EnemyPit, map: GuardRouteMap) -> PackedFloat32Array:
	var out: PackedFloat32Array = PackedFloat32Array()
	for i: int in DIRS:
		var a: float = TAU * i / DIRS
		var p: Vector2 = pit.rivet_pos + Vector2.from_angle(a) * PROBE_M
		if pit.bounds.has_point(p) and (map == null or map.clear_line(pit.rivet_pos, p)):
			@warning_ignore("return_value_discarded")
			out.append(a)
	return out


## EnemyBrain.strafe with the sideways term steered at the member's slot: hold `ring` metres
## and walk the arc to the bearing (a long way round at up to walking speed), then weave.
func strafe(e: EnemyAgent, pit: EnemyPit, ring: float) -> Vector2:
	if not _bearing.has(e.id):
		if SquadApproach.street(pit) and e.pos.distance_to(pit.rivet_pos) > RANGE_M:
			if not e.melee() and steerable(e, pit.roster):
				return SquadApproach.velocity(e, pit)
		return EnemyBrain.strafe(e, pit.rivet_pos, ring)
	var to: Vector2 = pit.rivet_pos - e.pos
	var dist: float = maxf(to.length(), 0.001)
	var dir: Vector2 = to / dist
	var here: float = (-to).angle()
	var phase: float = float((pit.tick + e.id * 37) % WEAVE_TICKS) / WEAVE_TICKS
	var err: float = angle_difference(here, _bearing[e.id] + WEAVE_RAD * sin(TAU * phase))
	var pace: float = lerpf(
		e.arch.strafe_mps, e.arch.speed_mps, clampf(absf(err) - RUN_RAD, 0.0, 1.0)
	)
	var tangent: Vector2 = Vector2(-sin(here), cos(here))
	var radial: float = clampf(dist - ring, -1.0, 1.0)
	return dir * radial * e.arch.speed_mps + tangent * clampf(err * ARC_GAIN, -1.0, 1.0) * pace
