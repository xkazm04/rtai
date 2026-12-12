class_name ServoFootwork
extends RefCounted
## Servo's footwork close in (n37; --boss-brain only, servo.json `duel.footwork`). Between blows
## with Rivet inside stand_m he used to stand and turn; now he steps on planted feet in a rhythm,
## step_s on the move (speed rising and falling like a body with mass), plant_s still. Each step
## goes back when Rivet crowds him inside near_m, in when Rivet is past far_m, and across to the
## side Rivet circles to (the cut-off keeps him in front of the blades), else alternating. It is a
## walk (mps under ServoHover.FLY_MPS): the legs carry it. No `footwork` block: he stands.
## n38 (gap 4): in an opening (his breath, a parry's reel) he never steps back out of Rivet's
## reach: the window stays where Rivet earned it.

var mps: float = 0.0
var near_m: float = 0.0
var far_m: float = 0.0
## How much of a step goes across (0 = only in and out).
var side_k: float = 0.0
var step_ticks: int = 0
var plant_ticks: int = 0
## Orbit speed (deg/s) past which he steps WITH Rivet's circling rather than alternating.
var cut_dps: float = 0.0
## Steps begun (telemetry).
var steps: int = 0
var _side: float = 1.0
var _t: int = 0
## The last tick he stepped on: a gap (a blow in between) starts the rhythm again.
var _last: int = -2


## From servo.json `duel` (no `footwork`: off, he stands as before).
static func from_row(duel: Dictionary) -> ServoFootwork:
	var w: ServoFootwork = ServoFootwork.new()
	var row: Dictionary = BossAttack.opt_object(duel, "footwork")
	w.mps = BossAttack.opt(row, "mps", 0.0)
	w.near_m = BossAttack.opt(row, "near_m", 0.0)
	w.far_m = BossAttack.opt(row, "far_m", 0.0)
	w.side_k = BossAttack.opt(row, "side_k", 0.0)
	w.cut_dps = BossAttack.opt(row, "cut_dps", 0.0)
	w.step_ticks = BossAttack.ticks(BossAttack.opt(row, "step_s", 0.0))
	w.plant_ticks = BossAttack.ticks(BossAttack.opt(row, "plant_s", 0.0))
	return w


func on() -> bool:
	return mps > 0.0 and step_ticks > 0


## One tick between blows (ServoDuel.stands, after he turned to face Rivet): moves the body and
## returns the metres it moved this tick.
func step(f: BossFight, read: BossRead) -> Vector2:
	if not on() or read.dist <= 0.01:
		return Vector2.ZERO
	_t = _t if f.now() == _last + 1 else 0
	_last = f.now()
	if _t == 0:
		steps += 1
		var cuts: bool = absf(read.orbit_dps) >= maxf(cut_dps, 0.01)
		_side = signf(read.orbit_dps) if cuts else -_side
	var t: int = _t
	_t = (_t + 1) % (step_ticks + plant_ticks)
	if t >= step_ticks:
		return Vector2.ZERO  # planted
	var open: bool = ServoBreath.of(f) or ServoStutter.reeling(f)
	var move: Vector2 = way(read, open) * mps * speed_k(t) * SimClock.TICK_DT
	f.body.pos += move
	return move


## The unit-or-shorter direction of the step: radial (out of a crowd, in from afar) plus across.
func way(read: BossRead, open: bool = false) -> Vector2:
	var to: Vector2 = read.rel / read.dist
	var radial: float = 0.0
	if read.dist < near_m:
		radial = 0.0 if open else -1.0
	elif read.dist > far_m:
		radial = 1.0
	return (to * radial + to.orthogonal() * _side * side_k).limit_length(1.0)


## The speed through a step: a half sine, 0 at the push-off and the plant, 1 in the middle.
func speed_k(t: int) -> float:
	return sin(PI * (float(t) + 0.5) / float(step_ticks))


func write_state(out: StreamPeerBuffer) -> void:
	out.put_float(_side)
	out.put_32(_t)
	out.put_32(steps)
	out.put_32(_last)
