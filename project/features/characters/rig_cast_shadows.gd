class_name RigCastShadows
extends Node2D
## View lab (docs/view-lab/PLAN.md, top_lift): a height cue that needs no tilt. Each body casts a
## ground shadow away from the sun (ViewMode.cast_dir) as long as its height times
## ViewMode.cast_k: narrow at the feet, the shoulders wide, a head blob at the far end, so a
## standing body throws a long figure and a downed one (c_sprawl) a short smudge. Drawn on the
## actor layer just under the boss's ground tells. Only made when the view row sets cast_k
## (the shipped `top` does not: bit-identical). Render only: reads the rigs, never the sim.

## Shadow ink, as KingCarStack.SHADOW (the riso print inks it like the car's contact shadow).
const SHADOW: Color = Color(0.09, 0.075, 0.106, 0.38)
## A body's height in hip heights (RigTilt: torso 0.55 and head 0.45 above the hips).
const BODY_IN_HIPS: float = 2.0
## A rig drawn as one card (RivetFrames) publishes its drawn hip height here (global px).
const CAST_HIP: StringName = &"cast_hip_px"
## n31: and its lift (px): the contact ellipse loses LIFT_ANSWER per hip lifted, to LIFT_FLOOR.
const CAST_LIFT: StringName = &"cast_lift_px"
const LIFT_ANSWER: Vector2 = Vector2(3.0, 4.0)  # (radius, alpha) share
const LIFT_FLOOR: Vector2 = Vector2(0.5, 0.3)
## The shadow's shoulder width in hip heights, the feet's and the head's in shoulder widths.
const WIDTH_IN_HIPS: float = 0.55
const FEET_K: float = 0.4
const HEAD_K: float = 0.5
## Where the shoulders and the head's centre fall along the shadow (0 feet, 1 the top).
const SHOULDER_AT: float = 0.72
const HEAD_AT: float = 0.9
## n11 (owner note "no long cast shadows"): a view row below this cast_k draws a soft contact shadow
## under the feet instead of a figure along the ground.
const CONTACT_BELOW_K: float = 0.6
const CONTACT_R_HIPS: float = 0.62  # the contact ellipse: hip heights, flattened, slid (n31: 0.5)
const CONTACT_FLAT: float = 0.62
const CONTACT_SLIDE_HIPS: float = 0.08  # was 0.05
const CONTACT_POINTS: int = 20
## n31: the ring table (radius share, alpha) lives in ContactInk.
const CONTACT_RINGS: Array[Vector2] = ContactInk.RINGS

## n17 npc-react (DEFECTS 23): a dying street card still standing (its thrown-back hit cell, a fall
## grid row before the lying one) keeps the contact ellipse; false = none from the kill tick.
const STANDS_DYING: bool = true

## `--shadow-push=off` = the before (n15: the shadow stays on the feet, the hit card pushed off).
static var _push_off: int = -1

var _layer: Node = null


## Adds the shadows to the actor `layer` when the view casts them (cast_k > 0); else nothing.
static func attach(layer: Node) -> void:
	if ViewMode.shared().cast_k <= 0.0:
		return
	var s: RigCastShadows = RigCastShadows.new()
	s._layer = layer
	s.z_index = RenderLayers.z(&"actors") - 2 + RigDepthSort.ground_dz()
	s.process_priority = 100  # after the rigs have posed this frame
	s.material = ContactHatch.material()  # n39 gfx: pen strokes under --look-n39, else null
	layer.add_child(s)
	LampShadows.attach(layer)  # n43 light: the lamps' own figure shadows (--light-n43)
	RivetSeen.attach(layer)  # n44 seen: Rivet printed once more over what covers him (--seen-n44)


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var view: ViewMode = ViewMode.shared()
	var contact: bool = view.cast_k < CONTACT_BELOW_K
	for rig: CutRig in _rigs():
		var hip: float = hip_px(rig)
		var feet: Vector2 = to_local(rig.global_position + card_push(rig))
		if not contact:
			_place(feet)
			_fill(figure(Vector2.ZERO, view.cast_dir(), hip * view.cast_k), SHADOW)
			_place(Vector2.ZERO)
		elif not rig.dead or STANDS_DYING and stands_dying(rig):  # a body: its own (StreetDeadRest)
			var slide: float = CONTACT_SLIDE_HIPS * ContactHatch.slide_k()
			_contact(feet + view.cast_dir() * hip * slide, hip, lift_answer(rig, hip))


## The soft ink ellipse under a standing body (hip height `hip`) at `at`; `k`: lift_answer.
func _contact(at: Vector2, hip: float, k: Vector2) -> void:
	var r: float = hip * CONTACT_R_HIPS * k.x  # x 1.0 when not lifted: the same bytes as before
	_place(at)  # triangulate near zero even when the actor layer spans thousands of pixels
	_print(r, k.y)
	_place(Vector2.ZERO)


## The contact shadow's (radius, alpha) factors under `rig`'s drawn lift; ONE without one.
static func lift_answer(rig: CutRig, hip: float) -> Vector2:
	var lift: float = rig.get_meta(CAST_LIFT, 0.0) if rig.has_meta(CAST_HIP) else 0.0
	return (Vector2.ONE - LIFT_ANSWER * (lift / maxf(hip, 1.0))).clamp(LIFT_FLOOR, Vector2.ONE)


## Every ring of a contact shadow at once.
func _print(r: float, alpha: float) -> void:
	ContactPrint.draw(self, r, alpha)


func _place(at: Vector2) -> void:
	draw_set_transform(at)


func _fill(points: PackedVector2Array, ink: Color) -> void:
	draw_colored_polygon(points, ink)


## The outline of a contact shadow of radius `r` px, flattened to lie on the ground.
static func contact_ellipse(at: Vector2, r: float) -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	for i: int in CONTACT_POINTS:
		var a: float = TAU * float(i) / float(CONTACT_POINTS)
		@warning_ignore("return_value_discarded")
		out.append(at + Vector2(cos(a), sin(a) * CONTACT_FLAT) * r)
	return out


## The rig's hip height in global px: the drawn card's (CAST_HIP), else its plan's.
static func hip_px(rig: CutRig) -> float:
	return rig.get_meta(CAST_HIP, RigTilt.hip_h(rig) * absf(rig.global_scale.x))


## The shadow of a body with its feet at `feet`, cast along `dir` (unit) by a hip height of
## `hip` px already scaled by cast_k: a tapered figure plus a head (one convex outline).
static func figure(feet: Vector2, dir: Vector2, hip: float) -> PackedVector2Array:
	var length: float = hip * BODY_IN_HIPS
	var side: Vector2 = dir.orthogonal() * maxf(hip, 1.0) * WIDTH_IN_HIPS * 0.5
	var sh: Vector2 = feet + dir * length * SHOULDER_AT
	var head: Vector2 = feet + dir * length * HEAD_AT
	return PackedVector2Array(
		[
			feet - side * FEET_K,
			feet + side * FEET_K,
			sh + side,
			head + side * HEAD_K,
			feet + dir * length + side * 0.2,
			feet + dir * length - side * 0.2,
			head - side * HEAD_K,
			sh - side,
		]
	)


## Visible rigs up to three levels down (layer > CharacterRigs > rig; layer > KingBodyView >
## KingRigs > rig), as RigDepthSort collects them; under a tilt it has just done so (n45).
func _rigs() -> Array[CutRig]:
	var out: Array[CutRig] = []
	var sorter: RigDepthSort = RigDepthSort.on(_layer)
	if sorter != null:
		for rig: CutRig in sorter.frame_rigs:
			if is_instance_valid(rig) and rig.is_visible_in_tree():
				out.append(rig)
		return out
	for c: Node in _layer.get_children():
		collect(c, 0, out)
	return out


## (PropOcclusion collects the same rigs.)
static func collect(n: Node, depth: int, out: Array[CutRig]) -> void:
	if n is CutRig:
		if (n as CutRig).is_visible_in_tree():
			out.append(n as CutRig)
		return
	if depth >= 2:
		return
	for c: Node in n.get_children():
		collect(c, depth + 1, out)


## The cast shadow of a box standing on `corners` (its footprint, the canvas's local px), its
## top thrown by `off` (the sun's direction x its height x cast_k): one convex sweep in SHADOW.
static func sweep(ci: CanvasItem, corners: PackedVector2Array, off: Vector2) -> void:
	var hull: PackedVector2Array = sweep_hull(corners, off)
	if hull.size() >= 3:
		ci.draw_colored_polygon(hull, SHADOW)


## The outline of that sweep (open: no repeated end point).
static func sweep_hull(corners: PackedVector2Array, off: Vector2) -> PackedVector2Array:
	var pts: PackedVector2Array = corners.duplicate()
	for c: Vector2 in corners:
		@warning_ignore("return_value_discarded")
		pts.append(c + off)
	var hull: PackedVector2Array = Geometry2D.convex_hull(pts)
	if hull.size() > 1:
		hull.remove_at(hull.size() - 1)  # convex_hull closes the loop
	return hull


## n15 combat (DEFECTS c-2 #3, t339): a living hit pushes the drawn street card off the feet
## (StreetWalkerHit.shove, up to ~0.5 m); the shadow rides the same push (global px), so the
## thrown-back man stands on his shadow instead of floating beside it. Zero for any other rig.
static func card_push(rig: CutRig) -> Vector2:
	var c: Sprite2D = rig.head_card
	var on: String = str(c.get_meta(StreetWalkerCards.ON, "")) if c != null else ""
	if c == null or not c.visible or not StreetWalkerHit.is_grid(on):
		return Vector2.ZERO
	if _push_off < 0:
		_push_off = 1 if ArenaArgs.parse().text("--shadow-push") == "off" else 0
	var w: Vector3 = StreetWalkerHit.shove(rig) if _push_off == 0 else Vector3.ZERO
	return Vector2(w.x, w.y)


## True while a dead rig's drawn street card still stands: a hit grid, or a fall grid before its
## last (lying) row. Any other dead rig lies (or draws no card).
static func stands_dying(rig: CutRig) -> bool:
	var c: Sprite2D = rig.head_card
	if c == null or not c.visible:
		return false
	var on: String = str(c.get_meta(StreetWalkerCards.ON, ""))
	var falling: bool = on.ends_with("_fall.png") and c.frame_coords.y < c.vframes - 1
	return falling or StreetWalkerHit.is_grid(on)
