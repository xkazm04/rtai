extends Node
## City frames for the art lanes (night lane d4-production evidence): the real World +
## CitySystem + CityView (as the render selftest builds them) with a light crowd, the camera
## parked on a few fixed street points away from the selftest junction, so parked vehicles,
## kerbs and baked decals are on screen. Deterministic seed; captured at 32 and 48 px/m.
## Windowed only. Usage:
##   godot --rendering-driver d3d12 --path project res://dev/showcase/city_frame.tscn -- --out=<dir>
##   [--hud=<ui scale>,...]  also captures each frame with the dev HudOverlay at those UI scales.
##   [--cars=<n>] [--police=<n>] [--settle=<frames>]  traffic targets (24, 2), frames per shot (60).
##   [--zooms=<z>,...]  zooms to shoot (1 = 32 px/m; default 1,1.5; 2 = 64 px/m).
##   [--look=<id>]  the look profile (default `auto`); [--foci=<i>,...] which FOCI to shoot.
##   [--pan=<frames>]  after each shot, pans east at PAN_MPS for that many frames, one PNG each,
##   plus city-<i>-<ppm>-pan.json (camera screen px per frame); [--nosnap] the sub-pixel camera.
##   --fixed-fps 60: a deterministic frame (a tick per frame); [--view=<id>] read by ViewMode.
##   [--at=<x>:<y>,...] shoots these city points (metres) instead of FOCI; [--places=<id>,...]
##   shoots places.json places (their door), printing each point (w07 VC-13 before / after).
##   [--knock=<m>] knocks every breakable prop within m of each point first (w07 VC-16).
##   [--fallen-art=off] draws 07's placeholder for them (wk 05 before / after); [--grade=<id>]
##   the light grade (night: the street lamps lit).

const MASTER_SEED: int = 91
const BASE: Vector2 = Vector2(64.0 * 8 + 12.0, 64.0 * 8 + 12.0)
## 0-2 d4-production streets; 3 the junction centre; 4 a street between two blocks; 5, 6 the STRIKE
## paint and fist stencil (GENERATOR 9); 7 the 2 x 2 T1 roof (10); 8, 9 its plates B, C (12); 10 the
## T1 long roof on a street row (13); 11 a plaza, 2 planters 4 m east (d9) (opt-in: --foci=3,4)
const FOCI: Array[Vector2] = [
	Vector2(30.0, -4.0),
	Vector2(-4.0, 30.0),
	Vector2(62.0, 30.0),
	Vector2(0.0, 0.0),
	Vector2(-36.0, 0.0),
	Vector2(2.1, -44.0),
	Vector2(-28.0, 57.0),
	Vector2(92.0, 28.0),
	Vector2(92.0, -100.0),
	Vector2(156.0, -100.0),
	Vector2(-28.0, 72.0),
	Vector2(26.4, 16.1)
]
const ZOOMS: Array[float] = [1.0, 1.5]
const SETTLE_FRAMES: int = 60
## the pan speed (m/s): a slow car, a non-integer px step per frame at every zoom
const PAN_MPS: float = 7.3

var _out: String = "user://city_frame"
var _city: CitySystem = null
var _view: CityView = null
var _hud_scales: Array[float] = []
var _hud: HudOverlay = null
var _cars: int = 24
var _police: int = 2
var _settle: int = SETTLE_FRAMES
var _zooms: Array[float] = ZOOMS.duplicate()
var _look: StringName = &""
var _foci: Array[int] = [0, 1, 2]
var _pan: int = 0
var _snap: bool = true
var _spots: Array[Vector2] = []
var _places: Array[String] = []
var _knock_m: float = 0.0
var _grade: StringName = &""


func _ready() -> void:
	if not _parse_args():
		get_tree().quit(2)
		return
	var world: World = World.new()
	world.start(Events, Data, MASTER_SEED)
	add_child(world)
	_city = CitySystem.new(true)
	world.add_system(_city)
	_city.steer_by_input = false
	_set_focus(BASE + FOCI[0])
	var t: CityTargets = CityTargets.riot(40, 8)
	t.cars = _cars
	t.police_cars = _police
	_city.spawner.targets = t
	_view = CityView.new()
	add_child(_view)
	_view.setup(_city)
	if _look != &"":
		_view.look_id = _look
	_view.snap_px = _snap
	var characters: CityCharacters = CityCharacters.new(_city, _view, world.context())
	await characters.bake()
	await _view.prewarm()
	var ok: bool = DirAccess.make_dir_recursive_absolute(_out) == OK
	for id: String in _places:
		var at: Vector2 = CityPlaces.shipped(_city.gen).place(id).get("door", Vector2.ZERO)
		printerr("city_frame: place %s at %.1f:%.1f" % [id, at.x, at.y])
		_spots.append(at)
	var shots: Array[Vector2] = _spots.duplicate()
	if shots.is_empty():
		for i: int in _foci:
			shots.append(BASE + FOCI[i])
	for k: int in shots.size():
		_set_focus(shots[k])
		for zoom: float in _zooms:
			ok = await _capture(k if not _spots.is_empty() else _foci[k], zoom) and ok
	printerr("city_frame: placeholders=%d ok=%s" % [_view.textures.placeholders, ok])
	get_tree().quit(0 if ok else 1)


func _parse_args() -> bool:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			_out = arg.substr(6)
		elif arg.begins_with("--hud="):
			for v: String in arg.substr(6).split(","):
				_hud_scales.append(v.to_float())
		elif arg.begins_with("--cars="):
			_cars = arg.substr(7).to_int()
		elif arg.begins_with("--police="):
			_police = arg.substr(9).to_int()
		elif arg.begins_with("--settle="):
			_settle = arg.substr(9).to_int()
		elif arg.begins_with("--look="):
			_look = StringName(arg.substr(7))
		elif arg.begins_with("--foci="):
			_foci.clear()
			for v: String in arg.substr(7).split(","):
				_foci.append(v.to_int())
		elif arg.begins_with("--pan="):
			_pan = arg.substr(6).to_int()
		elif arg.begins_with("--at="):
			for v: String in arg.substr(5).split(","):
				_spots.append(
					Vector2(v.get_slice(":", 0).to_float(), v.get_slice(":", 1).to_float())
				)
		elif arg.begins_with("--knock="):
			_knock_m = arg.substr(8).to_float()
		elif arg.begins_with("--places="):
			_places.assign(arg.substr(9).split(","))
		elif arg == "--nosnap":
			_snap = false
		elif arg.begins_with("--zooms="):
			_zooms.clear()
			for v: String in arg.substr(8).split(","):
				_zooms.append(v.to_float())
		elif not (_art_arg(arg) or LaunchArgs.is_known(arg.get_slice("=", 0))):  # registry rows
			printerr("city_frame: unknown argument %s" % arg)
			return false
	return true


func _set_focus(p: Vector2) -> void:
	_city.focus = p
	_city.target = p
	_city.spawner.riot_c = p


func _capture(i: int, zoom: float) -> bool:
	if _grade != &"":
		_view.lights.set_grade(_grade)
	if _knock_m > 0.0:
		_knock_around(_city.focus)
	_view.zoom = zoom
	for f: int in _settle:
		await get_tree().process_frame
	var file: String = "city-%d-%dppm" % [i, roundi(zoom * SimConst.PX_PER_M)]
	var ok: bool = await _save(file)
	if _pan > 0:
		ok = await _shoot_pan(file) and ok
	for s: float in _hud_scales:
		if _hud == null:
			_hud = HudOverlay.new()
			add_child(_hud)
		_hud.visible = true
		_hud.build(s)
		await get_tree().process_frame
		ok = await _save("%s-hud%d" % [file, roundi(s * 100.0)]) and ok
		_hud.visible = false
	return ok


## Pans east one tick per frame; the world under a pixel-snapped camera moves by whole px.
func _shoot_pan(file: String) -> bool:
	var ok: bool = true
	var cams: Array = []
	var start: Vector2 = _city.focus
	for f: int in _pan:
		_set_focus(start + Vector2(PAN_MPS * SimClock.TICK_DT * (f + 1), 0.0))
		await get_tree().process_frame
		ok = await _save("%s-pan-%02d" % [file, f]) and ok
		var c: Vector2 = _view.camera.position * _view.zoom
		cams.append([c.x, c.y])
	_set_focus(start)
	var fa: FileAccess = FileAccess.open(_out.path_join(file + "-pan.json"), FileAccess.WRITE)
	if fa == null:
		return false
	return fa.store_string(JSON.stringify({"cam_px": cams, "snap": _snap})) and ok


func _save(file: String) -> bool:
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	return img != null and img.save_png(_out.path_join(file + ".png")) == OK


## w07 VC-16: knocks the breakables within _knock_m of `at` (the chunks must be resident).
func _knock_around(at: Vector2) -> void:
	_city.residency.update(at)
	var edits: CityEdits = _city.enable_edits()
	for key: Vector2i in _city.residency.resident_keys():
		var chunk: CityChunk = _city.residency.chunk_at(key)
		var recs: PackedFloat64Array = edits.near(chunk, at, _knock_m)
		for o: int in range(0, recs.size(), CityEdits.STRIDE):
			@warning_ignore("return_value_discarded")
			edits.knock(chunk, int(recs[o + 2]))
		_city.residency.restamp(key)


## wk 05's own arguments: --grade=<id> (the light grade; night lights the lamps) and
## --fallen-art=off (07's knocked-prop placeholder, the before). True when `arg` was one.
func _art_arg(arg: String) -> bool:
	if arg.begins_with("--grade="):
		_grade = StringName(arg.substr(8))
	elif arg == "--fallen-art=off":
		CityFallenArt.before = true
	else:
		return false
	return true
