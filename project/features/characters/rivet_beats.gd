class_name RivetBeats
extends RefCounted
## n39 rivet (`--rivet-feel`, also on under `--n39`): the defence loop on Rivet's own body. One
## beat plays at a time: a blocked blow rocks him back on his boots (BLOCK), a timed parry snaps
## the cross-block up and flares the collar (PARRY), a parry in its first ticks shoves INTO the
## blow and pops (PERFECT), an opening he earned holds him crouched and leaning at the foe with
## the collar pulsing (READY: "now"), the swing he answers with pulls back (WIND), throws his
## weight through it (LUNGE) and hangs on the contact (IMPACT), and a blow that lands tips him
## the way it travelled (HURT). Render only: the view (RivetBeatsView) feeds it what the sim did,
## RivetFrames and PlayerGuardView draw it. The lean is RivetLean's: a shear about the boot line.

enum Beat { NONE, BLOCK, PARRY, PERFECT, READY, WIND, LUNGE, IMPACT, HURT }

const FLAG: String = "--rivet-feel"
const UMBRELLA: String = "--n39"
const META: StringName = &"rivet_beats"
## A parry this early in its window is a perfect one (boss_defence.json parry_ticks, every row).
const PERFECT_TICKS: int = 4
## Ticks a beat plays before it ends by itself (READY: the longest he holds the stance).
const LENGTH: Dictionary[int, int] = {
	Beat.BLOCK: 12,
	Beat.PARRY: 12,
	Beat.PERFECT: 7,
	Beat.READY: 66,
	Beat.WIND: 30,
	Beat.LUNGE: 12,
	Beat.IMPACT: 16,
	Beat.HURT: 14,
}
## A blow at least this heavy (RivetBeats.weight) flings his arms wide for STAGGER_TICKS.
const HEAVY: float = 0.75
const STAGGER_TICKS: int = 10
## His weight in motion: the lean per m/s2 he gains or loses (m at RivetLean.SNAP_REF), its cap,
## and how much of the way to it he goes each tick.
const SWAY_PER_ACC: float = 0.006
const SWAY_MAX: float = 0.20
const SWAY_EASE: float = 0.22
## The contact's hold inside IMPACT: his weight stays through the blow this long, then eases.
const IMPACT_HOLD: int = 5

var beat: Beat = Beat.NONE
var age: int = 0
## Screen axes (+x right, +y toward the camera), at most unit length: toward the foe; for HURT
## the way the blow travelled.
var dir: Vector2 = Vector2.RIGHT
## How hard the blow was, 0..1 (HURT: the hp it cost; BLOCK: a round weighs less than a slab).
var weight: float = 1.0
## The lean of his own weight: into a start, back off a stop, into a turn (drift()).
var sway: Vector2 = Vector2.ZERO
## The view: one of his own swings is playing (a heavy blow then tips him but keeps the swing).
var swinging: bool = false
## The view: he stands still with no clip playing, so READY may take the crouch.
var posed: bool = false
## An opening came while a PERFECT still played: READY follows it.
var _opening: bool = false


## The flag: on with `--rivet-feel=on`, or under the umbrella unless `--rivet-feel=off` is given.
static func on() -> bool:
	var off: bool = LaunchArgs.has(FLAG) and LaunchArgs.value(FLAG) == "off"
	return LaunchArgs.on(FLAG) or (LaunchArgs.on(UMBRELLA) and not off)


## The input half (a melee press under the guard swings). `--rivet-feel=draw` leaves it out: the
## body only, so a before | after runs on one tape.
static func strikes() -> bool:
	return on() and LaunchArgs.value(FLAG) != "draw"


func start(next: Beat, toward: Vector2 = Vector2.ZERO) -> void:
	beat = next
	age = 0
	_opening = _opening and next == Beat.PERFECT
	if toward.length_squared() > 0.0001:
		dir = toward.limit_length(1.0)


## One sim tick.
func step() -> void:
	if beat == Beat.NONE:
		return
	age += 1
	if age < LENGTH[beat]:
		return
	if beat == Beat.PERFECT and _opening:
		start(Beat.READY)
	else:
		start(Beat.NONE)


## A blow met the raised guard. `parry`: inside the parry window; `fresh`: in its first ticks.
func on_guard(parry: bool, fresh: bool, toward: Vector2, hard: float = 1.0) -> void:
	weight = hard
	start(Beat.PERFECT if parry and fresh else (Beat.PARRY if parry else Beat.BLOCK), toward)


## A foe's stance broke (an opening to finish him). `evaded`: Rivet rolled through the blow.
func on_opening(evaded: bool, toward: Vector2) -> void:
	if beat == Beat.PERFECT:
		_opening = true
		return
	if evaded:
		start(Beat.PERFECT, toward)
		_opening = true
	elif beat not in [Beat.WIND, Beat.LUNGE, Beat.IMPACT]:
		start(Beat.READY, toward)


## His own melee swing: `began` on its first tick, `cutting` while its active ticks run.
func on_swing(began: bool, cutting: bool, toward: Vector2) -> void:
	if began and (beat == Beat.READY or (beat == Beat.PERFECT and _opening)):
		start(Beat.WIND, toward)
	elif cutting and beat == Beat.WIND:
		start(Beat.LUNGE, toward)


## The answering blow landed.
func on_finish(toward: Vector2) -> void:
	start(Beat.IMPACT, toward)


## A blow cost him hp; `along` is the way it travelled, `hard` its weight (0..1).
func on_hurt(along: Vector2, hard: float = 1.0) -> void:
	weight = hard
	start(Beat.HURT, along)


## One sim tick of his own motion: `acc` is his acceleration on screen axes (m/s2).
func drift(acc: Vector2) -> void:
	var target: Vector2 = (acc * SWAY_PER_ACC).limit_length(SWAY_MAX)
	sway = sway.lerp(target, SWAY_EASE)
	if sway.length_squared() < 0.000004:
		sway = Vector2.ZERO


## READY ends early (he rolled, raised the guard again, walked off, the foe got up).
func drop_ready() -> void:
	if beat == Beat.READY:
		start(Beat.NONE)


## The guard sheet's row this beat forces (PlayerGuardPose.Phase as int), else `base`.
func guard_phase(base: int) -> int:
	if beat in [Beat.BLOCK, Beat.PARRY, Beat.PERFECT]:
		return 2  # HELD: the cross-block, at once, however late the guard came up
	if beat == Beat.READY and posed:
		return 1  # MID: crouched, claws forward
	if beat == Beat.HURT and weight >= HEAVY and age < STAGGER_TICKS and not swinging:
		return 3  # STAGGER: arms flung wide by a heavy blow
	return base
