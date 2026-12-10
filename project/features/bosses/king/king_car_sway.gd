class_name KingCarSway
extends RefCounted
## n37 grounding (render only, on the fight's ticks, no RNG): the throne-car's body answers its
## drive (KingCarDrive). The wheels are painted on its walls and cannot turn, so its weight is
## shown by the body and the street: the roof and everything on it shift against the push (it
## squats on the launch, dives on the brakes, rolls out of a turn; a spring, so it rocks back when
## it stops), the engine shakes it while it stands, and the tyres leave what a tyre leaves: dust
## off the back wheels on a launch and through a ram, black marks from all four while it slides,
## spins or brakes hard. `sway` is read by KingCarWalls (each wall slice by its height), the roof
## (KingBodyView) and the King's rig on the throne.

const PITCH_PX: float = 0.2  # px of roof shift per m/s2 along the nose
const ROLL_PX: float = 0.22  # per m/s2 across it
const MAX_PX: float = 7.0
const SPRING_K: float = 170.0
const SPRING_D: float = 13.0
const IDLE_SHAKE_PX: float = 0.6
const LAUNCH_MPS2: float = 8.0
const BRAKE_MPS2: float = -20.0
const SLIDE_MPS: float = 1.2
const MARK_EVERY: int = 2
## No tyre mark is longer than this (a heading that snaps, a ram's first tick, would draw a
## line across the street).
const MARK_MAX_M: float = 1.3
## The wheels along the car (KingCarStack.WHEELS_K) and its size (KingBodyView), metres.
const WHEELS_K: Array[float] = KingCarStack.WHEELS_K
const LEN_M: float = 6.6
const HALF_W_M: float = 1.25

var sway: Vector2 = Vector2.ZERO
## For KingGroundFx: [kind, where (m), which way or, for a tyre mark, the stretch it covers (m)].
var marks: Array[Array] = []
var _v: Vector2 = Vector2.ZERO
var _heading: Vector2 = Vector2.INF
var _n: int = 0


## `ticks` sim ticks after the last call; `spinning`: the spin row whips the car round now.
func step(f: BossFight, d: KingCarDrive, ticks: int, spinning: bool) -> void:
	var dt: float = SimClock.TICK_DT
	var n: int = maxi(ticks, 1)
	var yaw: float = (
		_heading.angle_to(d.heading) / (dt * float(n)) if _heading != Vector2.INF else 0.0
	)
	_heading = d.heading
	var want: Vector2 = want_px(d, yaw)
	if absf(d.speed) < 0.5 and not spinning:  # the engine idles
		want.y += IDLE_SHAKE_PX * sin(float(f.now()) * 1.7)
	for _i: int in n:
		_v += ((want - sway) * SPRING_K - _v * SPRING_D) * dt
		sway += _v * dt
	_n += n
	if _n % MARK_EVERY < n:
		_tyres(f.body.pos, d, spinning, absf(yaw))


## Where the roof wants to sit over the wheels (px): back on a launch, forward on the brakes, out
## of a turn (the centripetal push is speed x yaw rate).
static func want_px(d: KingCarDrive, yaw: float) -> Vector2:
	var side: Vector2 = d.heading.orthogonal()  # its left; a turn to the right has yaw > 0
	var out: Vector2 = -d.heading * d.gain * PITCH_PX + side * d.speed * yaw * ROLL_PX
	return out.limit_length(MAX_PX)


## The wheel `i` (0-3: rear left, rear right, front left, front right) of a car at `at` (m).
static func wheel(at: Vector2, heading: Vector2, i: int) -> Vector2:
	var along: float = WHEELS_K[i / 2] * LEN_M
	var across: float = HALF_W_M if i % 2 == 1 else -HALF_W_M
	return at + heading * along + heading.orthogonal() * across


func _tyres(at: Vector2, d: KingCarDrive, spinning: bool, yaw: float) -> void:
	var covered: Vector2 = d.vel * SimClock.TICK_DT * float(MARK_EVERY)
	var sliding: bool = absf(d.slide()) > SLIDE_MPS or spinning
	var braking: bool = d.gain < BRAKE_MPS2 and absf(d.speed) > 1.0
	var launch: bool = d.gain > LAUNCH_MPS2 and absf(d.speed) > 0.5
	for i: int in 4:
		var w: Vector2 = wheel(at, d.heading, i)
		var front: bool = i >= 2
		if spinning:  # the wheel sweeps a circle round the car's middle
			covered = (w - at).orthogonal() * yaw * SimClock.TICK_DT * float(MARK_EVERY)
		if sliding or (braking and front):
			marks.append([&"tyre", w, covered.limit_length(MARK_MAX_M)])
		if not front and (launch or sliding or d.speed > KingCarDrive.TELL_MPS):
			marks.append([&"tyre_dust", w, d.heading])
