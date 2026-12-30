class_name GunFxMarks
extends RefCounted
## Lane gunplay: what GunFx leaves on the floor, in the D5 ink (split out of GunFxArt): shells and
## magazines that hop and lie, the ink scuff of a round in the ground, and the moment a round
## stops (dust on the ground, sparks on metal and plating, an ink burst on a body, a plasma
## bolt's scorch ring).

const SCUFF: Color = Color(0.090, 0.075, 0.106, 0.55)
## The ink burst on a body (every gun): its first radius (m), shrinking by BODY_SHRINK of it per
## tick for BODY_TICKS. n15 (the n13/n14 owner call): 0.12 m; n7's 0.22 m read as a black ball as
## wide as the victim's head over the hit cell. `--body-ink=n7` = the before.
const BODY_INK_M: float = 0.12
const BODY_INK_N7_M: float = 0.22
const BODY_SHRINK: float = 0.136
const BODY_TICKS: int = 4
## n31 04e: the body hit's cream hot point holds this many ticks, its last at HOT_LAST of its size.
const HOT_TICKS: int = 2
const HOT_LAST: float = 0.6
static var _body_m: float = -1.0


static func bit(ci: CanvasItem, fx: GunFx, i: int) -> void:
	var b: Vector4 = fx.bits[i]
	var age: int = fx.bit_life[i]
	var fade: float = clampf(1.0 - float(age - int(b.z)) / 30.0, 0.0, 1.0)
	var hop: float = 0.0
	if age < GunFx.HOP_TICKS:
		var t: float = float(age) / float(GunFx.HOP_TICKS)
		hop = 0.55 * 4.0 * t * (1.0 - t)
	elif age < GunFx.HOP_TICKS + 8:
		var t2: float = float(age - GunFx.HOP_TICKS) / 8.0
		hop = 0.12 * 4.0 * t2 * (1.0 - t2)
	var at: Vector2 = Vector2(b.x, b.y - hop)
	var spin: float = float(mini(age, GunFx.HOP_TICKS + 8)) * 0.7 + float(i)
	var half: Vector2 = Vector2.from_angle(spin) * absf(b.w) * 0.5
	var mag: bool = b.w < 0.0
	var body: Color = Ink.INK if mag else fx.color("casing")
	ci.draw_line(Ink.px(at - half), Ink.px(at + half), Color(Ink.INK, fade), 12.0 if mag else 9.0)
	ci.draw_line(Ink.px(at - half * 0.7), Ink.px(at + half * 0.7), Color(body, fade), 5.0)


static func scuff(ci: CanvasItem, at: Vector2, dir: Vector2, age: int, seed_tick: int) -> void:
	var fade: float = clampf(float(GunFx.SCUFF_TICKS - age) / 60.0, 0.0, 1.0)
	var c: Color = Color(SCUFF, SCUFF.a * fade)
	ci.draw_line(Ink.px(at - dir * 0.25), Ink.px(at + dir * 0.1), c, 6.0)
	var grit: PackedVector3Array = PackedVector3Array()
	for k: int in 4:
		var h: float = NoirPack.hash01(seed_tick * 31 + k)
		var off: Vector2 = dir.rotated(-0.9 + 1.8 * h) * (0.18 + 0.12 * float(k % 2))
		var px: Vector2 = Ink.px(at + off)
		@warning_ignore("return_value_discarded")
		grit.append(Vector3(px.x, px.y, 2.0 + 1.5 * float(k % 2)))
	FlatDiscs.draw(ci, grit, PackedColorArray([c, c, c, c]))


## The moment a round stops: dust kicked back along the shot on the ground, cream sparks on
## metal and on Rivet's plating, a small ink burst on a body (n15: the drawn dust and sparks,
## GunFxImpactCells, over these shapes).
static func impact(
	ci: CanvasItem, fx: GunFx, at: Vector2, dir: Vector2, kind: int, age: int
) -> void:
	if GunFxImpactCells.draw(ci, at, dir, kind, age):  # n15: the drawn dust and sparks
		return
	var k: float = float(age) / float(GunFx.IMPACT_TICKS)
	if kind == GunFx.Hit.GROUND:
		var dust: Color = fx.color("dust")
		for j: int in 4:
			var d: Vector2 = (-dir).rotated(-0.8 + 0.53 * float(j)) * (0.15 + 0.5 * k)
			ci.draw_circle(
				Ink.px(at + d), (0.1 + 0.12 * k) * Ink.PX_PER_M, Color(dust, 0.8 * (1.0 - k))
			)
		return
	if kind == GunFx.Hit.BODY:
		if age < BODY_TICKS:
			ci.draw_circle(Ink.px(at), body_radius(age) * Ink.PX_PER_M, Ink.INK)
		return
	var spark: Color = fx.color("spark")
	for j: int in 6:
		var d: Vector2 = (-dir).rotated(-1.3 + 0.52 * float(j)) * (0.2 + 0.7 * k)
		var tip: Vector2 = at + d
		ci.draw_line(Ink.px(at + d * 0.55), Ink.px(tip), Ink.INK, 5.0)
		ci.draw_line(Ink.px(at + d * 0.6), Ink.px(tip), spark, 2.5)
	if age < 3:
		ci.draw_circle(Ink.px(at), 0.18 * Ink.PX_PER_M, spark)


## The body burst's radius (m) `age` ticks after the hit (the flag read once).
static func body_radius(age: int) -> float:
	if _body_m < 0.0:
		var n7: bool = ArenaArgs.parse().text("--body-ink") == "n7"
		_body_m = BODY_INK_N7_M if n7 else BODY_INK_M
	return _body_m * (1.0 - BODY_SHRINK * float(age))


## What lies over a stop `code` (GunFx.Hit + SCORCH) for the held gun's `row`: a plasma bolt's
## pop; n31 04e: a round on a body pops a cream hot point inside the ink burst for HOT_TICKS
## (gun_fx.json body_hot_m, its radius; 0 = none), at HOT_LAST of it on the last tick.
static func over(ci: CanvasItem, at: Vector2, age: int, code: int, row: Dictionary) -> void:
	if code >= GunFx.SCORCH:
		pop(ci, at, age, row)
		return
	var hot_m: float = row.get("body_hot_m", 0.0)
	if code == GunFx.Hit.BODY and age < HOT_TICKS and hot_m > 0.0:
		var k: float = 1.0 if age < HOT_TICKS - 1 else HOT_LAST
		ci.draw_circle(Ink.px(at), hot_m * k * Ink.PX_PER_M, Ink.CREAM)


## Where a plasma bolt stopped: a burnt ring in the ground that fades over SCUFF_TICKS.
static func scorch(ci: CanvasItem, at: Vector2, age: int) -> void:
	var fade: float = clampf(float(GunFx.SCUFF_TICKS - age) / 60.0, 0.0, 1.0)
	ci.draw_circle(Ink.px(at), 0.3 * Ink.PX_PER_M, Color(SCUFF, 0.7 * fade))
	ci.draw_arc(Ink.px(at), 0.36 * Ink.PX_PER_M, 0.0, TAU, 18, Color(Ink.INK, 0.8 * fade), 3.0)


## The moment a plasma bolt bursts: a cream ring in ink opening to 0.8 m and a hot core. n13: the
## gun's gun_fx.json row may size it (absent = the approved n7 burst): pop_core_m the core's radius
## (0 = none), pop_from_m the ring's first radius, pop_ink_px / pop_cream_px its burst widths.
static func pop(ci: CanvasItem, at: Vector2, age: int, row: Dictionary = {}) -> void:
	var sh: Vector4 = pop_shape(age, row)
	ci.draw_arc(Ink.px(at), sh.x, 0.0, TAU, 24, Ink.INK, sh.y)
	ci.draw_arc(Ink.px(at), sh.x, 0.0, TAU, 24, Ink.CREAM, sh.z)
	if sh.w > 0.0:
		ci.draw_circle(Ink.px(at), sh.w, Ink.CREAM)


## The burst at `age` ticks: x = the ring's radius, y / z = its ink / cream widths (Ink px),
## w = the hot core's radius (0 once it is gone, or for a row without one).
static func pop_shape(age: int, row: Dictionary = {}) -> Vector4:
	var k: float = float(age + 1) / float(GunFx.IMPACT_TICKS)
	var from_m: float = row.get("pop_from_m", 0.2)
	var ink: float = row.get("pop_ink_px", 10.0)
	var cream: float = row.get("pop_cream_px", 5.0)
	var core_m: float = row.get("pop_core_m", 0.22) if age < 4 else 0.0
	return Vector4(
		(from_m + (0.8 - from_m) * k) * Ink.PX_PER_M,
		ink * (1.0 - k) + 2.0,
		cream * (1.0 - k) + 1.0,
		maxf(core_m, 0.0) * Ink.PX_PER_M
	)
