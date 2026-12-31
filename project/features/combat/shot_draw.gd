class_name ShotDraw
extends RefCounted
## Each FX view owns a colour canvas for rounds and rocket exhaust. Its normal item print maps
## deep amber back to vermilion. Clear this canvas whenever its parent redraws, including
## the first frame after Rivet puts the gun away.

const EXHAUST: Color = Color("#e5a12e")
const EXHAUST_CORE: Color = Color("#ffe0a4")
const LAYER: StringName = &"_enemy_round_canvas"

var _rid: RID


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE and _rid.is_valid():
		RenderingServer.free_rid(_rid)


static func core(s: Shot) -> Color:
	if s.from_rivet:
		return Ink.CREAM
	var look: EnemyRoundLook.Look = EnemyRoundLook.for_weapon(s.weapon)
	if look != null:
		return look.core
	return enemy_ink(s.size if s.size_known else Shot.SMALL, false)


static func cased_rocket(s: Shot) -> bool:
	return not s.from_rivet and s.weapon == &"rocket"


static func rim(s: Shot) -> Color:
	if s.from_rivet:
		return Ink.INK
	var look: EnemyRoundLook.Look = EnemyRoundLook.for_weapon(s.weapon)
	if look != null:
		return look.rim
	return enemy_ink(s.size if s.size_known else Shot.SMALL, true)


static func enemy_ink(size: StringName, casing: bool) -> Color:
	if size == Shot.LARGE:
		return EnemyRoundLook.LARGE_RIM if casing else EnemyRoundLook.LARGE_CORE
	return EnemyRoundLook.SMALL_RIM if casing else EnemyRoundLook.SMALL_CORE


static func for_canvas(ci: CanvasItem) -> ShotDraw:
	if ci.has_meta(LAYER):
		var cached: Variant = ci.get_meta(LAYER)
		if cached is ShotDraw:
			return cached
	var layer: ShotDraw = ShotDraw.new()
	layer._rid = RenderingServer.canvas_item_create()
	RenderingServer.canvas_item_set_parent(layer._rid, ci.get_canvas_item())
	RenderingServer.canvas_item_set_default_texture_filter(
		layer._rid, RenderingServer.CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	)
	ci.set_meta(LAYER, layer)
	@warning_ignore("return_value_discarded")
	ci.draw.connect(RenderingServer.canvas_item_clear.bind(layer._rid))
	return layer


func cased_round(head: Vector2, dir: Vector2, went: float, tick: int) -> void:
	EnemyRocketArt.draw(_rid, head, dir, went, tick)


## The ink shader maps amber to vermilion. Draw the hot jet on the round-colour canvas.
static func launcher_exhaust(ci: CanvasItem, nozzle: Vector2, dir: Vector2, tick: int) -> void:
	var rid: RID = for_canvas(ci)._rid
	var pts: PackedVector2Array = exhaust_points(nozzle, dir, tick)
	var flame: PackedVector2Array = pts.slice(0, 3)
	RenderingServer.canvas_item_add_polygon(rid, flame, PackedColorArray([EXHAUST]))
	RenderingServer.canvas_item_add_line(rid, pts[3], pts[3].lerp(pts[1], 0.55), EXHAUST_CORE, 3.0)


## The jet's points (px): the flame triangle's two roots and its tip (21 to 27 px back, flickering
## every 3 ticks), then the nozzle itself.
static func exhaust_points(nozzle: Vector2, dir: Vector2, tick: int) -> PackedVector2Array:
	var base: Vector2 = Ink.px(nozzle)
	var side: Vector2 = dir.orthogonal() * 4.5
	var end: Vector2 = base - dir * (21.0 + 3.0 * float(tick % 3))
	return PackedVector2Array([base + side, end, base - side, base])


## Original ink puffs for the war cannon and the procedural launcher.
static func rocket_smoke(ci: CanvasItem, s: Shot, dir: Vector2, went: float, tick: int) -> void:
	smoke_to(DrawSink.of(ci), s, dir, went, tick)


## rocket_smoke() on any sink (a test's DrawRecorder reads the puffs).
static func smoke_to(ci: DrawSink, s: Shot, dir: Vector2, went: float, tick: int) -> void:
	var ink: Color = FightAreasArt.SMOKE if s.from_rivet else Color(rim(s), FightAreasArt.SMOKE.a)
	for k: int in 9:
		var back: float = 0.9 + float(k) * 0.5
		if back > minf(went, FightAreasArt.TRAIL_M):
			break
		var wob: Vector2 = dir.orthogonal() * sin(float(tick - k * 3) * 0.9) * 0.1 * float(k)
		var r: float = (0.16 + 0.08 * float(k)) * Ink.PX_PER_M
		var c: Color = Color(ink, ink.a * (1.0 - float(k) / 9.0))
		ci.circle(Ink.px(s.pos - dir * back + wob), r, c)


static func bare(ci: CanvasItem, s: Shot, tail: Vector2) -> void:
	if s.from_rivet and RoundsSeen.on():
		RoundsSeen.turned(ci, tail, s.pos)
	elif s.from_rivet:
		ci.draw_line(Ink.px(tail), Ink.px(s.pos), Ink.INK, 4.0)
	else:
		tracer(ci, s, tail, s.pos, Vector2(9.0, 4.0))


## What one round draws: a rim line tail->head, a core line from `core_from`, an optional head dot.
class Plan:
	extends RefCounted
	var tail: Vector2 = Vector2.ZERO
	var head: Vector2 = Vector2.ZERO
	var core_from: Vector2 = Vector2.ZERO
	var widths: Vector2 = Vector2.ZERO
	var rim: Color = Color.WHITE
	var fill: Color = Color.WHITE
	var dot: bool = true
	var dot_r: float = 0.0
	var own_look: bool = false


## Pure: the lines and dot of a non-rocket round (Rivet's, or a hostile one with its own look).
static func plan(s: Shot, tail: Vector2, head: Vector2, widths: Vector2) -> Plan:
	var p: Plan = Plan.new()
	p.tail = tail
	p.head = head
	p.widths = widths
	if s.from_rivet:
		p.rim = Ink.INK
		p.fill = Ink.CREAM
	else:
		p.rim = rim(s)
		p.fill = core(s)
		var look: EnemyRoundLook.Look = EnemyRoundLook.for_weapon(s.weapon)
		if look != null:  # n32-melee: a cop's pistol and a SWAT rifle each draw their own round
			p.own_look = true
			p.tail = EnemyRoundLook.streak(look, head, s.origin, s.vel.normalized())[0]
			p.widths = Vector2(look.rim_px, look.core_px)
			p.dot = look.head_dot
	p.core_from = p.tail.lerp(head, 0.3)
	p.dot_r = p.widths.y + 1.0
	return p


static func tracer(ci: CanvasItem, s: Shot, tail: Vector2, head: Vector2, widths: Vector2) -> void:
	if WarStomp.on() and WarShell.is_shell(s):  # n45: FoeOrdnanceView draws the case
		return
	if ci is FxView and cased_rocket(s):
		var fx: FxView = ci
		FightAreasArt._rocket(ci, s, s.vel.normalized(), s.origin.distance_to(s.pos), fx.stage.tick)
		return
	var out: Vector2 = FoeGunnerMuzzle.pull(s, head - s.pos)  # n45: ZERO but for his shells
	var p: Plan = plan(s, tail + out, head + out, widths)
	if s.from_rivet:
		ci.draw_line(Ink.px(p.tail), Ink.px(p.head), p.rim, p.widths.x)
		ci.draw_line(Ink.px(p.core_from), Ink.px(p.head), p.fill, p.widths.y)
		ci.draw_circle(Ink.px(p.head), p.dot_r, p.fill)
		return
	var rid: RID = for_canvas(ci)._rid
	if RoundsSeen.on():
		RoundsSeen.edge(rid, p)
	RenderingServer.canvas_item_add_line(rid, Ink.px(p.tail), Ink.px(p.head), p.rim, p.widths.x)
	RenderingServer.canvas_item_add_line(
		rid, Ink.px(p.core_from), Ink.px(p.head), p.fill, p.widths.y
	)
	if p.dot:
		RenderingServer.canvas_item_add_circle(rid, Ink.px(p.head), p.dot_r, p.fill)


## `pts` with its first point repeated at the end (the outline's closing segment).
static func closed(pts: PackedVector2Array) -> PackedVector2Array:
	var ring: PackedVector2Array = pts.duplicate()
	@warning_ignore("return_value_discarded")
	ring.append(pts[0])
	return ring


## Narrow flashes can snap to a degenerate polygon.
static func flash(
	ci: CanvasItem, pts: PackedVector2Array, width: float, hostile: bool = false
) -> void:
	if Geometry2D.triangulate_polygon(pts).is_empty():
		return
	var ring: PackedVector2Array = closed(pts)
	if not hostile:
		ci.draw_colored_polygon(pts, Ink.CREAM)
		ci.draw_polyline(ring, Ink.INK, width, true)
		return
	var rid: RID = for_canvas(ci)._rid
	RenderingServer.canvas_item_add_polygon(rid, pts, PackedColorArray([EnemyRoundLook.MUZZLE]))
	RenderingServer.canvas_item_add_polyline(rid, ring, PackedColorArray([Ink.INK]), width, true)
