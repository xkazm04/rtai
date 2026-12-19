class_name ArenaFloorView
extends StageView
## The dev arena's floor in quest 1's ink (StageView's tiles and labels): every area of the plan
## as a dock-floor slab with its stencilled name, the stations' props (cover, walls, cones, the
## firing line, lane marks) and a range ring under each dummy. Reads the sim, never writes it.

const PROP_FILL: Dictionary[String, Color] = {
	"wall_high": Color("#17131B"),
	"cover_high": Color("#17131B"),
	"cover_low": Color(0.090, 0.075, 0.106, 0.55),
	"door": Color(0.090, 0.075, 0.106, 0.18),
	"cone": Color("#E8502A"),
	"firing_line": Color("#E8502A"),
}
const FLOOR_TILE_M: float = 8.0
## The area's stencilled name, this far in from its top edge (below a station's edge wall).
const LABEL_M: float = 2.2
## The city's inked props as the arena's cover: low cover a crate row, high cover a dumpster, the
## cones the street cone (cards under a tilt: ArenaPropCards); walls stay solid ink. PROP_H_M:
## each solid kind's height (m) under a tilt; PROP_SLICES: top_lift's swept slices.
const PROP_SLICES: int = 8
const PROP_H_M: Dictionary[String, float] = {
	"cone": 0.7, "cover_low": 1.0, "cover_high": 1.6, "wall_high": 3.0
}
const DUMPSTER: Texture2D = preload("res://features/city/art/props/dumpster.png")
const CONE: Texture2D = preload("res://features/city/art/props/traffic_cone.png")

## Off-screen margin for the target rings and tracks (m): wider than a ring (0.8 m) plus its line
## and anything the print pass samples around a pixel.
const CULL_M: float = 3.0

var floor_texture: Texture2D
var floor_repeat_m: float = FLOOR_TILE_M
var jointed_walls: bool = false
var _city: bool = false
## n15 combat (the city street fight film): the range rings under the street's fighters read as
## debug circles on the road, a row of empty ones where targets are down; the city draws none.
## `--target-rings=on` = the before.
var _city_rings: int = -1
## perf-city: the floor (dock tiles), props and crowd rings draw once on this child, not every
## frame (0.5 ms on the city; it10: the dock arenas too, the King's boulevard and the depot).
var _static: Node2D = null
var _static_of: ArenaStage = null
var _static_rev: int = 0


func _ready() -> void:
	if OS.is_debug_build() and ArenaArgs.parse().has("--sprites"):
		SquadOverlay.attach(self, stage as ArenaStage)


func _draw() -> void:
	var arena: ArenaStage = stage as ArenaStage
	if arena == null:
		return
	_city = arena.cells != null
	_held(arena)
	for b: VehicleBody in arena.cars():
		_car(b)
	draw_set_transform(Vector2.ZERO)
	for a: ArenaPlan.Area in arena.plan.areas:  # over the props: a wall never hides a name
		if arena.cells == null and a.stenciled:
			Ink.label(
				self, a.rect.position + Vector2(a.rect.size.x * 0.5, LABEL_M), a.name, 30, Ink.INK
			)
	var view: Rect2 = _view_m()
	for t: ArenaTargets.Target in arena.targets.targets:
		var up: bool = t.fighter.exposed
		if view.has_point(t.fighter.pos) and _rings():
			_ring(t.fighter.pos, 0.8, Ink.INK if up else Ink.WASH)
		if t.spawn.motion != "static":
			_track(t, view)


## perf-city: the world rect on screen in metres, CULL_M wider each side. A target ring or track
## outside it draws nothing visible, so it is not issued (19 rings were 0.3-0.4 ms a frame).
func _view_m() -> Rect2:
	var px: Rect2 = get_global_transform_with_canvas().affine_inverse() * get_viewport_rect()
	return Rect2(px.position / Ink.PX_PER_M, px.size / Ink.PX_PER_M).grow(CULL_M)


func _held(arena: ArenaStage) -> void:
	if _static == null:
		_static = Node2D.new()
		_static.show_behind_parent = true
		_static.use_parent_material = true
		add_child(_static)
		@warning_ignore("return_value_discarded")
		_static.draw.connect(func() -> void: _ground(_static, _static_of))
	if _static_of != arena or _static_rev != ViewMode.revision or ViewMode.shared().eye_h_m > 0:
		_static_of = arena  # a new stage, a combined view's eased pitch, a perspective eye
		_static_rev = ViewMode.revision
		_static.queue_redraw()


## The held floor: each area's dock tiles (on the city proving block the city is the floor), then
## the props, in the order a per-frame floor drew them (then the parent: cars, names, rings).
func _ground(ci: CanvasItem, arena: ArenaStage) -> void:
	if arena != null and not _city:
		for a: ArenaPlan.Area in arena.plan.areas:
			var tile: Texture2D = floor_texture if floor_texture != null else _art("dock_floor")
			ArenaFloorStatic.tiles(ci, a.rect, tile, floor_repeat_m)
	_props(ci, arena)


## The stations' props (on the city only what collides, and cones) and the crowd spawn rings.
func _props(ci: CanvasItem, arena: ArenaStage) -> void:
	if arena == null:
		return
	if ViewMode.shared().cast_k > 0.0:  # the view's cast shadows under every prop (top_lift)
		_casts(ci, arena)
	for s: ArenaStation in arena.stations.stations:
		for p: ArenaStation.Prop in s.props:
			if not _city or p.kind in ArenaWalls.SOLID or p.kind == "cone":
				_prop(ci, arena.plan.base + p.at, p)
		for sp: ArenaStation.Spawn in s.spawns:
			if sp.kind == "crowd":
				_ring(arena.plan.base + sp.at, sp.span_m, Ink.WASH, ci)


## Every prop's cast shadow, thrown down-right by its height (d40 gfx: pen shadows in 2 draws).
func _casts(ci: CanvasItem, arena: ArenaStage) -> void:
	var boxes: Array[PackedVector2Array] = []
	var offs: PackedVector2Array = PackedVector2Array()
	var throw: Vector2 = ViewMode.shared().cast_dir() * ViewMode.shared().cast_k * Ink.PX_PER_M
	for s: ArenaStation in arena.stations.stations:
		for p: ArenaStation.Prop in s.props:
			if _city and not (p.kind in ArenaWalls.SOLID or p.kind == "cone"):
				continue
			var at: Vector2 = arena.plan.base + p.at - p.size * 0.5
			boxes.append(PropShadowInk.corners_of(Rect2(Ink.px(at), p.size * Ink.PX_PER_M)))
			var h_m: float = PROP_H_M.get(p.kind, 0.0)
			@warning_ignore("return_value_discarded")
			offs.append(throw * h_m)
	if PropShadowInk.sweep_all(ci, boxes, offs):  # n39 gfx: pen strokes under --look-n39
		return
	for i: int in boxes.size():
		RigCastShadows.sweep(ci, boxes[i], offs[i])


func _prop(ci: CanvasItem, at: Vector2, p: ArenaStation.Prop) -> void:
	var fill: Color = PROP_FILL.get(p.kind, Ink.WASH)
	var wall: bool = (_city or jointed_walls) and p.kind == "wall_high"
	var side: Color = (ArenaFloorStatic.BARRIER_FILL if wall else fill).darkened(0.45)
	var r: Rect2 = Rect2(Ink.px(at - p.size * 0.5), p.size * Ink.PX_PER_M)
	var h_m: float = PROP_H_M.get(p.kind, 0.0)
	var up: Vector2 = ViewMode.shared().lift_at(ci.get_global_transform() * r.get_center(), h_m)
	if up != Vector2.ZERO and PropCards.stand(ci, p.kind, r):  # n8 city: the cover as cards
		return
	if ViewMode.shared().eye_h_m > 0.0 and up != Vector2.ZERO:  # top_lift: swept, leaning out
		for i: int in PROP_SLICES:
			ci.draw_rect(Rect2(r.position + up * (float(i) / PROP_SLICES), r.size), side)
		r.position += up
		ci.draw_rect(r.grow(1.0), Ink.INK, false, Ink.LINE_PX)
	elif up != Vector2.ZERO and ArenaPropCards.draw(ci, p.kind, r):  # city's standing cards
		return
	elif up != Vector2.ZERO:  # view lab: the south face, then the top at the prop's height
		var face: Rect2 = Rect2(r.position.x, r.end.y + up.y, r.size.x, -up.y)
		ci.draw_rect(face, side, true)  # the city barrier's face is its own concrete
		ci.draw_rect(face, Ink.INK, false, Ink.LINE_PX)
		r.position += up
	if wall:
		ArenaFloorStatic.barrier(ci, r)
		return
	match p.kind:
		"cone":
			ci.draw_texture_rect(CONE, r, false)
			return
		"cover_high":
			ci.draw_texture_rect(DUMPSTER, r, false)
			return
		"cover_low":
			ArenaFloorStatic.crate_row(ci, r)
			return
	ci.draw_rect(r, fill, true)
	ci.draw_rect(r, Ink.INK, false, Ink.LINE_PX)


func _rings() -> bool:
	if _city_rings < 0:
		_city_rings = 1 if ArenaArgs.parse().text("--target-rings") == "on" else 0
	return not _city or _city_rings == 1


func _ring(at: Vector2, radius_m: float, color: Color, ci: CanvasItem = self) -> void:
	ci.draw_arc(Ink.px(at), radius_m * Ink.PX_PER_M, 0.0, TAU, 32, color, Ink.LINE_PX)


## A moving dummy's path: the strafe span or the approach lane, as a thin ink line.
func _track(t: ArenaTargets.Target, view: Rect2) -> void:
	var a: Vector2 = t.home
	var b: Vector2 = t.home
	if t.spawn.motion == "strafe":
		a = t.home - Vector2(0.0, t.spawn.span_m * 0.5)
		b = t.home + Vector2(0.0, t.spawn.span_m * 0.5)
	else:
		b = t.home - Vector2(t.spawn.span_m, 0.0)
	if not view.intersects(Rect2(a, Vector2.ZERO).expand(b)):
		return
	draw_line(Ink.px(a), Ink.px(b), Ink.WASH, Ink.LINE_PX)
