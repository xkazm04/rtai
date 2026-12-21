class_name SurveyCity
extends Node
## The generated city surveyed from above (dev/survey): the real World + CitySystem + CityView as
## dev/view/zone_frame builds them, but nothing lives in it. The spawner's targets are all zero and
## the world never ticks (no sim step, spawner, traffic or police); for each tile the chunks round
## its centre are stamped (CityResidency.update) and drawn (ChunkView, every pass at once) before
## the frame is read. No player: the city view draws none.

const MASTER_SEED: int = 91
const FILL_PASSES: int = 4000

var _world: World = null
var _city: CitySystem = null
var _view: CityView = null
var _places: CityPlaces = null


func build() -> void:
	_world = World.new()
	_world.start(Events, Data, MASTER_SEED)
	add_child(_world)
	_world.set_process(false)  # the sim never steps: nothing spawns, moves or fights
	_city = CitySystem.new(true)
	_world.add_system(_city)
	_city.steer_by_input = false
	_city.spawner.targets = CityTargets.new()
	_view = CityView.new()
	add_child(_view)
	_view.setup(_city)
	@warning_ignore("return_value_discarded")
	await _view.prewarm()
	_places = CityPlaces.shipped(_city.gen)


## Every tile of target `t` (a survey.mjs job row) into `canvas`: {ok, origin, tiles, canvas}
## or {ok, error}.
## A place target's origin is its door minus half the size, on whole pixels.
func survey(t: Dictionary, canvas: SurveyCanvas) -> Dictionary:
	var ppm: float = t["ppm"]
	var origin: Vector2 = Vector2.INF
	if t.get("anchor") is Dictionary:
		var anchor: Dictionary = t["anchor"]
		var id: String = str(anchor.get("place", ""))
		var p: Dictionary = _places.place(id)
		if p.is_empty():
			return {"ok": false, "error": "place %s does not resolve" % id}
		var door: Vector2 = p["door"]
		origin = ((door - SurveyStage.vec(t["size"]) * 0.5) * ppm).round() / ppm
	else:
		origin = SurveyStage.vec(t["origin"])
	_view.zoom = ppm / SimConst.PX_PER_M
	for tile: Dictionary in t["tiles"]:
		var frame: Image = await _frame(origin + SurveyStage.vec(tile["centre"]))
		if not canvas.put(frame, SurveyStage.rect_of(tile["crop"]), SurveyStage.at_of(tile)):
			return {"ok": false, "error": "tile %s,%s: no frame" % [tile["col"], tile["row"]]}
	return {"ok": true, "origin": [origin.x, origin.y], "tiles": canvas.tiles, "canvas": canvas}


func _frame(at: Vector2) -> Image:
	_city.focus = at
	_city.target = at
	_city.residency.update(at)
	var passes: int = 0
	while passes < FILL_PASSES:
		_view.chunks.update(at, _city.residency, _view.zoom)
		passes += 1
		if not _view.chunks.frame_swapped:
			break
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	return get_viewport().get_texture().get_image()
