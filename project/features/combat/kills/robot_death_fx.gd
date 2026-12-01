class_name RobotDeathFx
extends Node2D
## n35 deaths D1: one robot's type death, drawn in place of its card (RobotDeaths hides the live
## card and rig). A copy of the card as it was last drawn stands at the robot's ground point (this
## node's origin) inside `pivot`; a type poses the pivot from the arena tick (pose), paints the
## ground under it (paint_under), marks on the body in pivot space (paint_marks: holes, dents,
## seams) and sparks, smoke and thrown parts over it (paint_over). Render only: reads the arena's
## tick, writes nothing back, no RNG (RobotDeathArt.hash01 on the victim id).

## Each robot's drawn height (m): a card cell's measured rect can carry empty headroom (the
## turret's), so the measure is capped here. A bolted-down turret tips (TIP_K), it does not fall.
const HEIGHT_M: Dictionary[StringName, float] = {
	&"robot_thug": 2.5,
	&"robot_gunner": 2.0,
	&"shield_robot": 1.75,
	&"sentry_turret": 1.3,
	&"war_machine": 2.4,
}
const TIP_K: Dictionary[StringName, float] = {&"sentry_turret": 0.35}

var kind: StringName = &""
var archetype: StringName = &""
var weapon: StringName = &""
var victim_id: int = 0
var arena: CombatArena = null
var born: int = 0
var ppm: float = SimConst.PX_PER_M
## +1 when the blow drives the body toward screen right, -1 toward the left.
var side: float = 1.0
## The blow's direction (unit, world): away from Rivet.
var dir: Vector2 = Vector2.RIGHT
## The drawn figure's height and width (px) over its ground point, measured from the copy.
var height_px: float = 58.0
var width_px: float = 30.0
var still: bool = false
## The war machine (D3: its rend and blast deaths are the big finishes).
var war: bool = false
## D2: the blade's robot fatality row (signature_kills.json robot variant), or null.
var row: SignatureKill = null
## n36 routes R2: ticks a fatality holds before its death starts (age() is negative until then).
var lead: int = 0
var pivot: Node2D = Node2D.new()
var body: Node2D = null
var marks: Node2D = Node2D.new()
var over: Node2D = Node2D.new()
var art: RobotDeathArt = null
var mark_art: RobotDeathArt = null
var over_art: RobotDeathArt = null


func _init() -> void:
	add_child(pivot)
	pivot.add_child(marks)
	over.z_index = 2
	add_child(over)


## Stands `p_body` (its origin at the feet) here and starts the death along `p_dir` at the
## arena's tick; returns self.
func mount(p_body: Node2D, p_dir: Vector2, p_arena: CombatArena) -> RobotDeathFx:
	body = p_body
	dir = p_dir.normalized() if p_dir != Vector2.ZERO else Vector2.RIGHT
	side = -1.0 if dir.x < 0.0 else 1.0
	arena = p_arena
	born = arena.tick if arena != null else 0
	still = LaunchArgs.has("--reduced-motion")
	pivot.add_child(body)
	pivot.move_child(marks, -1)
	measure(body)
	art = RobotDeathArt.on(self, ppm, victim_id)
	mark_art = RobotDeathArt.on(marks, ppm, victim_id + 7)
	over_art = RobotDeathArt.on(over, ppm, victim_id + 13)
	@warning_ignore("return_value_discarded")
	marks.draw.connect(func() -> void: paint_marks(age()))
	@warning_ignore("return_value_discarded")
	over.draw.connect(func() -> void: paint_over(age()))
	build()
	step()
	return self


## Ticks since the death (the arena's clock, so a held frame repeats, as the kills do).
func age() -> int:
	return (arena.tick if arena != null else born) - born - lead


func _process(_delta: float) -> void:
	step()


func step() -> void:
	pose(age())
	marks.queue_redraw()
	over.queue_redraw()
	queue_redraw()


func _draw() -> void:
	var a: int = age()
	var r: float = width_px * 0.5 + 0.1 * ppm
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.4))
	draw_circle(Vector2.ZERO, r, Color(RobotDeathArt.INK, 0.22))
	draw_set_transform(Vector2.ZERO)
	paint_under(a)


## Subclass hooks: cut the copy once (build), pose the pivot (pose), paint (the three layers).
func build() -> void:
	pass


func pose(_a: int) -> void:
	pass


func paint_under(_a: int) -> void:
	pass


func paint_marks(_a: int) -> void:
	pass


func paint_over(_a: int) -> void:
	pass


## A point on the standing body (px, this node's space): `up` of its height above the feet,
## `across` of its half width toward the blow's side (+) or Rivet's (-).
func on_body(up: float, across: float = 0.0) -> Vector2:
	return Vector2(across * side * width_px * 0.5, -up * height_px)


## The pivot laid over `rad` toward the blow about the feet, squashed to `squash` of its height
## (a fall seen from the tilted camera), nudged `slide_m` along the blow.
func lay(rad: float, squash: float, slide_m: float = 0.0) -> void:
	var tip: float = TIP_K.get(archetype, 1.0)
	pivot.rotation = side * rad * tip
	pivot.scale = Vector2(1.0, squash)
	pivot.position = Vector2(dir.x, dir.y * 0.5) * slide_m * ppm


## The copy's drawn extent: height over the feet and width (px), from its sprites' rects.
func measure(root: Node2D) -> void:
	var top: float = 0.0
	var lo: float = INF
	var hi: float = -INF
	for n: Node in root.find_children("*", "Sprite2D", true, false):
		var spr: Sprite2D = n as Sprite2D
		if spr.texture == null:
			continue
		var xf: Transform2D = local_xf(spr, root)
		var r: Rect2 = spr.get_rect()
		for c: Vector2 in [
			r.position, r.end, Vector2(r.position.x, r.end.y), Vector2(r.end.x, r.position.y)
		]:
			var p: Vector2 = xf * c
			top = minf(top, p.y)
			lo = minf(lo, p.x)
			hi = maxf(hi, p.x)
	if top < -1.0:
		var cap_m: float = HEIGHT_M.get(archetype, INF)
		height_px = minf(-top, cap_m * ppm)
		width_px = maxf(hi - lo, 1.0)


## `spr`'s transform in `root`'s parent space (root included).
static func local_xf(spr: Node2D, root: Node2D) -> Transform2D:
	var xf: Transform2D = Transform2D.IDENTITY
	var n: Node = spr
	while n != null and n != root.get_parent():
		if n is Node2D:
			xf = (n as Node2D).transform * xf
		n = n.get_parent()
	return xf


static func ease_in(k: float) -> float:
	return k * k


static func ease_out(k: float) -> float:
	return 1.0 - (1.0 - k) * (1.0 - k)


## 0..1 over ticks `a0`..`a1` of age `a`.
static func span(a: int, a0: int, a1: int) -> float:
	return clampf(float(a - a0) / float(maxi(a1 - a0, 1)), 0.0, 1.0)
