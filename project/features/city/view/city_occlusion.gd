class_name CityOcclusion
extends Node2D
## The city's buildings over a body behind them (n8 city, brief item 2). The world canvas (chunks,
## lifted roofs, south faces) is under the actors canvas, so under a tilt a body north of a building
## draws ON its roof. A BackBufferCopy at the bottom of the actors canvas keeps the printed world;
## each frame this node paints it back over every body part behind a building inside its drawn area
## and its child inks PropOcclusion's silhouette there; a body in front is lifted over this node.
## Only under a lifted view that occludes. Render only: writes nothing but z on the rigs it lifts.

## A body's screen height (m at the ground's px per metre) for the patch and the silhouette: the
## cards stand upright under a tilt (Rivet's reads ~1.6 m tall at 70), so it is not foreshortened.
const BODY_H_M: float = 1.7
## The pasted patch's width (m): the body and a held weapon.
const PATCH_W_M: float = 1.8
const SHADER: String = "res://features/city/view/city_occlusion.gdshader"
## A body's feet this far (px) inside a building's north edge still count as behind it.
const NORTH_TOL_PX: float = 4.0
## The baked crowd behind a building is hidden too (CityCrowdOcclusion); false = it draws over
## the roofs.
const CROWD: bool = true

## Measured over the run (Log at exit): frames, body-frames hidden behind a building.
var frames: int = 0
var hidden_frames: int = 0
## The crowd's patches over the run and the time spent finding them (us).
var crowd_patches: int = 0
var crowd_us: int = 0
## Tall props outside the streamed chunks (the arena's kerb barriers): view's ArenaFloorView
## fills this each frame (ground rect + drawn area at the live pitch); merged into the crowd scan.
var extra: Array[CityOccluders.Bld] = []
var kept_rows: Callable = func() -> PackedFloat64Array: return []  # n45: the view's kept dead
var _city: CitySystem = null
var _near: CityOccluders = null
var _view: CityView = null
var _print: Material = null
var _layer: Node = null
var _ink: Node2D = Node2D.new()
var _patches: Array[Rect2] = []
var _hits: Array[PackedVector2Array] = []
var _hit_area: Array[Rect2] = []


## Adds the occluder to the city's actors canvas when the chunks are lifted and the view occludes.
static func attach(view: CityView, city: CitySystem, print_mat: Material) -> void:
	var lift: ChunkLift = view.chunks.lift
	if lift == null or not lift.occlude or not ViewMode.shared().occlude:
		return
	var o: CityOcclusion = CityOcclusion.new()
	o._near = CityOccluders.new(lift, city.residency)
	o._layer = view.actor_layer()
	o._view = view
	o._city = city
	o._print = print_mat
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = load(SHADER) as Shader
	o.material = mat
	o.z_index = RenderLayers.z(&"roof_occluders")
	o.process_priority = 101  # after RigDepthSort has set this frame's z
	o._ink.z_index = 1
	@warning_ignore("return_value_discarded")
	o._ink.draw.connect(o._draw_ink)
	o.add_child(o._ink)
	var copy: BackBufferCopy = BackBufferCopy.new()  # the printed world, before any actor
	copy.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
	copy.z_index = RenderLayers.z(&"blood") - 1
	o._layer.add_child(copy)
	o._layer.add_child(o)


func _process(_delta: float) -> void:
	var printed: bool = _view.look_params == null or _view.look_params.printed
	_ink.material = _print if _view.look_enabled and printed else null  # as the crowd's print
	_scan()
	frames += 1
	hidden_frames += _hits.size()
	queue_redraw()
	_ink.queue_redraw()


func _exit_tree() -> void:
	var per: float = float(crowd_us) / maxf(1.0, float(frames))
	Log.info(
		"city",
		(
			"occlusion: %d body-frames hidden over %d frames; crowd %d patches, %.0f us/frame"
			% [hidden_frames, frames, crowd_patches, per]
		)
	)


## This frame's hits: buildings with a body behind them, the body's silhouettes, the bodies to lift.
func _scan() -> void:
	_patches.clear()
	_hits.clear()
	_hit_area.clear()
	var rigs: Array[CutRig] = RigDepthSort.seen_on(_layer)
	var front: Dictionary[CutRig, Rect2] = {}
	for rig: CutRig in rigs:
		var feet: Vector2 = rig.global_position
		var head: Vector2 = feet - Vector2(0.0, BODY_H_M * SimConst.PX_PER_M)
		var box: Rect2 = body_box(feet, head).grow(1.0)  # a building outside it has no patch
		for b: CityOccluders.Bld in _near.near(feet / SimConst.PX_PER_M, box):
			var patch: Rect2 = body_patch(feet, head, b.area)
			if not patch.has_area():
				continue
			if feet.y < b.r.position.y + NORTH_TOL_PX:
				_patches.append(patch)
				var through: bool = RivetSeen.shows_through(rig)  # n44: he prints through, no ink figure
				_hits.append(PackedVector2Array() if through else silhouette(feet, head))
				_hit_area.append(b.area)
			else:
				front[rig] = b.area
	var areas: Array[Rect2] = _hit_area + _scan_crowd()
	var lifted: Dictionary[CutRig, bool] = {}
	for rig: CutRig in front:
		for a: Rect2 in areas:
			if a.intersects(front[rig]):
				lifted[rig] = true
	_lift_front(lifted)


## The baked crowd's patches (appended to _patches); returns the drawn areas that hid one.
func _scan_crowd() -> Array[Rect2]:
	if not CROWD:
		return []
	var t0: int = Time.get_ticks_usec()
	var screen: Rect2 = Rect2(Vector2.ZERO, get_viewport_rect().size)
	var view_px: Rect2 = get_global_transform_with_canvas().affine_inverse() * screen
	var n: int = _patches.size()
	var blds: Array[CityOccluders.Bld] = _near.in_rect(view_px)
	CityOccluders.merge_extra(blds, extra, view_px)
	var areas: Array[Rect2] = []
	if not blds.is_empty():
		areas = CityCrowdOcclusion.patches(_snapshot(), blds, view_px, _patches)
		var kept: PackedFloat64Array = kept_rows.call()
		areas += CityCrowdOcclusion.patches(kept, blds, view_px, _patches)
	crowd_patches += _patches.size() - n
	crowd_us += Time.get_ticks_usec() - t0
	return areas


## The rig feed's snapshot of this tick (CityFxFeed.last_snap), else one of our own.
func _snapshot() -> PackedFloat64Array:
	var feed: CityFxFeed = _view.fx_feed
	if feed != null and not feed.last_snap.is_empty():
		return feed.last_snap
	return _city.sim.snapshot()


## Lifts the bodies in front of a redrawn building over this node (RigDepthSort reset their z).
func _lift_front(lifted: Dictionary[CutRig, bool]) -> void:
	if lifted.is_empty():
		return
	for c: Node in _layer.get_children():  # the held weapon and magazine ride their rig's lift
		var rig: CutRig = RigDepthSort.rig_of(c)
		if rig != null and lifted.has(rig):
			(c as CanvasItem).z_index += PropOcclusion.FRONT_DZ


## PropOcclusion's upright figure, its shoulders SIL_W_M at the city's px per metre.
static func silhouette(feet: Vector2, head: Vector2) -> PackedVector2Array:
	var fig: PackedVector2Array = PropOcclusion.silhouette(feet, head)
	var k: float = SimConst.PX_PER_M / Ink.PX_PER_M
	for i: int in fig.size():
		fig[i].x = feet.x + (fig[i].x - feet.x) * k
	return fig


## A body's screen box (feet to head, px; PATCH_W_M wide), grown by the ink line.
static func body_box(feet: Vector2, head: Vector2) -> Rect2:
	var w: float = PATCH_W_M * SimConst.PX_PER_M
	return Rect2(feet.x - w * 0.5, head.y, w, feet.y - head.y).grow(Ink.LINE_PX)


## The part of a body's box inside a building's area.
static func body_patch(feet: Vector2, head: Vector2, area: Rect2) -> Rect2:
	return body_box(feet, head).intersection(area)


## The printed world over every hidden part of a body (this node's screen-copy shader).
func _draw() -> void:
	for r: Rect2 in _patches:
		draw_rect(r, Color.WHITE)


## Each hidden body's silhouette, cut to its building's drawn area (on the child: the ink print).
func _draw_ink() -> void:
	for i: int in _hits.size():
		if _hits[i].is_empty():
			continue
		var r: Rect2 = _hit_area[i]
		var box: PackedVector2Array = PackedVector2Array(
			[r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]
		)
		for part: PackedVector2Array in Geometry2D.intersect_polygons(_hits[i], box):
			if not Geometry2D.triangulate_polygon(part).is_empty():
				_ink.draw_colored_polygon(part, PropOcclusion.SILHOUETTE)
				@warning_ignore("return_value_discarded")
				part.append(part[0])
				_ink.draw_polyline(part, PropOcclusion.RIM, Ink.LINE_PX * 0.5)
