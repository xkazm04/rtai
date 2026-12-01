class_name RobotDeathGrind
extends RefCounted
## n35 deaths D2 / n36 routes R2: the chainsaw holding a robot on its bar, painted on a death's
## `over` layer: the seam growing from `entry` to `exit` (px, the fx's space) over `hold` ticks, a
## spark fountain off the bite back toward Rivet and drawn chunks thrown out of the bite onto the
## street. The robot cut (RobotDeathCut) grinds before its halves part; the war machine's chainsaw
## fatality grinds before its plates are peeled (RobotDeathBurst). Render only, no RNG.

## Chunks the bite throws (a boss: its row's saw_chunks): the first at CHUNK_T0, then one every
## CHUNK_GAP ticks (a boss: every BOSS_GAP). Sparks per burst: SPARKS (a boss: BOSS_SPARKS).
const CHUNKS: int = 3
const SPARKS: int = 6
const BOSS_SPARKS: int = 11
const BOSS_GAP: int = 3
const CHUNK_T0: int = 6
const CHUNK_GAP: int = 9


## The grind at tick `a` (0 = the bite lands) of `hold`, from `entry` to `exit`.
static func paint(f: RobotDeathFx, a: int, hold: int, entry: Vector2, exit: Vector2) -> void:
	var g: float = RobotDeathFx.span(a, 0, hold)
	var bite: Vector2 = entry.lerp(exit, g)
	f.over.draw_line(entry, bite, RobotDeathArt.SPARK, maxf(2.0, 0.06 * f.ppm), true)
	var boss: bool = f.war and f.row != null
	for j: int in 3:
		var aim: Vector2 = (-f.dir + Vector2(0.0, -0.8)).normalized()
		var n: int = BOSS_SPARKS if boss else SPARKS
		f.over_art.sparks(bite, aim, (a + j * 3) % RobotDeathArt.SPARK_LIFE, n, 1.4)
	for i: int in f.row.saw_chunks if boss else CHUNKS:
		var t0: int = CHUNK_T0 + i * (BOSS_GAP if boss else CHUNK_GAP)
		if a >= t0:
			var t: float = float(a - t0) / 60.0
			var v: Vector2 = (
				Vector2(-f.dir.x * 1.4, 0.6 * (f.over_art.rnd(i) - 0.5))
				* (1.0 + f.over_art.rnd(i + 4))
			)
			var p: Vector3 = RobotDeathArt.ballistic(t, v, 2.0, 2.5, -bite.y / f.ppm)
			f.over_art.plate(RobotDeathArt.at_px(Vector2(bite.x, 0.0), p, f.ppm), t * 9.0, 0.16)
