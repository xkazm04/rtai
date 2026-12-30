extends Node
## n45 together: pockets of wrecks. Run with --n45=on.
##   node tools/dev/run.mjs pocket_probe --part=staged | --part=fights --first=200 --seeds=6
## staged: three thrown wrecks round Rivet, Rivet pushes for the way out; Torque absent, starting
## in the mouth, or held there (`plug`).
## One line a pocket and side: ticks until he is out (or how long he stayed in).
## fights: the hunt's random runs from wave 5; how long a pocket was shut, by wrecks or by a body.

const KNOWN_FLAGS: PackedStringArray = ["--part", "--first", "--seeds", "--ticks"]
const AT: Vector2 = Vector2(15.0, 0.0)
## In the mouth, between the noses of the two side cars.
const MOUTH: Vector2 = Vector2(5.2, 0.0)
const START: Vector2 = Vector2(1.8, 0.0)
const LONGEST: int = 8 * SimClock.TICK_RATE
const WIDTHS: Array[float] = [1.4, 2.0, 3.6]
## All three wrecks are turned by this much: Dent never lays one square.
const TURNS: Array[float] = [0.0, 0.35]
const EVERY: int = 10
const OUT_M: float = 7.5
const ROLL_EVERY: int = 45


class Pad:
	extends InputSource
	var stage: ArenaStage
	var rolls: bool = false
	var claws: bool = false
	var dashes: bool = false
	## He runs at the side car and rolls at it, as he would at a parked one.
	var over: bool = false

	var turn: float = 0.0

	func sample(tick: int) -> TickInput:
		if stage == null:
			return TickInput.new(0, 0, 0)
		var me: Vector2 = (stage.arena.rivet.pos - AT).rotated(-turn)
		var to: Vector2 = me.direction_to(Vector2(OUT_M + 2.0, 0.0))
		if me.x < 5.0:  # still between the two side cars: along them, not into them
			to = Vector2(1.0, clampf(-me.y, -0.3, 0.3)).normalized()
		var bits: int = 0
		if rolls and tick % ROLL_EVERY == 0:
			bits |= 1 << stage.pilot.actions.bit(&"roll")
		if over:
			to = Vector2(0.0, 1.0)
		to = to.rotated(turn)
		if dashes and tick % ROLL_EVERY == 20:
			bits |= 1 << stage.pilot.actions.bit(&"dash")
		if claws and tick % 24 < 2:
			bits |= 1 << stage.pilot.actions.bit(&"melee")
		return TickInput.new(
			bits, roundi(to.x * TickInput.AXIS_MAX), roundi(to.y * TickInput.AXIS_MAX)
		)


var _args: ArenaArgs


func _ready() -> void:
	_args = ArenaArgs.parse()
	_go.call_deferred()


func _go() -> void:
	if _args.text("--part", "staged") == "staged":
		for torque: StringName in [&"none", &"free", &"plug"]:
			for wide: float in WIDTHS:
				for how: StringName in [&"walk", &"roll", &"dash", &"claw", &"over"]:
					for turn: float in TURNS:
						_staged(wide, how, torque, turn)
	else:
		var first: int = _args.text("--first", "200").to_int()
		var fights: PocketFights = PocketFights.new()
		fights.limit = _args.text("--ticks", "5400").to_int()
		for seed_value: int in range(first, first + _args.text("--seeds", "6").to_int()):
			Log.info("pocket", fights.play(seed_value))
	get_tree().quit()


func _staged(wide: float, how: StringName, torque: StringName, turn: float) -> void:
	var bus: EventBus = EventBus.new()
	var data: DataStore = DataStore.new()
	var pad: Pad = _pad(how, turn)
	var run: GauntletRun = GauntletRun.new()
	run.seed = 3
	var s: GauntletSession = GauntletSession.open_street(bus, data, run, pad)
	var rivet: Fighter = s.stage.arena.rivet
	rivet.hp = 1.0e6
	rivet.max_hp = 1.0e6
	_wrecks(s, wide, turn)
	var body: Fighter = null
	if torque != &"none":
		body = GauntletBoss.new().mount(s.stage, s.world.context().rng, &"torque").fight.body
		body.hp = 1.0e6
	rivet.pos = AT + START.rotated(turn)
	for i: int in 25:  # the wrecks swell to their size, Rivet stands
		s.step()
		rivet.pos = AT + START.rotated(turn)
	if body != null:
		body.pos = AT + MOUTH.rotated(turn)
	pad.stage = s.stage
	var said: String = _push(s, body if torque == &"plug" else null, wide, turn)
	Log.info("pocket", "wide %.1f turn %.2f torque %s %s: %s" % [wide, turn, torque, how, said])
	pad.stage = null
	s.close()
	bus.free()
	data.free()


static func _pad(how: StringName, turn: float) -> Pad:
	var pad: Pad = Pad.new()
	pad.rolls = how in [&"roll", &"over"]
	pad.over = how == &"over"
	pad.dashes = how == &"dash"
	pad.claws = how == &"claw"
	pad.turn = turn
	return pad


## Until he is out or LONGEST is over; `plug` never leaves the mouth.
func _push(s: GauntletSession, plug: Fighter, wide: float, turn: float) -> String:
	var ways: Array[int] = [0, 0, 0]
	for i: int in LONGEST:
		if i % EVERY == 0:
			ways[PocketRoom.way(s.stage.arena)] += EVERY
		s.step()
		if plug != null:
			plug.pos = AT + MOUTH.rotated(turn)
		var me: Vector2 = (s.stage.arena.rivet.pos - AT).rotated(-turn)
		if me.x > OUT_M or absf(me.y) > wide * 0.5 + 2.2:
			return "out in %.2f s (ticks open/held/shut %s)" % [i * SimClock.TICK_DT, ways]
	return "STILL IN (ticks open/held/shut %s)" % [ways]


## One across the back, one along each side; the mouth is to the east.
func _wrecks(s: GauntletSession, wide: float, turn: float) -> void:
	var seg: GauntletSegment = s.street.current()
	for b: VehicleBody in s.stage.vehicles.cars.duplicate():
		if seg.bounds.has_point(b.pos):
			s.stage.vehicles.cars.erase(b)
	seg.station.props.clear()
	var half: Vector2 = VehicleCover.HALF
	var side: float = wide * 0.5 + half.y
	var spots: Array[Vector2] = [
		Vector2.ZERO, Vector2(half.y + half.x, side), Vector2(half.y + half.x, -side)
	]
	for i: int in 3:
		var away: Vector2 = AT + Vector2(-9.0, 5.0 * (i - 1))
		var car: VehicleBody = s.cars._park(seg, {"at": [away.x, away.y], "kind": "sedan"})
		DentCurbGap.seized(s.stage, car.pos)
		car.soul_hijacked = true
		car.pos = AT + spots[i].rotated(turn)
		car.head = (Vector2.DOWN if i == 0 else Vector2.RIGHT).rotated(turn)
		car.state = VehicleBody.State.WRECK
	s.street.rebuild(s.stage)
