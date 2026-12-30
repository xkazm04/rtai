class_name WreckRingTrial
extends RefCounted
## Three thrown wrecks round Rivet and Torque held in the only gap (as dev/together/pocket_probe
## stages it): he must be out over a wreck within OUT ticks. It took 33 when it was mended, and he
## never got out before.

const AT: Vector2 = Vector2(15.0, 0.0)
const START: Vector2 = Vector2(1.8, 0.0)
const MOUTH: Vector2 = Vector2(5.2, 0.0)
const OUT: int = 60
const TRY: int = 180
const SETTLE: int = 25
const WIDTHS: Array[float] = [1.4, 2.0, 3.6]
const ROLL_EVERY: int = 45

var _s: GauntletSession
var _pad: Pad


class Pad:
	extends InputSource
	var roll_bit: int = -1
	var way: Vector2

	func sample(tick: int) -> TickInput:
		if roll_bit < 0:
			return TickInput.new()
		var bits: int = 1 << roll_bit if tick % ROLL_EVERY == 0 else 0
		var to: Vector2 = way * TickInput.AXIS_MAX
		return TickInput.new(bits, roundi(to.x), roundi(to.y))


## The longest time in ticks he took to get out of any of the rings.
func play(seed_value: int) -> int:
	var worst: int = 0
	for i: int in WIDTHS.size():
		worst = maxi(worst, _ring(seed_value, WIDTHS[i], 0.35 * (i % 2)))
	return worst


func _ring(seed_value: int, wide: float, turn: float) -> int:
	var bus: EventBus = EventBus.new()
	var data: DataStore = DataStore.new()
	var run: GauntletRun = GauntletRun.new()
	run.seed = seed_value
	_pad = Pad.new()
	_s = GauntletSession.open_street(bus, data, run, _pad)
	_lay(wide, turn)
	var body: Fighter = (
		GauntletBoss.new().mount(_s.stage, _s.world.context().rng, &"torque").fight.body
	)
	for i: int in SETTLE:
		_step(body, turn)
		_s.stage.arena.rivet.pos = AT + START.rotated(turn)
	_pad.way = Vector2.DOWN.rotated(turn)
	_pad.roll_bit = _s.stage.pilot.actions.bit(&"roll")
	var took: int = TRY
	for i: int in TRY:
		_step(body, turn)
		var me: Vector2 = (_s.stage.arena.rivet.pos - AT).rotated(-turn)
		if absf(me.y) > wide * 0.5 + 2.2:
			took = i
			break
	_s.close()
	bus.free()
	data.free()
	return took


func _step(body: Fighter, turn: float) -> void:
	var rivet: Fighter = _s.stage.arena.rivet
	rivet.hp = rivet.max_hp
	if MendWatch.broken("vault"):
		_s.stage.pilot.motion.vault.probe.hulls = null
	_s.step()
	body.pos = AT + MOUTH.rotated(turn)


## One wreck across the back, one along each side.
func _lay(wide: float, turn: float) -> void:
	var seg: GauntletSegment = _s.street.current()
	for b: VehicleBody in _s.stage.vehicles.cars.duplicate():
		if seg.bounds.has_point(b.pos):
			_s.stage.vehicles.cars.erase(b)
	seg.station.props.clear()
	var half: Vector2 = VehicleCover.HALF
	var side: float = wide * 0.5 + half.y
	for spot: Vector2 in [
		Vector2.ZERO, Vector2(half.y + half.x, side), Vector2(half.y + half.x, -side)
	]:
		var home: Vector2 = AT + Vector2(-9.0, 5.0 * signf(spot.y))
		var car: VehicleBody = _s.cars._park(seg, {"at": [home.x, home.y], "kind": "sedan"})
		DentCurbGap.seized(_s.stage, car.pos)
		car.soul_hijacked = true
		car.pos = AT + spot.rotated(turn)
		car.head = (Vector2.DOWN if spot == Vector2.ZERO else Vector2.RIGHT).rotated(turn)
		car.state = VehicleBody.State.WRECK
	_s.street.rebuild(_s.stage)
