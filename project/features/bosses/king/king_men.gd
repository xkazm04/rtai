class_name KingMen
extends RefCounted
## n45 (`--kings-men-n45`, render only): the men on King's car are the men who fight beside it.
## When the sim is about to put guards there (the gang's leap, the car's stall), that many riders
## jump: the nearest to each place go, in the air for the last AIR ticks, and touch down where
## and when the sim says. The rider's own cut-out becomes the guard, so nobody is there twice; his
## place on the car stays empty for good, because nobody gets back on. A man the worn car shakes off
## is thrown and lies. KingMenBody draws the jump, the landing and the fall.

const FLAG: String = "--kings-men-n45"
const AIR: int = 20
const COIL: int = 14
## A guard for whom nobody is left on the car comes over it: drawn behind the sim this long.
const LATE: int = 16
const HATCH: float = 6.0
## The share of a gap to the sim's place that is left after each tick.
const EASE: float = 0.8
const SPARE_M: float = 9.0

## Where Rivet is (metres); INF = nobody said.
var rivet: Vector2 = Vector2.INF
var body: KingMenBody = KingMenBody.new()
var shed: KingShed = KingShed.new()
var temper: KingTemper = KingTemper.new()
## What their feet and falls leave on the street, for KingGroundFx: [kind, where m, which way].
var marks: Array[Array] = []
## Where the boss's body and the car are (metres).
var _boss: Vector2 = Vector2.ZERO
var _car: Vector2 = Vector2.INF
## Ticks until the sim calls guards in; -1 = it does not now.
var _left: int = -1
## Rider -> how far from the boss's body as it is then he will stand (metres).
var _goal: Dictionary[int, Vector2] = {}
var _away: Dictionary[int, bool] = {}
var _shown: Dictionary[int, bool] = {}
## Guard -> the tick his feet met the ground; -> his drawn way from the sim's place (px).
var _landed: Dictionary[int, int] = {}
var _gap: Dictionary[int, Vector2] = {}
var _slip: Dictionary[int, Vector2] = {}


## Null with the flag off, and straight down (there is no height to jump there).
static func enrol() -> KingMen:
	return KingMen.new() if LaunchArgs.on(FLAG) and not ViewMode.shared().is_flat() else null


## First each frame: who is called down, and when.
func watch(f: BossFight, adds: BossAdds, rigs: Dictionary[int, CutRig]) -> void:
	_boss = f.body.pos
	_car = f.body.pos if KingBeats.riding(f) else (f.moves as KingMoves).car_at
	if adds == null:
		return
	var call: Vector2i = called(f)
	var n: int = mini(call.y, adds.cap - adds.standing())
	if adds.fights.any(func(g: BossFight) -> bool: return not rigs.has(g.body.id)):
		_left = 0  # they are there since this tick: gang() hands the bodies over
		return
	_left = call.x if n > 0 else -1
	if _left < 0:
		_goal.clear()
	elif _goal.is_empty() and _left <= AIR + COIL:
		_choose(f, places(f, adds, n))


## (ticks left, how many): the guards the sim is about to call; (-1, 0) = none.
static func called(f: BossFight) -> Vector2i:
	if f.state == BossFight.State.WINDUP and f.attack.adds_count > 0:
		return Vector2i(maxi(f.attack.windup - f.t, 0), f.attack.adds_count)
	var next: int = f.phase + 1
	if f.state == BossFight.State.TRANSITION and next < f.spec.phases.size():
		var p: BossSpec.Phase = f.spec.phases[next]
		var n: int = mini(p.adds_count, p.adds_max) if p.adds_max > 0 else p.adds_count
		return Vector2i(maxi(p.transition - f.t, 0), n)
	return Vector2i(-1, 0)


## Where the boss's body is when they come: King has jumped off the car by then (KingMoves).
static func base(f: BossFight) -> Vector2:
	if f.state == BossFight.State.TRANSITION and f.phase + 1 == KingBeats.foot(f):
		return f.body.pos + KingMoves.step_down(KingBeats.car_dir(f))
	return f.body.pos


## Where the next `n` guards will stand, from the boss's body (BossAdds.spawn's own order).
static func places(f: BossFight, adds: BossAdds, n: int) -> Array[Vector2]:
	var out: Array[Vector2] = []
	var spots: Array[Vector2] = f.spec.arena.add_spawns
	if spots.is_empty() or not f.spec.arena.adds_from_boss:
		return out
	var id: int = BossAdds.FIRST_ID + adds.fights.size()
	for i: int in n:
		out.append(spots[(id + i) % spots.size()])
	return out


## The shortest jumps first: nobody has to cross the car while a nearer man stands ready.
func _choose(f: BossFight, spots: Array[Vector2]) -> void:
	while not spots.is_empty():
		var best: float = INF
		var who: int = -1
		var to: int = 0
		for i: int in KingRigs.RIDERS.size():
			if _away.has(i) or _goal.has(i) or not KingBeats.rider_on(f, i):
				continue
			for k: int in spots.size():
				var to_him: Vector2 = base(f) + spots[k] - f.body.pos
				var d: float = KingRigs.ride_m(f, i).distance_to(to_him)
				if d < best:
					best = d
					who = i
					to = k
		if who < 0:
			return
		_goal[who] = spots[to]
		spots.remove_at(to)


## Rider `i` has left the car (jumped, or was thrown).
func away(i: int) -> bool:
	return _away.has(i)


## Rider `i` is off the boards: they stay in when he jumps (ThroneStage).
func in_air(i: int) -> bool:
	return _goal.has(i) and _left <= AIR


## How many were shaken off, not counting who jumped: KingFooting spills a purse for each.
func shaken(f: BossFight) -> int:
	var n: int = 0
	for i: int in KingRigs.RIDERS.size():
		n += int(not KingBeats.rider_on(f, i) and not _away.has(i) or shed.has(i))
	return n


## Which way rider `i` looks from `at` (px): at Rivet.
func look(f: BossFight, at: Vector2) -> Vector2:
	var to: Vector2 = BossView.ink_px(rivet) - at if rivet != Vector2.INF else f.aim
	return to.normalized() if to.length() > 1.0 else f.body.facing


## Rider `i` after his rig's step and KingRiderTells: his jump, or the ride with his eyes on Rivet.
## `at` = his place on the car (px), `steps` = ticks since the last frame.
func ride(rig: CutRig, f: BossFight, i: int, at: Vector2, steps: int) -> void:
	var on: bool = KingBeats.rider_on(f, i) or _goal.has(i)
	if not on and _shown.get(i, false):
		_away[i] = true
		shed.throw(i, f.now(), rig.position, KingRigs.ride_m(f, i))
		return
	rig.visible = on
	_shown[i] = on
	if not _goal.has(i):
		_slip[i] = _slip.get(i, Vector2.ZERO) * pow(EASE, steps)
		rig.position += _slip[i]
		if f.attack != null and f.attack.id == KingCarLean.LEAP:  # only who jumps goes down in the knees
			rig.scale = Vector2.ONE * CutRig.SC * rig.plan.size_k
		body.stand(rig, KingRigs.RIDING[i], KingBeats.car_dir(f), steps)
		return
	var to: Vector2 = BossView.ink_px(base(f) + _goal[i])
	var u: float = clampf(1.0 - float(_left) / AIR, 0.0, 1.0)
	if u > 0.0 and _slip.get(i, Vector2.ZERO) == Vector2.ZERO:
		marks.append([&"push", at / BossView.INK_PX_PER_M, at.direction_to(to)])
	rig.position = at.lerp(to, u)
	_slip[i] = rig.position - at
	rig.scale = Vector2.ONE * CutRig.SC * rig.plan.size_k
	if steps > 0:
		GangPuppet.look(rig)
		body.jump(rig, u, clampf(float(AIR + COIL - _left) / COIL, 0.0, 1.0), to.x - at.x)


## A guard the rigs do not know yet gets the body of the man who jumped for him; if nobody did, he
## comes over the car.
func take(rigs: Dictionary[int, CutRig], f: BossFight, now: int) -> void:
	var at: Vector2 = BossView.ink_px(f.body.pos)
	_landed[f.body.id] = now
	var who: int = -1
	for i: int in _goal:
		var d: float = (_boss + _goal[i]).distance_to(f.body.pos)
		if who < 0 or d < (_boss + _goal[who]).distance_to(f.body.pos):
			who = i
	var rig: CutRig = rigs.get(KingRigs.RIDER_ID + who) if who >= 0 else null
	if rig == null:
		if now > LATE and _car.distance_to(f.body.pos) < SPARE_M:
			_landed[f.body.id] = now + LATE
			_gap[f.body.id] = BossView.ink_px(_car) - at
		return
	@warning_ignore_start("return_value_discarded")
	_goal.erase(who)
	_slip.erase(who)
	rigs.erase(KingRigs.RIDER_ID + who)
	@warning_ignore_restore("return_value_discarded")
	_away[who] = true
	rig.visible = true
	rig.actor_id = f.body.id
	rigs[f.body.id] = rig
	_gap[f.body.id] = rig.position - at
	marks.append([&"drop", f.body.pos, Vector2.ZERO])


## A guard after his rig's step: still in the air, or his landing in the knees.
func settle(rig: CutRig, f: BossFight, now: int, steps: int, heads: bool) -> void:
	if heads:
		GangPuppet.look(rig)
	var id: int = f.body.id
	if not _landed.has(id) or f.state == BossFight.State.DEFEATED:
		return
	var age: int = now - _landed[id]
	if age < 0:
		var u: float = 1.0 + float(age) / LATE
		rig.position += _gap[id] * (1.0 - u)
		rig.scale *= clampf(float(LATE + age + 1) / HATCH, 0.3, 1.0)  # up out of the car's roof
		body.jump(rig, u, 1.0, -_gap[id].x)
		return
	if _gap.has(id):
		if age < steps and _gap[id].length() > BossView.INK_PX_PER_M:
			marks.append([&"drop", f.body.pos, Vector2.ZERO])
			_gap[id] = Vector2.ZERO
		_gap[id] *= pow(EASE, steps)
		rig.position += _gap[id]
	body.land(rig, age)


## Before the step of a guard's rig that no GangPoses sets back: what his landing left on it.
func before(rig: CutRig, id: int, now: int) -> void:
	if temper.heat > 0.0 or _landed.has(id) and now - _landed[id] <= KingMenBody.LAND + 1:
		body.before(rig)
