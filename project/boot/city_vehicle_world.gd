class_name CityVehicleWorld
extends VehicleWorld
## Composition-root glue (LAY-05: vehicles never names the city): VehicleService's world over the
## streamed city's bubble sim. One snapshot per tick (refresh), solids from the 1 m cell map,
## hijack = the sim car leaves (kill) and its driver is spawned beside it and knocked down
## (strike, so they stagger off fleeing), run-overs through strike(), car states to custom.y.
## While Rivet drives, the city's bubble and pursuit target follow the car and Rivet's rig hides.

const DRIVER_VMAX: float = 1.4
## Room (m) round a circle's box, so that rounding never shuts one out.
const EDGE_M: float = 0.1

var characters: CityCharacters = null
## d9 seams (Call 4): true = sim traffic brakes for Rivet on foot as for a car hull and pulls round
## him (CitySimCarPass); false = n8: traffic drives through him. Boot: --traffic-yields.
var yield_to_rivet: bool = false
## w07 VC-16: true = cars and blasts knock breakable props flat (CityEdits). Boot: --props-break.
var props_break: bool = false
## n40 roam (--roam-fight): Rivet on foot is the stage's (RoamStage steers the city, the cast
## draws him), so getting out hands the focus back to neither the input axes nor the city's rig.
var rivet_on_stage: bool = false
var _city: CitySystem
var _snap: PackedFloat64Array = PackedFloat64Array()
var _stale: bool = true
## n45: the snapshot's cars (record offsets, ground points): one pass a snapshot, not a query.
var _cars: PackedInt32Array = PackedInt32Array()
var _cars_at: PackedVector2Array = PackedVector2Array()
var _car_cells: CityCarCells = null  # n45 (--free-spot-n45): the cars he left are solid
var _room: bool = CruiserRoom.on()  # n45: a police car stops short of what stands
var _thin_base: int = -1  # night n39: the city's car target while the chase thins it


func _init(city: CitySystem) -> void:
	_city = city
	crew = CityCrewExit.new(city)
	props_break = LaunchArgs.value("--props-break") == "on"
	_car_cells = CityCarCells.new() if LaunchArgs.on("--free-spot-n45") else null


## Marks the cached snapshot stale; the next query takes one (a tick with no query takes none).
func refresh() -> void:
	_stale = true


func cars_near(at: Vector2, radius: float) -> PackedFloat64Array:
	var out: PackedFloat64Array = PackedFloat64Array()
	var variants: PackedByteArray = PackedByteArray()
	_look()
	for i: int in _cars.size():
		if _cars_at[i].distance_squared_to(at) > radius * radius:
			continue
		if out.is_empty():
			variants = _city.sim.get_variants()
		var r: int = _cars[i]
		var slot: int = int(_snap[r])
		var police: float = 1.0 if int(_snap[r + 1]) == SimConst.K_PCAR else 0.0
		var art: int = variants[slot] if slot < variants.size() else 0
		out.append_array(
			[
				slot,
				police,
				_snap[r + 4],
				_snap[r + 5],
				_snap[r + 6],
				_snap[r + 7],
				_snap[r + 8],
				art
			]
		)
	return out


func people_near(at: Vector2, radius: float) -> PackedFloat64Array:
	var out: PackedFloat64Array = PackedFloat64Array()
	_look()
	var box: Rect2 = Rect2(at, Vector2.ZERO).grow(radius + EDGE_M)
	for r: int in CityCrowdOcclusion.people_in(_snap, box, 1.0):  # C++ finds them, the circle picks
		if Vector2(_snap[r + 4], _snap[r + 5]).distance_squared_to(at) > radius * radius:
			continue
		var dead: float = 1.0 if int(_snap[r + 2]) == SimConst.M_DEAD else 0.0
		out.append_array([_snap[r], _snap[r + 4], _snap[r + 5], dead])
	return out


func thin_traffic(share: float, at: Vector2) -> void:
	_thin_base = CityChase.thin(_city, _thin_base, share, at)
	_stale = true


func rounds_near(at: Vector2, radius: float) -> PackedFloat64Array:
	return CityChase.rounds_near(_city.sim.snapshot(), at, radius)


func solid(x: float, y: float) -> bool:
	var c: int = _city.sim.cell_at(x, y)
	if _car_cells != null and _car_cells.has(x, y):
		return false  # cars meet a standing car as a car (VehicleContacts)
	return c == SimConst.C_VOID or c >= SimConst.C_BUILD


func breakables_near(at: Vector2, radius: float) -> PackedFloat64Array:
	var out: PackedFloat64Array = PackedFloat64Array()
	if not props_break or _city == null:
		return out
	var edits: CityEdits = _city.enable_edits()
	var lo: Vector2i = Vector2i(((at - Vector2.ONE * radius) / SimConst.CHUNK_M).floor())
	var hi: Vector2i = Vector2i(((at + Vector2.ONE * radius) / SimConst.CHUNK_M).floor())
	for cy: int in range(lo.y, hi.y + 1):
		for cx: int in range(lo.x, hi.x + 1):
			out.append_array(edits.near(_city.residency.chunk_at(Vector2i(cx, cy)), at, radius))
	return out


func knock_prop(rec: PackedFloat64Array, o: int) -> bool:
	if _city == null or _city.edits == null:
		return false
	var key: Vector2i = Vector2i(int(rec[o]), int(rec[o + 1]))
	var chunk: CityChunk = _city.residency.chunk_at(key)
	if chunk == null or not _city.edits.knock(chunk, int(rec[o + 2])):
		return false
	_city.residency.restamp(key)
	return true


func surface(x: float, y: float) -> int:
	return _city.sim.cell_at(x, y)


func take_car(slot: int) -> void:
	_city.sim.kill(slot)
	_stale = true


func eject_driver(at: Vector2, away: Vector2, art: int) -> void:
	var spec: PackedFloat64Array = PackedFloat64Array(
		[SimConst.K_PED, at.x, at.y, away.x, away.y, art, 0, DRIVER_VMAX, 0.0, 0]
	)
	var slot: int = _city.sim.spawn(spec)
	if slot >= 0:
		_city.sim.strike(slot, away.x * 3.0, away.y * 3.0, false)


func set_obstacles(xy: PackedFloat64Array) -> void:
	if _city.spawner.spots != null:
		_city.spawner.spots.outside = xy  # n45: no car appears on a service car
	if _room:
		_look()
		xy = CruiserRoom.points(_snap, _cars, _standing_cars()) + xy
	_city.sim.set_obstacles(with_rivet(xy, _city.target, yield_to_rivet))
	if _car_cells != null:
		_car_cells.update(standing, _city)


func _standing_cars() -> Array[Vector4]:
	var out: Array[Vector4] = []
	for b: VehicleBody in standing:
		out.append(Vector4(b.pos.x, b.pos.y, b.head.x, b.head.y))
	return out


## The service cars' hull points `xy`, with Rivet's ground point `at` first when `on` (the sim keeps
## the first OBST_MAX points, so his is never the one cut; driving, `at` is his car's centre: a
## point of its hull anyway).
static func with_rivet(xy: PackedFloat64Array, at: Vector2, on: bool) -> PackedFloat64Array:
	return PackedFloat64Array([at.x, at.y]) + xy if on else xy


func strike_person(slot: int, vel: Vector2, kill: bool) -> bool:
	_city.sim.strike(slot, vel.x, vel.y, kill)
	return kill


func set_car_state(slot: int, state: int) -> void:
	_city.sim.set_car_state(slot, state)


func open_city() -> bool:
	return true


func fling_driver(at: Vector2, away: Vector2, mps: float) -> void:
	CityChase.fling(_city.body, at, away, mps)


func crew_out(at: Vector2, head: Vector2, toward: Vector2, squad: bool) -> int:
	return CityChase.crew_out(_city.sim, at, head, toward, squad)


func set_focus(at: Vector2, in_car: bool) -> void:
	_city.steer_by_input = not in_car and not rivet_on_stage
	_city.focus = at
	_city.target = at
	if characters != null:
		characters.rivet_on_foot = not in_car and not rivet_on_stage
	if _city.body != null:
		_city.body.on = not in_car  # features/bodies: no Rivet body inside a car


## The service's view, printed like the city's traffic (the crowd car layers' mesh + material).
static func make_view(svc: VehicleService, view: CityView) -> VehicleView:
	var tex: Array[Texture2D] = []
	for f: String in [
		"traffic_atlas", "traffic_atlas_d1", "traffic_atlas_d2", "traffic_atlas_hijack"
	]:
		var path: String = "res://features/city/art/vehicles/%s.png" % f
		tex.append(load(path) as Texture2D if ResourceLoader.exists(path) else null)
	var burnt: String = "res://features/vehicles/art/traffic_atlas_wreck.png"
	tex.append(load(burnt) as Texture2D if ResourceLoader.exists(burnt) else null)
	var v: VehicleView = VehicleView.new()
	var nodes: Array[MultiMeshInstance2D] = view.crowd.nodes
	v.setup(svc, tex, nodes[SimConst.RL_CARS], nodes[SimConst.RL_CAR_SHADOWS])
	svc.cues.sink = view.fx_triggers.fire
	# The fire is emissive (above the lights and the smoke, like the blast's glow twin): lit by
	# its own light it would print as a peach smudge under the wreck smoke.
	if view.fx.glow != null and view.fx.glow.get_parent() != null:
		v.remove_child(v.fire)
		view.fx.glow.get_parent().add_child(v.fire)
		v.fire.z_index = view.fx.glow.z_index - 1
	v.fire.lights = view.lights
	@warning_ignore("return_value_discarded")
	CarLamps.attach(v, svc, view.lights)  # n39 gfx: the driven car's headlights at dusk (--look-n39)
	@warning_ignore("return_value_discarded")
	CarWake.attach(v, svc)  # n39 gfx: its tyre wake on the wet road (--sky-n39=rain)
	VehicleChaseSky.attach(v, svc, view.lights)  # n40 vehicles: a chase falls to dusk
	return v


func player_pos() -> Vector2:
	return _city.target


## Takes the tick's snapshot if the last one is stale, and lists its cars.
func _look() -> void:
	if not _stale:
		return
	_snap = _city.sim.snapshot()
	_stale = false
	_cars.clear()
	_cars_at.clear()
	for r: int in range(0, _snap.size() - SimConst.SNAP_STRIDE + 1, SimConst.SNAP_STRIDE):
		if _snap[r] >= SimConst.SNAP_PROJ_BASE:
			break  # projectiles follow every actor
		var kind: int = int(_snap[r + 1])
		if kind == SimConst.K_CAR or kind == SimConst.K_PCAR:
			@warning_ignore_start("return_value_discarded")
			_cars.append(r)
			_cars_at.append(Vector2(_snap[r + 4], _snap[r + 5]))
			@warning_ignore_restore("return_value_discarded")
