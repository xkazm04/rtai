extends GutTest
## n45 (--shoot-standing-n45): after a car has knocked him down his trigger waits until he is drawn
## on his feet; one still held fires then without a new press, and he lies no longer than before.

const Drive: GDScript = preload("res://tests/scenarios/scenario_vehicle_drive.gd")
const NOSE: Vector2 = Vector2.RIGHT
const ON: String = "--shoot-standing-n45=on"

var _world: World
var _bus: EventBus
var _data: DataStore
var _city: CitySystem
var _stage: RoamStage
var _fire: int = 0
## Rounds while he lies, while he gets up, and on his feet.
var _lying: int = 0
var _rising: int = 0
var _up: int = 0
## Ticks from the end of the lying to the first round (-1: none).
var _first: int = -1


func after_each() -> void:
	CarKnock.set_on(-1)
	LaunchArgs.parse()
	_world.free()
	_bus.free()
	_data.free()


## Free roam on an empty street, `gun` in his hand.
func _start(flags: PackedStringArray, gun: StringName) -> void:
	LaunchArgs.parse(flags)
	CarKnock.set_on(1)
	_world = World.new()
	_bus = EventBus.new()
	_data = DataStore.new()
	_world.start(_bus, _data, 53)
	_city = CitySystem.new(false)
	_world.add_system(_city)
	_city.spawner.targets = CityTargets.street(0, 0, 0)
	_city.residency.update(_city.focus)
	var lane: Vector2 = Drive.call(&"_east_lane", _city)
	var at: Vector2 = lane + NOSE * 32.0
	_city.focus = at
	_city.target = at
	_city.body.pos = at
	_stage = RoamWorld.stage_for(_city, null)
	_stage.pilot = StagePilot.new(PlayerActions.shipped(true))
	_world.add_system(_stage)
	_stage.arena.settle = BodySettle.new()
	_stage.arena.rivet.pos = at
	_fire = 1 << _stage.pilot.actions.bit(&"fire")
	_play(2, false)
	var carry: RivetCarry = _stage.pilot.carry
	carry.take(gun, _stage.arena)
	carry.select(carry.slot_of(gun), _stage.arena, gun)
	_play(40, false)


func _hold(held: bool) -> void:
	var hand: Still = Still.new()
	hand.buttons = PlayerCommand.pack_aim(NOSE, _stage.pilot.actions) | (_fire if held else 0)
	_world.loop().set_input(hand)


func _play(ticks: int, held: bool) -> void:
	_hold(held)
	for i: int in ticks:
		_world.loop().step()


func _shots() -> int:
	var gun: GunHand = _stage.arena.gun
	return gun.shots_fired if gun != null else _stage.shots_fired


## A city car runs him over; the trigger is held from before the knock.
func _run_over() -> void:
	var from: Vector2 = _stage.arena.rivet.pos - NOSE * 24.0
	var spec: Array = [SimConst.K_CAR, from.x, from.y, 1.0, 0.0, 0, 0, 12.0, from.y, 0]
	assert_gte(_city.sim.spawn(PackedFloat64Array(spec)), 0)
	_hold(true)
	for i: int in 400:
		_stage.arena.rivet.hp = _stage.arena.rivet.max_hp
		if not _city.body.knocked():
			_world.loop().step()
	assert_true(_city.body.knocked(), "the car reached him")


## Counts the rounds from the knock to 100 ticks after the lying.
func _count() -> int:
	_lying = 0
	_rising = 0
	_up = 0
	_first = -1
	var lay: int = 0
	var since: int = 0
	while since < 100:
		var had: int = _shots()
		_world.loop().step()
		var n: int = _shots() - had
		if _city.body.knocked():
			lay += 1
			_lying += n
			continue
		since += 1
		_rising += n if since <= CarKnock.rise_ticks else 0
		_up += n if since > CarKnock.rise_ticks else 0
		if n > 0 and _first < 0:
			_first = since
	return lay


func test_off_he_fires_while_he_is_still_down() -> void:
	_start(["--shoot-standing-n45=off"], &"machine_pistol")
	_run_over()
	@warning_ignore("return_value_discarded")
	_count()
	assert_gt(_rising, 0, "as before: rounds leave from the ground")


func test_a_held_trigger_waits_until_he_is_up() -> void:
	for gun: StringName in [&"machine_pistol", &"pistol"]:
		_start([ON], gun)
		_run_over()
		assert_almost_eq(
			_count(),
			roundi(_city.body.table.car_hit.z * SimClock.TICK_RATE),
			2,
			"no longer on the ground"
		)
		assert_eq(_lying + _rising, 0, "%s: none from the ground" % gun)
		assert_gt(_up, 0, "%s: and then without a new press" % gun)
		assert_eq(_first, CarKnock.rise_ticks + 1, "%s: on the first tick he stands" % gun)
		if gun != &"pistol":
			after_each()


func test_the_blast_of_his_own_car_counts_too() -> void:
	_start([ON], &"machine_pistol")
	CityChase.fling(_city.body, _stage.arena.rivet.pos, NOSE, VehicleBlastExit.FLING_MPS)
	_hold(true)
	@warning_ignore("return_value_discarded")
	_count()
	assert_eq(_lying + _rising, 0)
	assert_gt(_up, 0)


func test_a_bottle_in_his_claw_does_not_leave_from_the_ground() -> void:
	_start([ON], &"molotov")
	_play(3, true)
	assert_true(_stage.pilot.throw.winding(), "he was winding up")
	CityChase.fling(_city.body, _stage.arena.rivet.pos, NOSE, VehicleBlastExit.FLING_MPS)
	@warning_ignore("return_value_discarded")
	_count()
	assert_eq(_lying + _rising, 0)
	assert_gt(_up, 0, "the button is still held: he throws once he stands")


func test_he_walks_as_soon_as_before_and_a_blade_does_not_wait() -> void:
	_start([ON], &"pistol")
	var body: RivetBody = _city.body
	var arena: CombatArena = _stage.arena
	var push: TickInput = TickInput.new(_fire | 1, 5, 7)
	body.knock_left = 0.5
	assert_eq(CarKnock.take(body, arena, push).buttons, 0)
	body.knock_left = 0.0
	arena.tick += 1
	var got: TickInput = CarKnock.take(body, arena, push)
	assert_eq([got.buttons & _fire, got.buttons & 1, got.move_x, got.move_y], [0, 1, 5, 7])
	arena.rivet.weapon = MeleeTable.weapon_ids()[0]
	assert_eq(CarKnock.take(body, arena, push), push, "a blade swings as before")


func test_the_wait_never_outlives_him() -> void:
	_start([ON], &"pistol")
	var body: RivetBody = _city.body
	var arena: CombatArena = _stage.arena
	var push: TickInput = TickInput.new(_fire)
	body.knock_left = 0.5
	@warning_ignore("return_value_discarded")
	CarKnock.take(body, arena, push)
	CarKnock.stand(body)
	assert_eq(CarKnock.take(body, arena, push), push, "awake at home: his hands are his")
	body.hands_from = arena.tick + 5000
	assert_eq(CarKnock.take(body, arena, push), push, "a tick of another fight means nothing")


func test_the_wait_is_the_drawn_rise() -> void:
	_start([ON], &"pistol")
	var amt: float = RigClips.DOWN_SPRAWL
	var ticks: int = 0
	while amt > CarKnock.UP:
		amt = move_toward(amt, 0.0, SimClock.TICK_DT / RigClips.DOWN_RISE_S)
		ticks += 1
	assert_between(CarKnock.rise_ticks, ticks - 1, ticks + 1)


class Still:
	extends InputSource
	var buttons: int = 0

	func sample(_tick: int) -> TickInput:
		return TickInput.new(buttons)
