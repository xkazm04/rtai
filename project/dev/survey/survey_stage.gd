class_name SurveyStage
extends RefCounted
## A stage scene surveyed from above (dev/survey): the tree paused (no tick, AI, spawn or camera
## feel runs again), every canvas layer but the world, its print pass, its lights and the actors
## hidden (emissive fx, world markers, the kill beat, HUD, menus), and on the actor layer only the
## level dressing drawn there (DRESSING: it sits with the actors so it can cover them) left on:
## fighters, rigs, bosses, blood, fx, pickups and powers are hidden, and any view this list does
## not name stays hidden (a new actor view cannot leak combat in; a new dressing view shows up
## missing). The printed camera is placed on each tile at the job's px/m. --with-player keeps the
## whole actor layer: whoever stands there at the frozen tick is drawn too.

## Actor-layer views that draw the place, not a fighter (by class_name, read off the live tree).
## The prologue's wrecks and conveyors (PrologueYardOverprint) draw through the layer's own canvas,
## not a child node, so they stay. PrologueProps is the patrol's dress (poles, overalls), not a
## prop of the yard. A boss's own solids drawn by its body view (Kronk's scrap heaps) go with it.
const DRESSING: PackedStringArray = ["AlleyDecor", "WeaponRackView"]

var _host: Node
var _with_player: bool
var _view: CollectCallView = null


func _init(host: Node, with_player: bool) -> void:
	_host = host
	_with_player = with_player


## Pauses the tree and hides the layers; false when the scene has no printed CollectCallView.
func freeze() -> bool:
	for node: Node in _host.find_children("*", "CollectCallView", true, false):
		var v: CollectCallView = node as CollectCallView
		if v.print_stage != null:
			_view = v
			break
	if _view == null:
		return false
	_host.get_tree().paused = true
	# a Camera2D applies its position in its own process: it moves only if it runs while paused
	_view.print_stage.camera.process_mode = Node.PROCESS_MODE_ALWAYS
	var keep: Array[int] = [
		RenderLayers.canvas(&"world"),
		RenderLayers.canvas(&"print"),
		RenderLayers.canvas(&"light"),
		RenderLayers.canvas(&"actors"),
	]
	for node: Node in _host.find_children("*", "CanvasLayer", true, false):
		var layer: CanvasLayer = node as CanvasLayer
		if not keep.has(layer.layer):
			layer.hide()
	if not _with_player:
		_hide_actors(_view.print_stage.actor_layer())
	return true


func _hide_actors(layer: CanvasLayer) -> void:
	for child: Node in layer.get_children():
		var script: Script = child.get_script()
		var name: String = String(script.get_global_name()) if script != null else child.get_class()
		if child is CanvasItem and not DRESSING.has(name):
			(child as CanvasItem).hide()
		Log.info(
			"survey", "actor layer: %s %s" % [name, "kept" if DRESSING.has(name) else "hidden"]
		)


## Every tile of target `t` (a survey.mjs job row) into `canvas`: {ok, origin, tiles, canvas}
## or {ok, error}.
func survey(t: Dictionary, canvas: SurveyCanvas) -> Dictionary:
	var origin: Vector2 = SurveyStage.vec(t["origin"])
	var ppm: float = t["ppm"]
	for tile: Dictionary in t["tiles"]:
		var frame: Image = await _frame(origin + SurveyStage.vec(tile["centre"]), ppm)
		if not canvas.put(frame, SurveyStage.rect_of(tile["crop"]), SurveyStage.at_of(tile)):
			return {"ok": false, "error": "tile %s,%s: no frame" % [tile["col"], tile["row"]]}
	return {"ok": true, "origin": [origin.x, origin.y], "tiles": canvas.tiles, "canvas": canvas}


func _frame(at_m: Vector2, ppm: float) -> Image:
	_place(at_m, ppm)
	await _host.get_tree().process_frame
	_place(at_m, ppm)
	await RenderingServer.frame_post_draw
	return _host.get_viewport().get_texture().get_image()


func _place(at_m: Vector2, ppm: float) -> void:
	var stage: PrintStage = _view.print_stage
	stage.rig = null  # no camera feel: no shake, no look-ahead, the zoom as set
	stage.kick_px = Vector2.ZERO
	_view.px_per_m = ppm
	stage.zoom = ppm / SimConst.PX_PER_M
	stage.place(at_m)
	stage.camera.force_update_scroll()


## [x, y] (a job's JSON numbers) as a Vector2.
static func vec(v: Variant) -> Vector2:
	var a: Array = v
	var x: float = a[0]
	var y: float = a[1]
	return Vector2(x, y)


## A tile's crop [x, y, w, h] (px of the frame).
static func rect_of(v: Variant) -> Rect2i:
	var a: Array = v
	var x: float = a[0]
	var y: float = a[1]
	var w: float = a[2]
	var h: float = a[3]
	return Rect2i(roundi(x), roundi(y), roundi(w), roundi(h))


## Where a tile's kept square lands in the area image (px).
static func at_of(tile: Dictionary) -> Vector2i:
	return Vector2i(SurveyStage.vec(tile["at"]).round())
