extends RefCounted
## The drive course's runs (w07 VC-10): a lap of the 2 x 2-block square and the junction sweep,
## each a fresh VehicleService on a DriveCourseWorld driven by a VehicleAutopilot. Pure of wall
## clock: the same tree gives the same numbers.

## Clockwise lap, y down (the square sits one period in from the world edge, so every junction has
## street on all four sides as in the city): [point, entry m/s, is a junction entry]. Lanes keep
## right.
const LAP: Array[Array] = [
	[Vector2(192, 78), 14.0, true],  # north-east: the fast turn
	[Vector2(202, 94), 12.0, false],
	[Vector2(202, 192), 10.0, true],
	[Vector2(186, 202), 12.0, false],
	[Vector2(174, 202), 10.0, false],  # slalom: north of the south car, south of the north car
	[Vector2(160, 199), 9.0, false],
	[Vector2(144, 202), 9.0, false],
	[Vector2(128, 205), 9.0, false],
	[Vector2(114, 202), 10.0, false],
	[Vector2(88, 202), 10.0, true],
	[Vector2(78, 186), 12.0, false],
	[Vector2(78, 88), 10.0, true],
	[Vector2(94, 78), 12.0, false],
]
const START: Vector2 = Vector2(104, 78)
const SLALOM_CARS: Array[Vector2] = [Vector2(160, 204.5), Vector2(128, 199.5)]


static func _service(world: DriveCourseWorld) -> VehicleService:
	var svc: VehicleService = VehicleService.new()
	svc.setup(World.build_context(EventBus.new(), DataStore.new(), 1))
	svc.world = world
	return svc


## The arm: a handling preset and a steering mode (the menu-style static overrides).
static func configure(preset: String, steer: String) -> void:
	VehicleTuning.override = preset
	VehicleControls.override = steer


static func _pilot() -> VehicleAutopilot:
	var p: VehicleAutopilot = VehicleAutopilot.new()
	p.screen = VehicleControls.screen_on()
	return p


static func lap(profile: StringName, limit: int) -> Dictionary:
	var w: DriveCourseWorld = DriveCourseWorld.new()
	var svc: VehicleService = _service(w)
	for at: Vector2 in SLALOM_CARS:
		@warning_ignore("return_value_discarded")
		svc.spawn_parked(&"sedan", at, Vector2.RIGHT)
	var car: VehicleBody = svc.spawn_parked(profile, START, Vector2.RIGHT)
	@warning_ignore("return_value_discarded")
	svc.try_enter(car.pos)
	var pilot: VehicleAutopilot = _pilot()
	for row: Array in LAP:
		var at: Vector2 = row[0]
		var entry: float = row[1]
		pilot.add(at, entry)
	var out: Dictionary = _drive(svc, car, pilot, func() -> bool: return pilot.laps > 0, limit)
	var entries: Array[float] = []
	for k: int in LAP.size():
		var junction: bool = LAP[k][2]
		if junction:
			entries.append(snappedf(pilot.passed_at[k], 0.01))
	out["completed"] = pilot.laps > 0
	out["wall_contacts"] = w.contacts
	out["contact_ticks"] = w.contact_ticks
	out["junction_entry_mps"] = entries
	out["kerb_bumps"] = svc.controls.bumps
	return out


## Steps the service with the pilot's stick until `done` or `limit` ticks: ticks, hp lost,
## handbrake ticks, ticks with the car's centre on the sidewalk, max slip.
static func _drive(
	svc: VehicleService, car: VehicleBody, pilot: VehicleAutopilot, done: Callable, limit: int
) -> Dictionary:
	var hb: int = 0
	var walk: int = 0
	var slip: float = 0.0
	var t: int = 0
	while t < limit and not done.call():
		var input: TickInput = pilot.input_for(car)
		hb += 1 if input.is_pressed(VehicleService.BIT_HANDBRAKE) else 0
		svc.step(t, input)
		slip = maxf(slip, car.slip_angle_deg())
		walk += 1 if DriveCourseWorld.cell(car.pos.x, car.pos.y) == SimConst.C_WALK else 0
		t += 1
	return {
		"lap_ticks": t,
		"hp_lost": snappedf(car.hp_lost, 0.01),
		"handbrake_ticks": hb,
		"sidewalk_ticks": walk,
		"max_slip_deg": snappedf(slip, 0.01),
	}


## Single right turns (east-bound into the east street's south-bound lane) entered at 8..20 m/s
## without the handbrake: per speed, contacts, ticks with the car's centre on the sidewalk and
## whether the turn completed. Clean = completed, no contact, never on the sidewalk. The highest
## clean entry is the fastest measured turn-in speed of a clean turn.
static func sweep(profile: StringName, ticks: int) -> Dictionary:
	var rows: Array[Dictionary] = []
	var clean_to: float = 0.0
	for v: int in range(8, 21):
		var r: Dictionary = _turn(profile, float(v), ticks)
		rows.append(r)
		var done: bool = r["completed"]
		var hits: int = r["wall_contacts"]
		var walked: int = r["sidewalk_ticks"]
		var at_entry: float = r["at_entry_mps"]
		if done and hits == 0 and walked == 0:
			clean_to = maxf(clean_to, at_entry)
	return {"highest_clean_entry_mps": clean_to, "turns": rows}


static func _turn(profile: StringName, entry: float, ticks: int) -> Dictionary:
	var w: DriveCourseWorld = DriveCourseWorld.new()
	var svc: VehicleService = _service(w)
	var car: VehicleBody = svc.spawn_parked(profile, Vector2(148, 78), Vector2.RIGHT)
	@warning_ignore("return_value_discarded")
	svc.try_enter(car.pos)
	car.vel = Vector2.RIGHT * entry
	var pilot: VehicleAutopilot = _pilot()
	pilot.add(Vector2(192, 78), entry)
	pilot.add(Vector2(202, 94), entry)
	pilot.add(Vector2(202, 134), entry)
	var r: Dictionary = _drive(svc, car, pilot, func() -> bool: return pilot.index >= 2, ticks)
	return {
		"entry_mps": entry,
		"completed": pilot.index >= 2,
		"wall_contacts": w.contacts,
		"sidewalk_ticks": r["sidewalk_ticks"],
		"hp_lost": r["hp_lost"],
		"at_entry_mps": snappedf(pilot.passed_at[0], 0.01),
	}
