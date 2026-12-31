extends GutTest
## n45 (--one-more-touch-n45): once the officers have stopped him and he drives off, the first hit
## that would wreck his car leaves it a sliver; the next one counts in full. Not for a car that
## stands, nor again for one that is on its sliver.

const OLD: PackedStringArray = ["--cars-n39=on", "--cars-n40=on", "--chase-bites-n45=on"]
const ON: String = "--one-more-touch-n45=on"
const HARD_MPS: float = 60.0


class Town:
	extends VehicleWorld
	var free_roam: bool = true

	func open_city() -> bool:
		return free_roam

	func surface(_x: float, _y: float) -> int:
		return SimConst.C_LANE

	func crew_out(_at: Vector2, _head: Vector2, _toward: Vector2, _squad: bool) -> int:
		return 2


var _svc: VehicleService
var _him: VehicleBody
var _pu: VehiclePursuit


func after_each() -> void:
	_svc = null
	LaunchArgs.parse()


func _start(flags: PackedStringArray) -> void:
	LaunchArgs.parse(OLD + flags)
	_svc = VehicleService.new()
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	_svc.setup(World.build_context(bus, data, 1))
	_svc.world = Town.new()
	_him = _svc.spawn_parked(&"sedan", Vector2(90, 0), Vector2.RIGHT)
	_svc.driving = _him
	bus.wanted_changed.emit(2)
	_pu = _svc.night.pursuit
	_pu._next_spawn = 100000


func _play(ticks: int, gas: int = 0) -> void:
	for t: int in ticks:
		_svc.step(t, TickInput.new(0, 0, -gas * TickInput.AXIS_MAX))


## A cruiser stops at him and its crew takes aim.
func _stopped() -> void:
	var cop: VehicleBody = _svc.spawn_parked(
		VehiclePursuit.KIND, Vector2(82, 0), Vector2.RIGHT, VehiclePursuit.ART
	)
	_pu.cars.append(cop.id)
	_pu.cursor[cop.id] = _pu.trail_end()
	for t: int in 400:
		if not _pu.plan.halt.holding:
			_play(1)
	assert_true(_pu.plan.halt.holding, "they have stopped him")


## He drives until he is out of the ring.
func _drives_off() -> void:
	for t: int in 200:
		if _pu.plan.halt.broke == 0:
			_play(1, 1)
	assert_eq(_pu.plan.halt.broke, 1, "he has driven off")


## A blow that would wreck any car, as a collision deals it, inside a step of the night.
func _blow(b: VehicleBody) -> void:
	_svc.night.begin(_svc)
	@warning_ignore("return_value_discarded")
	_svc.rules.hurt(b, HARD_MPS, true)
	_svc.night.settle(_svc, _svc._contacts)


## The ticks one touch lasts, without another.
func _after_the_touch() -> void:
	for t: int in VehicleOneMore.TOUCH_TICKS:
		_svc.night.begin(_svc)


func _burns(b: VehicleBody) -> bool:
	return _svc.night.fuse.blast.fuses.has(b.id)


func test_off_the_first_touch_ends_it() -> void:
	_start(["--one-more-touch-n45=off"])
	assert_null(_svc.night.fuse.one_more)
	_stopped()
	_drives_off()
	_blow(_him)
	assert_true(_burns(_him), "as before: one touch and it burns")


func test_the_first_hit_leaves_a_sliver_and_the_next_counts() -> void:
	_start([ON])
	_stopped()
	_drives_off()
	_blow(_him)
	assert_false(_burns(_him), "he survives this one")
	assert_almost_eq(_him.hp_lost, _svc.rules.hp, 0.02, "with a sliver")
	assert_ne(_him.state, VehicleBody.State.WRECK)
	_after_the_touch()
	_blow(_him)
	assert_true(_burns(_him), "the next one counts in full")
	assert_eq(_svc.night.fuse.one_more.spared, 1)


func test_a_lesser_hit_costs_what_it_always_did_and_spends_nothing() -> void:
	_start([ON])
	_stopped()
	_drives_off()
	var had: float = _him.hp_lost
	_svc.night.begin(_svc)
	assert_false(_svc.rules.hurt(_him, 8.0, true))
	_svc.night.settle(_svc, _svc._contacts)
	assert_almost_eq(_him.hp_lost - had, _svc.rules.damage_for(8.0, true), 0.001)
	_blow(_him)
	assert_false(_burns(_him), "the touch is still his")


func test_a_car_that_stands_among_them_has_nothing() -> void:
	_start([ON])
	_stopped()
	_blow(_him)
	assert_true(_burns(_him))


func test_without_a_stop_there_is_nothing_either() -> void:
	_start([ON])
	_play(60, 1)
	_blow(_him)
	assert_true(_burns(_him))


func test_one_touch_is_a_contact_and_not_a_tick() -> void:
	_start([ON])
	_stopped()
	_drives_off()
	for t: int in VehicleOneMore.TOUCH_TICKS:
		_blow(_him)
	assert_false(_burns(_him), "the same touch, some ticks long")
	assert_eq(_svc.night.fuse.one_more.spared, 1)
	_blow(_him)
	assert_true(_burns(_him), "it is never longer than that")


func test_a_new_stop_gives_nothing_to_a_car_on_its_sliver() -> void:
	_start([ON])
	var more: VehicleOneMore = _svc.night.fuse.one_more
	more.stopped(_him, 26.0)
	more.stopped(_him, 26.0)
	_him.vel = Vector2.RIGHT * 8.0
	_blow(_him)
	assert_false(_burns(_him))
	_after_the_touch()
	more.stopped(_him, _svc.rules.hp - _him.hp_lost)
	_blow(_him)
	assert_true(_burns(_him), "stopped again, but it has had its touch")


func test_it_is_for_his_car_while_he_is_in_it() -> void:
	_start([ON])
	var other: VehicleBody = _svc.spawn_parked(&"sedan", Vector2(140, 0), Vector2.RIGHT)
	var more: VehicleOneMore = _svc.night.fuse.one_more
	more.stopped(_him, 26.0)
	_him.vel = Vector2.RIGHT * 8.0
	_blow(other)
	assert_true(_burns(other), "another car burns as ever")
	_svc.driving = null
	_blow(_him)
	assert_true(_burns(_him), "he had left it")


func test_only_in_free_roam() -> void:
	_start([ON])
	(_svc.world as Town).free_roam = false
	_svc.night.fuse.one_more.stopped(_him, 26.0)
	_him.vel = Vector2.RIGHT * 8.0
	_blow(_him)
	assert_eq(_him.state, VehicleBody.State.WRECK, "a quest's cars wreck as they did")


func test_the_state_is_written_only_with_the_switch_on() -> void:
	var sizes: Array[int] = []
	for flag: String in ["--one-more-touch-n45=off", ON]:
		_start([flag])
		var out: StreamPeerBuffer = StreamPeerBuffer.new()
		_svc.night.fuse.write_state(out)
		sizes.append(out.get_size())
	assert_eq(sizes[1] - sizes[0], 16)
