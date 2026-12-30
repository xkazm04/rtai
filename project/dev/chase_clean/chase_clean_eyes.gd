class_name ChaseCleanEyes
extends DoctorEyes
## The scene doctor's list of a tick without a window: the same cars and people, a picture of the
## doctor's own size round Rivet, the kerb's cars read off the city's chunks (no view parks them).
## Nobody has a drawing here, so the doctor's rule for glides stays silent.

## Half of what the doctor's 1280 x 720 window shows on foot (32 px a metre).
const HALF_M: Vector2 = Vector2(20.0, 11.25)

var _kerb_cars: Array[DoctorThing] = []


## The world's own systems; no view is looked for.
func bind(p_world: World) -> void:
	world = p_world
	for sys: WorldSystem in world.loop()._systems:
		city = sys as CitySystem if sys is CitySystem else city
		service = sys as VehicleService if sys is VehicleService else service
		stage = sys as ArenaStage if sys is ArenaStage else stage


func sample(_root: Node) -> DoctorSample:
	var s: DoctorSample = DoctorSample.new()
	s.tick = tick()
	s.seen = Rect2(city.focus - HALF_M, HALF_M * 2.0)
	_walls.city = city
	s.wall_depth = _walls.depth
	if s.tick % 60 < 2 or _kerb_cars.is_empty():
		_read_kerb()
	for b: VehicleBody in service.cars:
		s.cars.append(DoctorThing.car("own car %d" % b.id, b.art, b.pos, b.head))
	s.cars.append_array(_kerb_cars)
	crowd.read(s, city, null, world, city.focus)
	_walls.read(stage, s.cars)
	_fighters(s)
	return s


func _read_kerb() -> void:
	_kerb_cars.clear()
	for key: Vector2i in city.residency.resident_keys():
		var c: CityChunk = city.residency.chunk_at(key)
		for k: int in c.command_count():
			var o: int = k * CityChunk.XF_STRIDE
			var art: int = VehicleParked.row(c.tex[k])
			var at: Vector2 = Vector2(c.xf[o], c.xf[o + 1])
			if art < 0 or c.xf[o + 3] > 0.5 or at.distance_to(city.focus) > NEAR_M:
				continue
			var id: String = "kerb %.1f,%.1f" % [at.x, at.y]
			var t: DoctorThing = DoctorThing.car(id, art, at, Vector2.from_angle(c.xf[o + 2]))
			t.fixed = true
			_kerb_cars.append(t)
