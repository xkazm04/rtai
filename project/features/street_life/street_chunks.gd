class_name StreetChunks
extends RefCounted
## Keeps the city's life around the camera (n43 street): fronts are planned once a chunk, one
## chunk a call, and only those near the focus are stepped and drawn. A front left behind keeps
## its state and picks up where the clock is when it is near again.

const PX: float = SimConst.PX_PER_M
## Half the box of live fronts round the focus, m: a screen at walking zoom and a margin.
const NEAR_M: Vector2 = Vector2(34.0, 24.0)
const PLAN_M: float = 40.0
## n45: a block this near is worked out ahead, a building a frame. The sim holds every chunk within
## CityResidency.R_SIM (190 m), so its neighbours' cells are there already.
const AHEAD_M: float = 60.0
const REPICK_M: float = 3.0

var _life: StreetLife
var _city: CitySystem
var _view: CityView
var _plan: StreetCityPlan
var _by_chunk: Dictionary[Vector2i, Array] = {}
var _drafts: Dictionary[Vector2i, StreetCityDraft] = {}
var _picked: Vector2 = Vector2.INF
var _drawn_pitch: float = 0.0


func _init(life: StreetLife, view: CityView, city: CitySystem) -> void:
	_life = life
	_view = view
	_city = city
	_plan = StreetCityPlan.new(StreetLifeTable.shared(), view.chunks.lift, city.residency)


## Once a frame: plan a new chunk, then swap in and out what the focus moved to and from.
func sync() -> void:
	if _view.chunks.lift == null:
		return
	if _view.chunks.lift.drawn_pitch != _drawn_pitch:  # the walls were redrawn at another tilt
		_drawn_pitch = _view.chunks.lift.drawn_pitch
		_forget()
	var fresh: bool = _plan_one()
	if not fresh:
		_work_ahead()
	if fresh or _city.focus.distance_to(_picked) > REPICK_M:
		_picked = _city.focus
		_swap()


func _forget() -> void:
	_life.drop_places(_life.places.duplicate())
	_by_chunk.clear()
	_drafts.clear()


func _plan_one() -> bool:
	var res: CityResidency = _city.residency
	for key: Vector2i in _by_chunk.keys():
		if not res.is_resident(key):
			@warning_ignore("return_value_discarded")
			_by_chunk.erase(key)
			return true
	for key: Vector2i in res.resident_keys():
		if _by_chunk.has(key) or CityResidency.rect_dist(key, _city.focus) > PLAN_M:
			continue
		_by_chunk[key] = _planned(key, res.chunk_at(key))
		return true
	return false


## The fronts of `chunk`, from its draft if it has one (what is left of it is done now).
func _planned(key: Vector2i, chunk: CityChunk) -> Array[StreetPlace]:
	var draft: StreetCityDraft = _drafts.get(key)
	@warning_ignore("return_value_discarded")
	_drafts.erase(key)
	if draft == null or draft.chunk != chunk:
		return _plan.places(chunk)
	return _plan.finish(draft)


## One piece of work on the first block that comes near and is not worked out yet.
func _work_ahead() -> void:
	var res: CityResidency = _city.residency
	for key: Vector2i in _drafts.keys():
		if CityResidency.rect_dist(key, _city.focus) > AHEAD_M:
			@warning_ignore("return_value_discarded")
			_drafts.erase(key)
	for key: Vector2i in res.resident_keys():
		if _by_chunk.has(key) or CityResidency.rect_dist(key, _city.focus) > AHEAD_M:
			continue
		if not _drafts.has(key):
			_drafts[key] = _plan.begin(res.chunk_at(key))
		var draft: StreetCityDraft = _drafts[key]
		if draft != null and not draft.done():
			_plan.work(draft)
			return


func _swap() -> void:
	var near: Array[StreetPlace] = []
	var box: Rect2 = Rect2((_city.focus - NEAR_M) * PX, NEAR_M * 2.0 * PX)
	for key: Vector2i in _by_chunk:
		for p: StreetPlace in _by_chunk[key]:
			if box.has_point(p.centre):
				near.append(p)
	var gone: Array[StreetPlace] = []
	for p: StreetPlace in _life.places:
		if not near.has(p):
			gone.append(p)
	_life.drop_places(gone)
	var more: Array[StreetPlace] = []
	for p: StreetPlace in near:
		if not _life.places.has(p):
			p.dirty = true
			more.append(p)
	_life.add_places(more)
