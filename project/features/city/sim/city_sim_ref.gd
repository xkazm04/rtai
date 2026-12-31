# gdlint: disable=max-public-methods
class_name CitySimRef
extends CitySimBackend
## The permanent GDScript reference of the bubble sim (NAT-06), ported from the cityscale spike's
## sim_gd.gd. Tier A (inside ra of the camera, or promoted): full sim. Tier B (to rb): lane and
## sidewalk following only. Beyond rb: despawned (the spawner refills at the bubble edge). The
## native CitySim must match it bit for bit (tests/parity).

var _s: CitySimState = CitySimState.new()
var _h: CitySimHash = CitySimHash.new(_s)
var _flow: CitySimFlow = CitySimFlow.new(_s)
var _body: CitySimBody = CitySimBody.new(_s, _h)
var _police: CitySimPolice = CitySimPolice.new(_s, _flow)
var _people: CitySimPeople = CitySimPeople.new(_s, _h, _flow, _body, _police)
var _cars: CitySimCars = CitySimCars.new(_s, _h, _flow, _police)
var _shots: CitySimShots = CitySimShots.new(_s, _h, _body, _police, _flow)
var _render: CitySimRender = CitySimRender.new(_s)


func _init() -> void:
	_s.init(1)


func backend_name() -> StringName:
	return &"gdscript"


func init(seed_value: int) -> void:
	_s.init(seed_value)
	_flow.reset()
	_police.reset()


func set_radii(ra: float, rb: float, riot: float) -> void:
	_s.ra = ra
	_s.rb = rb
	_s.riot_r = riot


func stamp_chunk(cx: int, cy: int, tiles: PackedByteArray, cells: PackedByteArray) -> void:
	SimArrays.copy_chunk(_s, cx, cy, tiles, cells)


func clear_chunk(cx: int, cy: int) -> void:
	SimArrays.copy_chunk(
		_s, cx, cy, CityChunk.zeros(CityChunk.TILES), CityChunk.zeros(CityChunk.CELLS)
	)


func cell_at(x: float, y: float) -> int:
	return _s.cell_at(x, y)


func tile_at(x: float, y: float) -> int:
	return _s.tile_at(x, y)


func spawn(spec: PackedFloat64Array) -> int:
	var i: int = _s.spawn(spec) if spec.size() == SimConst.SP_LEN else -1
	if i >= 0:
		_render.car_state[i] = 0
	return i


func set_riot_centre(i: int, x: float, y: float) -> void:
	_s.sx[i] = x
	_s.sy[i] = y


func kill(i: int) -> void:
	_s.kill(i)


func strike(i: int, vx: float, vy: float, lethal: bool) -> void:
	CitySimStrike.strike(_s, i, vx, vy, lethal)


func scare(x: float, y: float) -> void:
	_shots.scare(x, y)


func set_obstacles(xy: PackedFloat64Array) -> void:
	_s.obst = xy.slice(0, mini(xy.size() >> 1, SimConst.OBST_MAX) * 2)


func set_heat(level: int, x: float, y: float) -> void:
	_police.set_heat(level, x, y)


func set_traffic(mode: int) -> void:
	_s.tidy = mode == 1


func set_free_spot(mode: int) -> void:
	_s.free_spot = mode == 1


func set_swing_back(mode: int) -> void:
	_s.swing_back = mode == 1


func set_city_spell(mode: int) -> void:
	_s.city_spell = mode == 1


func set_shown(x0: float, y0: float, x1: float, y1: float) -> void:
	_s.shown = PackedFloat64Array([x0, y0, x1, y1])


func get_out(i: int, x: float, y: float, late: float) -> void:
	CitySimCarCrew.get_out(_s, i, x, y, late)


func heat_level() -> int:
	return _police.level


func set_police(tune: PackedFloat64Array) -> void:
	_police.set_tune(tune)


func set_car_state(i: int, state: int) -> void:
	if i >= 0 and i < SimConst.CAP:
		_render.car_state[i] = state


func step(dt: float, camx: float, camy: float, tgx: float, tgy: float) -> void:
	_s.time += dt
	_s.camx = camx
	_s.camy = camy
	_body.clear_step()
	CitySimTier.tier(_s, dt, camx, camy)
	_h.build(camx, camy)
	var gx: float = tgx
	var gy: float = tgy
	if _police.level >= 0:  # n18 living police: the field leads to the last-seen point
		_police.pass_step(dt)
		gx = _police.heat_x
		gy = _police.heat_y
	if _police.level != 0:
		_flow.update(gx, gy)
	for i: int in SimConst.CAP:
		if _s.alive[i] == 0:
			continue
		var k: int = _s.kind[i]
		if k == SimConst.K_PED:
			_people.ped(i, dt)
		elif k == SimConst.K_COP:
			_people.cop(i, dt, tgx, tgy)
		else:
			_cars.car(i, dt, gx, gy)  # police cars route to the field's goal
	_body.resolve()
	_shots.step(dt)
	SimArrays.count(_s)


func get_counters() -> PackedInt32Array:
	return _s.counters.duplicate()


func snapshot() -> PackedFloat64Array:
	return SimArrays.snapshot(_s)


func set_body(spec: PackedFloat64Array) -> void:
	_body.set_spec(spec)


func body_result() -> PackedFloat64Array:
	return _body.result()


func set_render(mms: Array[RID], clips: PackedInt32Array, hips: Vector2 = Vector2.ZERO) -> void:
	_render.setup(mms, clips, hips)


func write_render(vx0: float, vy0: float, vx1: float, vy1: float) -> void:
	_render.write(vx0, vy0, vx1, vy1)


func set_rig_slots(slots: PackedInt32Array) -> void:
	_render.set_rig_slots(slots)


func set_person_px(px: float) -> void:
	_render.person_px = px


func get_variants() -> PackedByteArray:
	return _s.variant.duplicate()


func get_render_counts() -> PackedInt32Array:
	return _render.counts.duplicate()


func flow_stats() -> PackedInt32Array:
	return _flow.stats.duplicate()


func flow_dist(x: float, y: float) -> int:
	return _flow.dist(x, y)


func sight(x0: float, y0: float, x1: float, y1: float) -> bool:
	return _flow.sight(x0, y0, x1, y1)


func cop_sees(x: float, y: float, r: float) -> bool:
	return _flow.cop_sees(x, y, r)
