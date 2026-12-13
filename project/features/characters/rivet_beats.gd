class_name RivetBeats
extends RefCounted
## n39 rivet (`--rivet-feel`, also on under `--n39`): the defence loop on Rivet's own body. One
## beat plays at a time: a blocked blow rocks him back on his boots (BLOCK), a timed parry snaps
## the cross-block up and flares the collar (PARRY), a parry in its first ticks shoves INTO the
## blow and pops (PERFECT), an opening he earned holds him crouched and leaning at the foe with
## the collar pulsing (READY: "now"), the swing he answers with pulls back (WIND), throws his
## weight through it (LUNGE) and hangs on the contact (IMPACT), a blow that lands tips him the
## way it travelled (HURT), and the one that kills him drops him with a bounce (DEATH). Render
## only: the view (RivetBeatsView) feeds it what the sim did, RivetFrames and PlayerGuardView
## draw it. The lean is RivetLean's: a shear about the boot line.

enum Beat { NONE, BLOCK, PARRY, PERFECT, READY, WIND, LUNGE, IMPACT, HURT, DEATH, TUCK, LAND }

const FLAG: String = "--rivet-feel"
const UMBRELLA: String = "--n39"
const META: StringName = &"rivet_beats"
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
	Beat.DEATH: 1 << 20,
	Beat.TUCK: 5,
	Beat.LAND: 8,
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
## The cross-block stays this long even when he swings at once (the answer's wind-up waits
## behind it): pressing attack on the parry's own tick must not erase the parry.
const BRACE: Dictionary[int, int] = {Beat.PARRY: 3, Beat.PERFECT: 5}

var beat: Beat = Beat.NONE
var age: int = 0
## Screen axes (+x right, +y toward the camera), at most unit length: toward the foe; for HURT
## the way the blow travelled.
var dir: Vector2 = Vector2.RIGHT
## How hard the blow was, 0..1 (HURT: the hp it cost; BLOCK: a round weighs less than a slab).
var weight: float = 1.0
## The lean of his own weight: into a start, back off a stop, into a turn (drift()).
var sway: Vector2 = Vector2.ZERO
## The view: one of his own swings is running (its cells keep the figure).
var swinging: bool = false
## The view: he stands still with no clip playing, so READY may take the crouch.
var posed: bool = false
## Ticks the opening he earned is still live: every swing of his in it is an answer.
var open_left: int = 0
## The cell the contact froze on (RivetBeatsDraw holds it through IMPACT_HOLD); -1 = not taken.
var held_frame: int = -1
var held_cells: int = 0
var held_flip: bool = false
## An answer began behind the brace: its wind-up starts when the brace lets go.
var _wind: bool = false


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
	held_frame = -1
	_wind = false
	if toward.length_squared() > 0.0001:
		dir = toward.limit_length(1.0)


## One sim tick.
func step() -> void:
	open_left = maxi(open_left - 1, 0)
	if beat == Beat.NONE:
		return
	age += 1
	if _wind and not bracing():
		start(Beat.WIND)
	if age < LENGTH[beat]:
		return
	if open_left > 0 and beat in [Beat.PERFECT, Beat.WIND, Beat.LUNGE]:
		start(Beat.READY)  # the opening is still live: back to the stance, what is left of it
		age = LENGTH[Beat.READY] - open_left
	else:
		start(Beat.NONE)


## A blow met the raised guard. `parry`: inside the parry window; `fresh`: in its first ticks.
func on_guard(parry: bool, fresh: bool, toward: Vector2, hard: float = 1.0) -> void:
	weight = hard
	start(Beat.PERFECT if parry and fresh else (Beat.PARRY if parry else Beat.BLOCK), toward)


## A foe's stance broke (an opening to finish him). `evaded`: Rivet rolled through the blow.
func on_opening(evaded: bool, toward: Vector2) -> void:
	open_left = LENGTH[Beat.READY]
	if beat == Beat.PERFECT:
		return
	if evaded:
		start(Beat.PERFECT, toward)
	elif beat not in [Beat.WIND, Beat.LUNGE, Beat.IMPACT]:
		start(Beat.READY, toward)


## His own melee swing: `began` on its first tick, `cutting` while its active ticks run. Every
## swing while the opening is live is an answer (a blade chain's first cut may not be the one that
## lands it).
func on_swing(began: bool, cutting: bool, toward: Vector2) -> void:
	if began and open_left > 0 and bracing():
		_wind = true
	elif began and open_left > 0 and beat not in [Beat.IMPACT, Beat.HURT]:
		start(Beat.WIND, toward)
	elif cutting and beat == Beat.WIND:
		start(Beat.LUNGE, toward)


## The answering blow landed.
func on_finish(toward: Vector2) -> void:
	open_left = 0
	start(Beat.IMPACT, toward)


## A blow cost him hp; `along` is the way it travelled, `hard` its weight (0..1).
func on_hurt(along: Vector2, hard: float = 1.0) -> void:
	weight = hard
	open_left = 0
	start(Beat.HURT, along)


## One sim tick of his own motion: `acc` is his acceleration on screen axes (m/s2).
func drift(acc: Vector2) -> void:
	var target: Vector2 = (acc * SWAY_PER_ACC).limit_length(SWAY_MAX)
	sway = sway.lerp(target, SWAY_EASE)
	if sway.length_squared() < 0.000004:
		sway = Vector2.ZERO


## The blow that killed him: he drops with a bounce and the collar flickers out. Holds until the
## view sees him alive again.
func on_death(along: Vector2) -> void:
	open_left = 0
	start(Beat.DEATH, along)


## His dodge roll: he tucks into the ball as it starts and lands with a squash as it ends. A beat
## the roll earned (the pop of a perfect dodge, the stance after it) is never cut by the landing.
func on_roll(began: bool) -> void:
	if began:
		drop_ready()
		if beat in [Beat.NONE, Beat.BLOCK, Beat.PARRY]:
			start(Beat.TUCK)
	elif beat in [Beat.NONE, Beat.TUCK]:
		start(Beat.LAND)


## The parry's first ticks: the cross-block is up whatever else he does.
func bracing() -> bool:
	return age < BRACE.get(beat, 0)


## READY ends early (he rolled, raised the guard again, walked off, the foe got up).
func drop_ready() -> void:
	if beat == Beat.READY:
		start(Beat.NONE)


## The guard sheet's row this beat forces (PlayerGuardPose.Phase as int), else `base`.
func guard_phase(base: int) -> int:
	if swinging and not bracing():
		return -1  # REST: a swing's cells are his, and a guard row over them could draw him twice
	if beat in [Beat.BLOCK, Beat.PARRY, Beat.PERFECT]:
		return 2  # HELD: the cross-block, at once, however late the guard came up
	if beat == Beat.READY and posed:
		return 1  # MID: crouched, claws forward
	if beat == Beat.HURT and weight >= HEAVY and age < STAGGER_TICKS:
		return 3  # STAGGER: arms flung wide by a heavy blow
	return base
