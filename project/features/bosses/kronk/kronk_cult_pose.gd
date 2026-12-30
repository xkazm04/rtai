class_name KronkCultPose
extends RefCounted
## n45 (`--cult-walk-n45`, render only): what a cultist's body says, from his fight alone. As with
## King's guards (GangPoses) the tell is the longest outline he has, whoever only waits is smaller,
## whoever has struck is small and low. All of it is said on the SCREEN (x right, y down): hands in
## arm lengths from the shoulder, the rest in shares of his height.

enum { LEAN, LOW, PUSH, HOOK_X, HOOK_Y, FIST_X, FIST_Y, COUNT }
enum Mood { WALK, WAIT, TELL, BLOW, SPENT, DOWN }

## The hook leaves this many ticks before the blow's window and hangs so long after it.
const JAB: int = 2
const HANG: int = 6
## The full tell is the last SET ticks before the blow. BossBeat holds a waiting helper at 24, so
## who waits is never drawn as who strikes. He comes back up in the last RISE ticks.
const SET: int = 22
const RISE: int = 10
## The share of the way to the wanted pose he goes each tick.
const PACE: Dictionary[Mood, float] = {
	Mood.WALK: 0.16,
	Mood.WAIT: 0.2,
	Mood.TELL: 0.3,
	Mood.BLOW: 0.62,
	Mood.SPENT: 0.22,
	Mood.DOWN: 0.4,
}

var now: PackedFloat32Array = PackedFloat32Array([0.0, 0.0, 0.0, 0.2, 0.6, -0.2, 0.6])


## One tick nearer to what his fight says; `way` = where he looks and `side` = where his hook's
## shoulder is, both on the screen, `gait` = his boots, `beat` = the tick.
func step(f: BossFight, way: Vector2, side: Vector2, gait: KronkCultFeet, beat: int) -> void:
	var goal: PackedFloat32Array = want(f, way, side, gait, float(beat))
	var pace: float = PACE[mood(f)]
	for i: int in COUNT:
		now[i] = lerpf(now[i], goal[i], pace)


func hand(i: int) -> Vector2:
	return Vector2(now[i], now[i + 1])


static func mood(f: BossFight) -> Mood:
	match f.state:
		BossFight.State.WINDUP:
			if f.tell_left() <= JAB:
				return Mood.BLOW
			return Mood.TELL if f.tell_left() <= SET else Mood.WAIT
		BossFight.State.ACTIVE:
			return Mood.BLOW
		BossFight.State.RECOVER:
			if f.t <= HANG:
				return Mood.BLOW
			return Mood.SPENT if f.t < f.attack.recovery - RISE else Mood.WALK
		BossFight.State.DEFEATED:
			return Mood.DOWN
		BossFight.State.DOWN, BossFight.State.CHECK:
			return Mood.SPENT
	return Mood.WALK


static func want(
	f: BossFight, way: Vector2, side: Vector2, gait: KronkCultFeet, beat: float
) -> PackedFloat32Array:
	var x: float = way.x
	match mood(f):
		Mood.WAIT:  # the hook beside his hood, trembling; his weight goes from boot to boot
			var up: Vector2 = Vector2(side.x * 0.6 - x * 0.35, -0.16)
			up += Vector2(sin(beat * 1.9), cos(beat * 2.3)) * 0.05
			var sway: float = sin(beat * 0.16) * 0.06
			var low: float = 0.1 + sin(beat * 0.32) * 0.03
			return _of([sway, low, 0.0, up.x, up.y, -side.x * 0.35 + x * 0.2, 0.5])
		Mood.TELL:  # up and back as far as it goes, the fist at Rivet, dead still
			var far: Vector2 = Vector2(clampf(side.x * 0.6 - x * 0.7, -0.7, 0.7), -1.18)
			return _of([-x * 0.26, 0.12, -0.04, far.x, far.y, x * 0.95, way.y * 0.9 + 0.1])
		Mood.BLOW:  # one line at Rivet
			var line: Vector2 = way * 1.25
			return _of([x * 0.42, 0.14, 0.12, line.x, line.y, -x * 0.6, 0.35 - way.y * 0.3])
		Mood.SPENT:  # folded over, both arms to the ground, panting
			var heave: float = sin(beat * 0.17) * 0.025
			return _of([x * 0.3, 0.38 + heave, 0.06, x * 0.25, 0.72, x * 0.05 - side.x * 0.2, 0.74])
		Mood.DOWN:
			return _of([0.0, 0.3, 0.0, side.x * 0.8, 0.2, -side.x * 0.8, 0.2])
	return _walk(way, side, gait)


## He leans into the way, falls onto the bad leg and hauls himself up on the good one; the hook
## swings against the legs, the fist hangs back with the chain.
static func _walk(way: Vector2, side: Vector2, gait: KronkCultFeet) -> PackedFloat32Array:
	var pace: float = clampf(gait.vel.length() / KronkCultFeet.FULL_MPS, 0.0, 1.0)
	var on: float = gait.weight() * pace
	var bad: float = maxf(-on, 0.0)
	var good: float = maxf(on, 0.0)
	var roll: float = side.x * (good * 0.09 - bad * 0.2)
	var low: float = 0.03 + bad * 0.13 - good * 0.04
	var hook: Vector2 = Vector2(side.x * 0.3 + way.x * (0.25 - on * 0.35), 0.62 - good * 0.1)
	var fist: Vector2 = Vector2(-side.x * 0.25 - way.x * (0.4 * pace), 0.66)
	return _of([way.x * 0.1 * pace + roll, low, 0.02, hook.x, hook.y, fist.x, fist.y])


static func _of(numbers: Array[float]) -> PackedFloat32Array:
	return PackedFloat32Array(numbers)
