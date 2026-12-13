extends GutTest
## n39 ghosts, round 2: Dent's overload as a decision (DentFuse) and the aim preview's rules
## (DentAimView): an armed car ploughs through bodies, the blast grows with the fuse, and the
## view knows which car a seize would take and which bodies the lane crosses.

var _stage: CollectCallStage
var _pilot: StagePilot
var _dent: DentStage


func before_each() -> void:
	_open(1)


func after_each() -> void:
	SoulsN39.forced = -1


func _open(flag: int) -> void:
	SoulsN39.forced = flag
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	var ctx: WorldContext = World.build_context(bus, data, 1)
	_stage = CollectCallStage.new(StageLayout.shipped())
	_stage.setup(ctx)
	_pilot = StagePilot.new(PlayerActions.shipped())
	_stage.pilot = _pilot
	_pilot.ghosts.transform_unlocked = true
	_stage.arena.rivet.pos = Vector2(200.0, 200.0)
	var svc: VehicleService = autofree(VehicleService.new())
	svc.setup(ctx)
	_stage.vehicles = svc
	_dent = _pilot.ghosts.dent


func _press(action: StringName) -> void:
	var buttons: int = 1 << _pilot.actions.bit(action) if action != &"" else 0
	_stage.tick += 1
	_pilot.drive(_stage, TickInput.new(buttons, 0, 0))
	_stage.intent.clear()


func _ticks(n: int) -> void:
	for i: int in n:
		_press(&"")


func _seizable() -> VehicleBody:
	return DentAimView.seizable(_stage.arena.rivet, _stage.cars(), _dent)


## Dent's form, a sedan seized 6 m ahead, the fuse set to `heat`, a guard 3 m past the car.
func _armed_car_and_a_body(heat: float) -> Fighter:
	var forms: GhostForms = _pilot.ghosts.forms
	_press(&"power_hauler")
	_ticks(forms.table.form(&"tonnage").enter_ticks)
	_press(&"power_gearbox")
	_ticks(forms.table.switch_ticks)
	var rivet: Fighter = _stage.arena.rivet
	var ahead: Vector2 = rivet.facing.normalized()
	var car: VehicleBody = _stage.vehicles.spawn_parked(&"sedan", rivet.pos + ahead * 6.0, ahead)
	assert_eq(_seizable(), car, "the preview marks the car on the aim")
	_press(&"fire")
	assert_eq(_dent.car, car)
	_dent.heat = heat
	var guard: Fighter = _stage.arena.spawn_guard(car.pos + ahead * 3.0)
	guard.pos = car.pos + ahead * 3.0
	guard.max_hp = 50.0
	guard.hp = 50.0
	return guard


func test_the_blast_grows_from_min_k_when_it_arms_to_max_k_at_full_heat() -> void:
	var fuse: DentFuse = _dent.fuse
	var base: float = _dent.num(&"blast_radius_m")
	var arm: float = _dent.num(&"arm_k")
	_dent.heat = arm
	assert_almost_eq(fuse.radius_m(_dent), base * fuse.tuning.fuse_min_k, 0.001)
	_dent.heat = 1.0
	assert_almost_eq(fuse.radius_m(_dent), base * fuse.tuning.fuse_max_k, 0.001)
	_dent.heat = (arm + 1.0) * 0.5
	var mid: float = (fuse.tuning.fuse_min_k + fuse.tuning.fuse_max_k) * 0.5
	assert_almost_eq(fuse.radius_m(_dent), base * mid, 0.001)
	assert_lt(fuse.tuning.fuse_min_k, 1.0, "an early blast is the small one")
	assert_gt(fuse.tuning.fuse_max_k, 1.0, "a full fuse is bigger than the base's blast")


func test_an_armed_car_ploughs_through_a_body_and_blows_on_command() -> void:
	var guard: Fighter = _armed_car_and_a_body(0.5)
	var hp: float = guard.hp
	_ticks(40)
	assert_lt(guard.hp, hp, "the car struck him")
	assert_eq(_dent.blasts, 0, "and went on: a body does not set it off")
	assert_eq(_dent.fuse.ploughed, 1)
	assert_not_null(_dent.car, "still held")
	var want: float = _dent.fuse.radius_m(_dent)
	_press(&"melee")
	assert_eq(_dent.blasts, 1, "the command blows it")
	assert_almost_eq(_dent.fuse.blast_m, want, 0.2, "at the size the fuse had grown to")
	assert_almost_eq(_dent.fuse.shown_m(_dent), _dent.fuse.blast_m, 0.001, "the views keep it")


func test_a_full_fuse_blows_by_itself_at_the_biggest_size() -> void:
	var guard: Fighter = _armed_car_and_a_body(0.99)
	guard.pos += Vector2(500.0, 0.0)
	_ticks(6)
	assert_eq(_dent.blasts, 1)
	var most: float = _dent.num(&"blast_radius_m") * _dent.fuse.tuning.fuse_max_k
	assert_almost_eq(_dent.fuse.blast_m, most, 0.001)


func test_with_the_flag_off_the_first_body_sets_the_fixed_blast_off() -> void:
	_open(0)
	var guard: Fighter = _armed_car_and_a_body(0.5)
	assert_true(guard.alive())
	_ticks(40)
	assert_eq(_dent.blasts, 1, "the base: an armed car blows on its first contact")
	assert_almost_eq(_dent.fuse.blast_m, _dent.num(&"blast_radius_m"), 0.001)
	assert_eq(_dent.fuse.ploughed, 0)


func test_no_car_on_the_aim_means_no_bracket() -> void:
	assert_null(_seizable())


func test_the_lane_bends_toward_the_aim_point_and_marks_only_the_bodies_it_crosses() -> void:
	var link: GearboxLink = _dent.link
	assert_true(link.link(0, Vector2.ZERO, 0.0))
	var lane: PackedVector2Array = DentAimView.lane(link, Vector2(6.0, 8.0), 50)
	assert_gt(lane.size(), 10)
	assert_eq(lane[0], Vector2.ZERO)
	var tip: Vector2 = lane[lane.size() - 1]
	assert_gt(tip.y, 1.0, "it turned toward the aim point")
	var probe: GearboxLink = GearboxLink.new(PowerTable.load_default().gearbox)
	assert_true(probe.link(0, Vector2.ZERO, 0.0))
	for i: int in 50:
		probe.step(Vector2(6.0, 8.0))
	assert_almost_eq(tip, probe.pos, Vector2.ONE * 0.001, "the preview is the link's own drive")
	var on: Fighter = Fighter.make(Fighter.Kind.GUARD, 5, lane[lane.size() / 2], 1.0)
	var off: Fighter = Fighter.make(Fighter.Kind.GUARD, 6, Vector2(-6.0, -6.0), 1.0)
	var all: Array[Fighter] = [on, off]
	var got: Array[Fighter] = DentAimView.crossed(all, lane, _dent.num(&"car_reach_m"))
	assert_eq(got, [on] as Array[Fighter])


func test_the_fuse_view_beats_faster_and_rattles_harder_as_it_grows() -> void:
	assert_gt(DentFuseView.pulse_ticks(0.0), DentFuseView.pulse_ticks(1.0) * 3)
	assert_gt(DentFuseView.rattle_m(1.0), DentFuseView.rattle_m(0.0) * 3.0)


func test_the_held_car_bucks_harder_as_the_fuse_grows_and_not_at_all_when_calm() -> void:
	assert_eq(_dent.fuse.buck(_dent, 7, false), Vector3.ZERO, "no car held")
	@warning_ignore("return_value_discarded")
	_armed_car_and_a_body(0.1)
	var most_cold: float = 0.0
	var most_hot: float = 0.0
	for tick: int in 120:
		_dent.heat = 0.1
		most_cold = maxf(most_cold, absf(_dent.fuse.buck(_dent, tick, false).z))
		_dent.heat = 0.95
		most_hot = maxf(most_hot, absf(_dent.fuse.buck(_dent, tick, false).z))
	assert_gt(most_hot, most_cold * 3.0)
	assert_eq(_dent.fuse.buck(_dent, 7, true), Vector3.ZERO, "reduced motion")
