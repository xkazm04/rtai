class_name StreetWaveTrial
extends RefCounted
## The gauntlet's first waves with the average bot, while wrecks are laid in the way as Dent's
## throws in a boss wave leave them. Three rules, none about how the fight goes:
##   - no man of a wave stands in the picture on the tick he joins it (--walk-in-n45);
##   - nobody walks through a wreck or stays inside one (--street-wrecks-n45);
##   - Rivet always has a way out, on foot, by a dodge or by a vault, within LOCKED ticks.

const FROM_WAVE: int = 1
const TICKS: int = 2400
## Half the picture of a 16:9 window in metres.
const PICTURE_M: Vector2 = Vector2(22.2, 13.3)
const THROW_EVERY: int = 180
const THROW_M: float = 4.5
const APART_M: float = 5.0
const TURNS: Array[float] = [0.0, 0.6, -0.6, 1.2, -1.2, 2.0, -2.0, 3.1]
## A car that comes down on a man may have him inside it this long: he is pushed out.
const GRACE: int = 30
const LOOK_EVERY: int = 10
const LOCKED: int = 30
const NEAR_M: float = 7.0
## Fewer than these and the street showed nothing (32 men and 10 wrecks when it was written).
const FEWEST_MEN: int = 10
const FEWEST_WRECKS: int = 4
const BOXED_TICK: int = 600

var came: int = 0
var thrown: int = 0
var faults: PackedStringArray = []
var _play: WavePlay
var _next: int = 60
var _seen: Dictionary[int, bool] = {}
var _down: Dictionary[int, int] = {}
var _cars: FuzzCarWatch
var _room: PinRoom = PinRoom.new()
var _shut: int = 0
var _shut_most: int = 0
var _popped: PackedStringArray = []
var _through: Array[Dictionary] = []


func play(seed_value: int) -> PackedStringArray:
	_open(seed_value)
	while _play.session.tick() < TICKS and not _play.over():
		var rivet: Fighter = _play.session.stage.arena.rivet
		rivet.hp = rivet.max_hp  # the watch is over the street, not over who wins
		if _play.session.tick() >= _next:
			_throw()
		if MendWatch.broken("boxed") and _play.session.tick() == BOXED_TICK:
			_box_in()
		_play.step()
		_arrivals()
		_cars.step()
		_ways()
	var ticks: int = _play.session.tick()
	_play.close()
	_through = _unexplained()
	_verdict()
	var said: Array = [seed_value, ticks, came, _popped.size(), thrown, _through.size(), _shut_most]
	Log.info(
		"street_wave",
		"seed %d: %d ticks, %d men, %d in the picture, %d wrecks, %d through one, shut %d" % said
	)
	return faults


func _open(seed_value: int) -> void:
	var case: WaveCase = WaveCase.new()
	case.seed = seed_value
	case.start_wave = FROM_WAVE
	case.profile = &"average"
	var bus: EventBus = EventBus.new()
	var data: DataStore = DataStore.new()
	var bot: GauntletTestPlayer = GauntletTestPlayer.new()
	bot.configure(&"average", &"random", seed_value)
	_play = case.open(bus, data, bot)
	_play.owned = [bus, data]
	_cars = FuzzCarWatch.new(_play)


## The car farthest from Rivet comes down near him, a wreck, turned: between him and the nearest
## foe where there is room, else on the first free side.
func _throw() -> void:
	var stage: ArenaStage = _play.session.stage
	var me: Vector2 = stage.arena.rivet.pos
	var foe: Fighter = null
	for h: Fighter in stage.arena.hostiles:
		if h.alive() and (foe == null or h.pos.distance_to(me) < foe.pos.distance_to(me)):
			foe = h
	var car: VehicleBody = null
	for b: VehicleBody in stage.vehicles.cars:
		if car == null or b.pos.distance_to(me) > car.pos.distance_to(me):
			car = b
	if foe == null or car == null:
		return
	var at: Vector2 = _free_spot(me, me.direction_to(foe.pos), car)
	if not at.is_finite():
		return
	DentCurbGap.seized(stage, car.pos)
	car.soul_hijacked = true
	car.pos = at
	car.head = Vector2.from_angle(thrown * 0.7)
	car.state = VehicleBody.State.WRECK
	_down[car.id] = _play.session.tick()
	_next = _play.session.tick() + THROW_EVERY
	thrown += 1


## The planted lock: four wrecks round Rivet and no vault.
func _box_in() -> void:
	var stage: ArenaStage = _play.session.stage
	stage.pilot.motion.vault.enabled = false
	_next = TICKS
	var off: Vector2 = Vector2(VehicleCover.HALF.x, VehicleCover.HALF.y + 1.0)
	for i: int in 4:
		var car: VehicleBody = stage.vehicles.cars[i]
		DentCurbGap.seized(stage, car.pos)
		car.soul_hijacked = true
		var side: Vector2 = Vector2.from_angle(PI * 0.5 * i)
		car.pos = stage.arena.rivet.pos + side * (off.y if i % 2 == 1 else off.y + 0.6)
		car.head = side.orthogonal()
		car.state = VehicleBody.State.WRECK


func _free_spot(me: Vector2, to_foe: Vector2, car: VehicleBody) -> Vector2:
	var stage: ArenaStage = _play.session.stage
	var ground: Rect2 = stage.arena.squad_ai.pit.bounds.grow(-VehicleCover.HALF.y)
	for turn: float in TURNS:
		var at: Vector2 = me + to_foe.rotated(turn) * THROW_M
		var apart: Callable = func(b: VehicleBody) -> bool:
			return b == car or b.pos.distance_to(at) > APART_M
		if ground.has_point(at) and stage.vehicles.cars.all(apart):
			return at
	return Vector2.INF


func _arrivals() -> void:
	var rivet: Vector2 = _play.session.stage.arena.rivet.pos
	for wave: GauntletLiveWave in _play.waves._live:
		for foe: Fighter in wave.members:
			if _seen.has(foe.id):
				continue
			_seen[foe.id] = true
			if foe.brain_owned:  # a real boss makes an entrance of his own
				continue
			came += 1
			var off: Vector2 = (foe.pos - rivet).abs()
			if off.x < PICTURE_M.x and off.y < PICTURE_M.y:
				@warning_ignore("return_value_discarded")
				_popped.append("%s %s m from Rivet" % [foe.archetype, off.snappedf(0.1)])


func _ways() -> void:
	var tick: int = _play.session.tick()
	if tick % LOOK_EVERY != 0:
		return
	var stage: ArenaStage = _play.session.stage
	var me: Vector2 = stage.arena.rivet.pos
	var near: bool = stage.vehicles.cars.any(
		func(b: VehicleBody) -> bool:
			return b.state == VehicleBody.State.WRECK and b.pos.distance_to(me) < NEAR_M
	)
	var none: bool = near and _room.look(stage) == PinRoom.Way.NONE
	_shut = _shut + LOOK_EVERY if none else 0
	_shut_most = maxi(_shut_most, _shut)


## The rows of the hunt's own watch that no landing explains.
func _unexplained() -> Array[Dictionary]:
	return _cars.crossed.filter(
		func(row: Dictionary) -> bool:
			var tick: int = row["tick"]
			var ticks: int = row["ticks"]
			var car: int = row["car"]
			var after: int = row["after"]
			var landed: bool = tick - _down.get(car, -GRACE) < GRACE or after in range(GRACE)
			return ticks > GRACE or not landed
	)


func _verdict() -> void:
	if not _popped.is_empty():
		var men: Array = [_popped.size(), came, _popped[0]]
		_fault("walk-in: %d of %d men stood in the picture as they arrived, first a %s" % men)
	if not _through.is_empty():
		var row: Dictionary = _through[0]
		var how: Array = [_through.size(), row["who"], row["doing"], row["ticks"], row["tick"]]
		_fault("street-wrecks: %d walks through a car, first %s (%s), %d ticks, tick %d" % how)
	if _shut_most > LOCKED:
		_fault("locked in: Rivet had no way out between wrecks for %d ticks" % _shut_most)
	if came < FEWEST_MEN or thrown < FEWEST_WRECKS:
		_fault("nothing seen: only %d men came and %d wrecks fell" % [came, thrown])


func _fault(what: String) -> void:
	@warning_ignore("return_value_discarded")
	faults.append(what)
