class_name RobotDeathCut
extends RobotDeathFx
## n35 deaths D1 `robot_cut` (slash) and D2's blade fatalities: the robot cut in two along the
## blow. The copy is drawn twice through half-plane masks (KillSplitHalves.mask) split by a
## diagonal line across the chest; after the hold the upper half slides off down the cut and
## topples away from Rivet while the legs stagger the other way, sparks spraying from the seam.
## A blade's robot row (signature_kills.json variant) sets the line (cut_deg, cut_up_m), the hold
## (hitstop + grind) and the topple; the blade sets the seam: katana a cream streak and bright
## edge, plasma sword a glowing amber seam with molten drips, chainsaw a held grind with a spark
## fountain, chunks and a ragged edge. No red: oil is ink.

const CUT_DEG: float = 32.0
const CUT_UP: float = 0.56
const TOPPLE_DEG: float = 75.0
const SLIDE_M: float = 0.35
const STREAK_TICKS: int = 8
const HEAT_TICKS: int = 40

var cut_at: Vector2 = Vector2.ZERO
var cut_dir: Vector2 = Vector2.RIGHT
var half_len: float = 20.0
var hold: int = 3
var topple: float = deg_to_rad(TOPPLE_DEG)
var slide_m: float = SLIDE_M
var upper: Node2D = null
var lower: Node2D = null


func build() -> void:
	var deg: float = row.cut_deg if row != null else CUT_DEG
	var up_px: float = row.cut_up_m * ppm if row != null else CUT_UP * height_px
	cut_at = Vector2(0.0, -up_px)
	cut_dir = Vector2(side, 0.0).rotated(side * deg_to_rad(deg))
	half_len = width_px * 0.75 + 0.2 * ppm
	if row != null:
		hold = row.hitstop_ticks + row.grind_ticks
		topple = deg_to_rad(row.split_topple_deg if row.split_topple_deg > 0.0 else TOPPLE_DEG)
		slide_m = KillTrackRows.of(row.id).num("part_m", SLIDE_M)
	pivot.remove_child(body)
	var n: Vector2 = cut_dir.orthogonal()
	var up_n: Vector2 = n if n.y < 0.0 else -n
	upper = _half(body.duplicate() as Node2D, up_n)
	lower = _half(body, -up_n)
	pivot.move_child(marks, -1)


func _half(copy: Node2D, side_n: Vector2) -> Node2D:
	var root: Node2D = Node2D.new()
	var mask: Sprite2D = KillSplitHalves.mask(cut_at, cut_dir, side_n, ppm * 1.6)
	root.add_child(mask)
	copy.transform = mask.transform.affine_inverse() * copy.transform
	KillSplitFx.flatten(copy)
	mask.add_child(copy)
	pivot.add_child(root)
	return root


func pose(a: int) -> void:
	var r: int = a - hold
	var shake: Vector2 = Vector2.ZERO
	if r < 0 and weapon == &"chainsaw" and not still:
		shake = Vector2(sin(a * 2.3), cos(a * 3.1)) * 0.03 * ppm
	var go: float = ease_out(span(r, 0, 10))
	var tip: float = ease_in(span(r, 3, 24))
	var far: Vector2 = cut_at + cut_dir * width_px * 0.5
	var slide: Vector2 = cut_dir * slide_m * ppm * go + Vector2(0.0, 0.1 * ppm * tip)
	upper.transform = (
		Transform2D(side * topple * tip, far + slide + shake) * Transform2D(0.0, -far)
	)
	var back: float = ease_in(span(r, 10, 36))
	lower.transform = Transform2D(-side * 0.9 * back, shake - cut_dir * 0.08 * ppm * go)
	lower.scale = Vector2(1.0, lerpf(1.0, 0.8, back))


## The seam on half `root` (this node's space): the middle of the cut line, through its
## transform (only the part across the body: the copy's width, not the mask's).
func seam(root: Node2D) -> PackedVector2Array:
	var xf: Transform2D = pivot.transform * root.transform
	var a: Vector2 = cut_at - cut_dir * width_px * 0.3
	var b: Vector2 = cut_at + cut_dir * width_px * 0.3
	return PackedVector2Array([xf * a, xf * b])


func paint_under(a: int) -> void:
	if a > hold:
		art.pool(Vector2(-side * 0.1 * ppm, 0.0), a - hold - 10, 0.35)


func paint_over(a: int) -> void:
	var r: int = a - hold
	if weapon == &"chainsaw" and r < 0:
		_grind(a)
	elif a < STREAK_TICKS and weapon != &"chainsaw":
		_streak(a)
	for root: Node2D in [upper, lower]:
		_edge(seam(root), r)
	if r >= 0:
		for i: int in 3:
			var at: Vector2 = cut_at + cut_dir * half_len * (i - 1) * 0.4
			over_art.sparks(at, (dir + Vector2(0.0, -0.6)).normalized(), r - i * 2, 6, 1.6)
		over_art.oil(Vector2(cut_dir.x * 0.2 * ppm, 0.0), -cut_at.y / ppm, dir, r - 4, 6)


## The blade's path: a cream streak (amber for the plasma sword) along the cut, past the body.
func _streak(a: int) -> void:
	var u: float = float(a) / STREAK_TICKS
	var reach: float = (row.streak_m if row != null else 1.0) * ppm * 0.5
	var col: Color = RobotDeathArt.AMBER if weapon == &"plasma_sword" else RobotDeathArt.CREAM
	var w: float = maxf(2.0, (row.streak_w_m if row != null else 0.07) * ppm * (1.0 - u) * 1.4)
	over.draw_line(cut_at - cut_dir * reach, cut_at + cut_dir * reach, Color(col, 1.0 - u), w, true)


## The seam: plasma glows amber and cools; a cut edge flashes cream, then shows ink.
func _edge(line: PackedVector2Array, r: int) -> void:
	var w: float = maxf(1.5, 0.05 * ppm)
	var ink: float = 1.0 - span(r, 20, 50)
	if ink <= 0.0:
		return
	over.draw_line(line[0], line[1], Color(RobotDeathArt.INK, ink), w * 1.6, true)
	var heat: float = 1.0 - span(r, 0, HEAT_TICKS if weapon == &"plasma_sword" else 12)
	if heat > 0.0:
		var hot: Color = RobotDeathArt.AMBER if weapon == &"plasma_sword" else RobotDeathArt.SPARK
		over.draw_line(line[0], line[1], Color(hot, heat), w * (1.0 + heat), true)
	if weapon == &"plasma_sword" and r >= 0 and r < HEAT_TICKS:
		for i: int in 3:
			var p: Vector2 = line[0].lerp(line[1], 0.25 + 0.25 * i)
			var drop: float = fmod(float(r) * 0.08 + i * 0.33, 1.0)
			over.draw_circle(
				p + Vector2(0.0, drop * 0.5 * ppm), 0.03 * ppm, Color(RobotDeathArt.AMBER, heat)
			)


## The chainsaw holds the body on its bar: a spark fountain and chunks off the bite, the seam
## growing across the chest from Rivet's side.
func _grind(a: int) -> void:
	var g: float = span(a, 0, hold)
	var entry: Vector2 = cut_at - cut_dir * half_len * 0.5
	var bite: Vector2 = entry.lerp(cut_at + cut_dir * half_len * 0.5, g)
	over.draw_line(entry, bite, RobotDeathArt.SPARK, maxf(2.0, 0.06 * ppm), true)
	for j: int in 3:
		var aim: Vector2 = (-dir + Vector2(0.0, -0.8)).normalized()
		over_art.sparks(bite, aim, (a + j * 3) % RobotDeathArt.SPARK_LIFE, 6, 1.4)
	for i: int in 3:
		var t0: int = 6 + i * 9
		if a >= t0:
			var t: float = float(a - t0) / 60.0
			var v: Vector2 = (
				Vector2(-dir.x * 1.4, 0.6 * (over_art.rnd(i) - 0.5)) * (1.0 + over_art.rnd(i + 4))
			)
			var p: Vector3 = RobotDeathArt.ballistic(t, v, 2.0, 2.5, -bite.y / ppm)
			over_art.plate(RobotDeathArt.at_px(Vector2(bite.x, 0.0), p, ppm), t * 9.0, 0.16)
