class_name RivetStop
extends RefCounted
## n45 (`--stop-turn-n45`): Rivet stops like somebody with legs. The stride steps by ground covered,
## so slowing down it stayed on one drawing with a leg out while he glided to a halt, and the stand
## then snapped from the row his legs walked in to the aim's. Now a walk that slows under SLOW_MPS
## brings his feet together (the passing drawing of the step he is in), he turns to his aim on
## them, and stands. A strafe turned round goes through the aim's own row (RivetStride.row). A new
## aim, a blow, a shot or a step takes over in the same tick. Render only: the sim reads nothing.

const FLAG: String = "--stop-turn-n45"
const META: StringName = &"rivet_stop"
const SLOW_MPS: float = 1.5
## Under this pace no step is drawn at all: a drawing would last over half a second.
const CREEP_MPS: float = 0.5
## A pace held this long after slowing down is a slow walk, and is stepped again.
const STEADY_TICKS: int = 8
## How long he stands feet together in his aim's facing before the stand's own drawing.
const TURN_TICKS: int = 5
const SAME_MPS: float = 0.02

var _when: float = -1.0
var _mps: float = 0.0
var _slowed: float = -INF
var _together: bool = false
var _row: int = 0
var _aim: int = 0
var _walked: float = -INF


static func on() -> bool:
	return LaunchArgs.on(FLAG)


## The stride phase to draw: `ph`, or the passing drawing of the same step while he comes to a halt.
## The stride goes on from there, so his next step starts from feet together.
static func phase(rig: CutRig, card: Sprite2D, ph: float) -> float:
	if not on() or not RivetWalk.is_grid(card):
		return ph
	if RivetWalk.is_run(str(card.get_meta(RivetFrames.ON, ""))):
		return ph
	if turning(rig):
		return passing(ph, card.hframes)
	var stop: RivetStop = _of(rig)
	stop._pace(rig)
	stop._row = RivetArmedRun.row(rig, RivetFrames.oct_of(rig))
	stop._aim = RivetFrames.oct_of(rig)
	stop._walked = rig.t_alive
	if not stop._together:
		return ph
	var feet: float = passing(ph, card.hframes)
	rig.set_meta(RivetWalk.META_PH, feet)
	return feet


## The middle of the drawing in which the feet pass, in the half stride `ph` is in.
static func passing(ph: float, cols: int) -> float:
	@warning_ignore("integer_division")
	var column: int = cols / 4
	return (0.0 if fposmod(ph, 1.0) < 0.5 else 0.5) + (column + 0.5) / cols


## True for the few ticks after a halt in which he turns, feet together, from the row he walked in
## to his aim's. Whatever needs his whole body ends it.
static func turning(rig: CutRig) -> bool:
	if not on() or not rig.has_meta(META) or RivetWalk.moving(rig):
		return false
	var stop: RivetStop = _of(rig)
	var o: int = RivetFrames.oct_of(rig)
	if o != stop._aim or _busy(rig):
		stop._walked = -INF
	var age: float = rig.t_alive - stop._walked
	return stop._row != o and age >= 0.0 and age < _turned_after()


## The walk grid's row for a figure aiming along octant `o`: the stride's, or his aim's as he turns.
static func row(rig: CutRig, o: int) -> int:
	return o if turning(rig) else RivetArmedRun.row(rig, o)


## Seconds from the last tick that counts as walking (RivetWalk.DIP_TICKS after the halt).
static func _turned_after() -> float:
	return (TURN_TICKS + 0.5) * SimClock.TICK_DT


static func _of(rig: CutRig) -> RivetStop:
	if not rig.has_meta(META):
		rig.set_meta(META, RivetStop.new())
	return rig.get_meta(META)


## Whoever hits, shoots, reloads, rolls or is hurt faces where that needs him.
static func _busy(rig: CutRig) -> bool:
	if rig.clips.rolling() or rig.clips.strike_t >= 0.0 or rig.clips.hit_t > 0.0:
		return true
	if rig.clips.active() == RigClips.Clip.PUNCH or RivetReload.on(rig):
		return true
	return rig.dead or RivetStrips.fire_latched(rig)


## Once a tick: is he coming to a halt? A pose drawn twice in a tick changes nothing.
func _pace(rig: CutRig) -> void:
	if rig.t_alive == _when:
		return
	var mps: float = rig.speed_now / CharacterRigs.PX_PER_M
	var fresh: bool = rig.t_alive < _when or rig.t_alive - _when > 6.0 * SimClock.TICK_DT
	if fresh:
		_mps = mps
		_slowed = -INF
	if mps < _mps - SAME_MPS:
		_slowed = rig.t_alive
	elif mps > _mps + SAME_MPS:
		_slowed = -INF
	var slowing: bool = rig.t_alive - _slowed <= STEADY_TICKS * SimClock.TICK_DT
	_together = mps < CREEP_MPS or (mps < SLOW_MPS and slowing)
	_when = rig.t_alive
	_mps = mps
