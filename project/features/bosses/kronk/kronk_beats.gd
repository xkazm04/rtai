class_name KronkBeats
extends RefCounted
## The moments of Kronk's fight a player should feel (render only): it watches the fight and his
## moves each view frame and, on the tick something lands, leaves the mark (KronkSteps), kicks
## the camera (KronkWeight) and plays the cue (KronkSound). The magnet or his feet hitting the
## ground, the lurch's landing, a strike on the stuck magnet, the jam.

## How heavy each impact is, in footfalls (KronkSteps' mark and KronkWeight's kick scale by it).
const SLAM: float = 2.6
const STOMP: float = 3.0
## n40 (--bossart-n40): his legs stamp into the wide straddle as a slam's aim locks: a footfall
## this heavy under each foot, this far either side of him (m).
const PLANT: float = 1.5
const PLANT_M: float = 1.3

var steps: KronkSteps = null
var sound: KronkSound = null
var view: Node = null
var arena: CombatArena = null
## Impacts seen (slams and stomps), strikes on the magnet, jams: the tests' and the films' count.
var impacts: int = 0
var clangs: int = 0
var blows: int = 0
var _state: BossFight.State = BossFight.State.IDLE
var _landed: int = -1
var _hit: int = -1
var _jams: int = 0
var _blow: int = -1
## The tell whose hitch was heard (its start tick), so it clanks once.
var _hitched: int = -1
var _planted: int = -1
var _at: Vector3 = Vector3(0.0, 0.0, -1.0)


func watch(f: BossFight, moves: KronkMoves) -> void:
	var now: int = f.now()
	if f.state == BossFight.State.ACTIVE and _state != BossFight.State.ACTIVE:
		_strike(f, now)
	if f.state == BossFight.State.TRANSITION and _state != BossFight.State.TRANSITION:
		_thud(f, f.body.pos, STOMP, KronkSound.JAM)  # the storm rises
	_state = f.state
	if moves == null:
		return
	_hitch(f, now)
	_plant(f, now)
	if moves.stride.landed_tick > _landed:  # the lurch comes down on both feet
		_landed = moves.stride.landed_tick
		var heavy: float = STOMP if moves.stride.quake_r > 0.0 else KronkSteps.HEAVY
		_thud(f, f.body.pos, heavy, KronkSound.LAND)
	if moves.magnet.hit_tick > _hit:
		_hit = moves.magnet.hit_tick
		clangs += 1
		_cue(KronkSound.CLANG, moves.magnet.body.pos, now)
	if moves.hit_tick > _blow:  # his blow cost Rivet hp: the screen feels it
		_blow = moves.hit_tick
		blows += 1
		if view != null:
			KronkWeight.blow(view, moves.shove_dir, moves.hit_heavy, now)
	if moves.magnet.jams > _jams:
		_jams = moves.magnet.jams
		_cue(KronkSound.JAM, moves.magnet.body.pos, now)


## The hunting ring stops following Rivet (KronkPoses.hitch_at): the cable clanks once, at the
## magnet.
func _hitch(f: BossFight, now: int) -> void:
	var lock: int = KronkPoses.hitch_at(f)
	var start: int = now - f.t
	if f.state != BossFight.State.WINDUP or lock <= 0 or f.t < lock or _hitched == start:
		return
	_hitched = start
	var m: Vector3 = KronkPoses.magnet(f)
	_cue(KronkSound.HITCH, Vector2(m.x, m.y), now)


## The legs go wide for a locked tell (KronkLegPose) while he stands: both feet stamp down once.
func _plant(f: BossFight, now: int) -> void:
	var mps: float = 0.0
	var dt: float = SimClock.TICK_DT * float(now - int(_at.z))
	if _at.z >= 0.0 and dt > 0.0:
		mps = f.body.pos.distance_to(Vector2(_at.x, _at.y)) / dt
	_at = Vector3(f.body.pos.x, f.body.pos.y, float(now))
	var start: int = now - f.t
	var wide: bool = KronkLegPose.of(f, null, mps) == KronkLegPose.WIDE
	if f.state != BossFight.State.WINDUP or not wide or _planted == start:
		return
	_planted = start
	var side: Vector2 = Vector2(-f.body.facing.y, f.body.facing.x) * PLANT_M
	if steps != null:
		steps.add(f.body.pos - side, now, PLANT)
	_thud(f, f.body.pos + side, PLANT, KronkSound.STEP)


## One footfall of the walk at `at`.
func footfall(f: BossFight, at: Vector2) -> void:
	_thud(f, at, 1.0, KronkSound.STEP)


## A ring-shaped blow's active window opens: the magnet (a slam) or his feet (the stomp) land.
func _strike(f: BossFight, _now: int) -> void:
	var a: BossAttack = f.attack
	if a == null or a.shape != BossAttack.Shape.CIRCLE:
		return
	impacts += 1
	var own_feet: bool = f.origin.distance_to(f.body.pos) < 0.5
	_thud(
		f, f.origin, STOMP if own_feet else SLAM, KronkSound.LAND if own_feet else KronkSound.SLAM
	)


func _thud(f: BossFight, at: Vector2, weight: float, cue: StringName) -> void:
	if steps != null:
		steps.add(at, f.now(), weight)
	if view != null:
		KronkWeight.footfall(view, f, arena, weight)
	_cue(cue, at, f.now())


func _cue(id: StringName, at: Vector2, tick: int) -> void:
	if sound != null:
		sound.play(id, at, tick)
