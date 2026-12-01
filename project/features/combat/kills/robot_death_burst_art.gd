class_name RobotDeathBurstArt
extends RefCounted
## n35 deaths: RobotDeathBurst's paint over the body. Blast: the flash, sparks and thrown plates,
## smoke off the wreck; the war machine's internal pops and its cream shock ring (D3). Rend: the
## sparks and oil of each torn region, and the war machine's plates peeled one by one (D3).


static func blast(f: RobotDeathBurst, a: int) -> void:
	var core: Vector2 = f.on_body(0.5)
	if f.war:
		for i: int in RobotDeathBurst.WAR_POPS.size():
			var p: Vector2 = f.on_body(
				0.3 + 0.5 * f.over_art.rnd(i), f.over_art.rnd(i + 3) * 1.6 - 0.8
			)
			f.over_art.flash(p, a - RobotDeathBurst.WAR_POPS[i], 9, 0.45)
			f.over_art.sparks(
				p,
				Vector2.UP.rotated(f.over_art.rnd(i + 8) - 0.5),
				a - RobotDeathBurst.WAR_POPS[i],
				8,
				2.4
			)
		ring(f, core, a - f.blow_tick())
	var b: int = a - f.blow_tick()
	f.over_art.flash(core, b, 12, 1.6 if f.war else 0.9)
	f.over_art.sparks(core, f.dir, b, 12 if f.war else 8, 3.2)
	if b >= 6 and b < 260:
		f.over_art.smoke(f.on_body(0.2), b - 6, 8 if f.war else 5, 0.22 if f.war else 0.15, 60)
	for i: int in 6 if f.war else 3:
		var t: float = maxf(float(b), 0.0) / 60.0
		var v: Vector2 = (
			f.dir.rotated((f.over_art.rnd(i + 90) - 0.5) * 2.6)
			* (3.0 + 3.0 * f.over_art.rnd(i + 91))
		)
		var p: Vector3 = RobotDeathArt.ballistic(
			t, v, 3.0 + 2.0 * f.over_art.rnd(i + 92), 1.5, 0.5 * f.height_px / f.ppm
		)
		if b >= 0:
			f.over_art.plate(
				RobotDeathArt.at_px(Vector2.ZERO, p, f.ppm), t * 11.0 * (i % 2 * 2 - 1), 0.22
			)


## n36 routes R2 / routes2 W1: the boss's core blowing out at `at` (px) `b` ticks in: a flash, a
## spark column, smoke and the cream shock ring (the blade fatalities' last beat).
static func core_pop(f: RobotDeathFx, at: Vector2, b: int) -> void:
	f.over_art.flash(at, b, 12, 1.1)
	f.over_art.sparks(at, Vector2.UP, b, 12, 2.6)
	if b >= 4 and b < 260:
		f.over_art.smoke(at, b - 4, 6, 0.2, 60)
	ring(f, at, b)


## The war machine's blow: a cream shock ring sweeping the street.
static func ring(f: RobotDeathFx, at: Vector2, b: int) -> void:
	if b < 0 or b >= 18:
		return
	var u: float = float(b) / 18.0
	var w: float = maxf(2.0, 0.12 * f.ppm * (1.0 - u))
	var col: Color = Color(RobotDeathArt.CREAM, 1.0 - u)
	f.over.draw_set_transform(Vector2(at.x, 0.0), 0.0, Vector2(1.0, 0.5))
	f.over.draw_arc(Vector2.ZERO, (0.6 + 3.2 * u) * f.ppm, 0.0, TAU, 40, col, w, true)
	f.over.draw_set_transform(Vector2.ZERO)


static func torn(f: RobotDeathBurst, a: int) -> void:
	var neck: Vector2 = f.pivot.transform * f.on_body(0.62)
	if f.war:
		for i: int in RobotDeathBurst.WAR_PLATES:
			var t0: int = i * RobotDeathBurst.WAR_PEEL
			var p0: Vector2 = f.on_body(
				0.35 + 0.5 * f.over_art.rnd(i), f.over_art.rnd(i + 4) * 1.6 - 0.8
			)
			f.over_art.sparks(p0, (-f.dir + Vector2(0.0, -0.7)).normalized(), a - t0, 9, 1.6)
			if a >= t0:
				var t: float = float(a - t0) / 60.0
				var v: Vector2 = (
					Vector2(f.side * (0.8 + f.over_art.rnd(i + 9)), f.over_art.rnd(i + 10) - 0.5)
					* 1.8
				)
				var p: Vector3 = RobotDeathArt.ballistic(t, v, 2.4, 2.0, -p0.y / f.ppm)
				f.over_art.plate(RobotDeathArt.at_px(Vector2(p0.x, 0.0), p, f.ppm), t * 8.0, 0.42)
	for i: int in f.launch.size():
		if f.launch[i] >= 0:
			f.over_art.sparks(
				f.starts[i],
				(f.starts[i] * Vector2(1.0, 0.0)).normalized() + Vector2(0.0, -0.5),
				a - f.launch[i],
				7,
				1.8
			)
			f.over_art.oil(
				Vector2(f.starts[i].x * 0.5, 0.0),
				-neck.y / f.ppm,
				Vector2(f.side, 0.0),
				a - f.launch[i],
				9
			)
