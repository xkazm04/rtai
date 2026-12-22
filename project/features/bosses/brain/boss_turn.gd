class_name BossTurn
extends RefCounted
## Bosses turn (--boss-brain; bosses.json boss row `brain.turn_dps` and `brain.face_deg`). Without
## the flag, or with no `turn_dps`, facing snaps to Rivet as it always did. With it a boss between
## attacks turns toward Rivet at `turn_dps`, and a tell may only start (BossBrainMoves holds the
## pick) once Rivet is inside the `face_deg` cone of its facing: getting round a boss is a skill.
## A tell's aim is Rivet's direction while he is inside that cone or the row `snap`s (the answer
## to a Rivet behind: the boss whips round); outside it the aim only turns at `turn_dps`.
## The aim never moves after the lock (BossFight): the d8 rule stands.

## The default cone (degrees, half-angle) Rivet must be inside for a blow to start.
const FACE_DEG: float = 40.0


## The turn rate of `f` in degrees per second; 0 = snap (flag off, or no turn_dps).
static func dps(f: BossFight) -> float:
	return BossAttack.opt(f.spec.brain, "turn_dps", 0.0) if f.brain != null else 0.0


static func face_deg(f: BossFight) -> float:
	return BossAttack.opt(f.spec.brain, "face_deg", FACE_DEG)


## `facing` turned toward the unit vector `want` by at most one tick of `rate` (degrees/s).
static func rotate(facing: Vector2, want: Vector2, rate: float) -> Vector2:
	if rate <= 0.0:
		return want
	var step: float = deg_to_rad(rate) * SimClock.TICK_DT
	return facing.rotated(clampf(facing.angle_to(want), -step, step))


## Rivet (direction `want`) is outside the cone the boss can start a blow from.
static func turning(f: BossFight, want: Vector2) -> bool:
	return dps(f) > 0.0 and absf(f.body.facing.angle_to(want)) > deg_to_rad(face_deg(f))


## Between attacks: `f` turns toward `want` at its rate (snaps without one).
static func face(f: BossFight, want: Vector2) -> void:
	f.body.facing = rotate(f.body.facing, want, dps(f))


## The aim of a tell tracking `want` (BossFight).
static func aim(f: BossFight, want: Vector2) -> Vector2:
	if f.attack != null and f.attack.snap or not turning(f, want):
		return want
	return rotate(f.body.facing, want, dps(f))


## A tell tracks `target`: the aim follows (BossTurn.aim), the leap ring is set from it.
static func track(f: BossFight, target: Vector2) -> void:
	if f.track != null and f.track.begin(f, target):
		return
	var d: Vector2 = target + BossMind.aside(f, target) - f.body.pos
	if d.length() > 0.01:
		f.aim = aim(f, d.normalized())
		f.body.facing = f.aim
	f.origin = f.body.pos
	if f.attack != null and f.attack.leap_m > 0.0:
		f.origin += f.aim * minf(d.length(), f.attack.leap_m)
