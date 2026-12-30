class_name CarChase
extends RefCounted
## One escape by car at wanted 3 in a world of its own (chase_clean_probe's `drive` take, tick for
## tick), to be stepped by hand: CarLooseProbe plays the same chase again up to a moment and then
## holds another stick there.

const RAISE_TICK: int = 60
const HEAT: int = 3

var world: World = null
var cars: VehicleService = null
var city: CitySystem = null
var hands: CarLooseHands = null
var _heat: CityHeat = null


static func open(host: Node, seed_value: int, careful: bool = false) -> CarChase:
	var c: CarChase = CarChase.new()
	DriveStart.place_override = "toner_room"
	c.world = World.new()
	c.world.set_process(false)
	c.world.start(Events, Data, seed_value)
	host.add_child(c.world)
	c.world._register_features(false)
	for sys: WorldSystem in c.world.loop()._systems:
		c.city = sys as CitySystem if sys is CitySystem else c.city
		c._heat = sys as CityHeat if sys is CityHeat else c._heat
	c.cars = c.world.vehicles
	var parked: VehicleBody = c.cars.cars.back()
	@warning_ignore("return_value_discarded")
	c.cars.try_enter(parked.pos)
	var rng: RandomNumberGenerator = c.world.context().rng.stream(&"escape_driver")
	var driver: CarEscapeDriver = CarEscapeDriver.new(c.cars, c.city.sim, rng)
	if careful:
		driver.careful(BotHand.named(&"average", c.world.context().rng.stream(&"bot_hand")))
	driver.tally = CarChaseTally.new()
	driver.tally.heat = func() -> int: return c._heat.meter.level
	driver.at_tick[RAISE_TICK] = c._raise
	c.hands = CarLooseHands.new(driver)
	c.world.loop().set_input(c.hands)
	return c


func step() -> void:
	world.loop().step()


## The car he drives while it can drive, else null.
func own() -> VehicleBody:
	var b: VehicleBody = cars.driving
	return b if b != null and b.state != VehicleBody.State.WRECK and b.fire_t < 0.0 else null


func close() -> void:
	world.loop().set_input(InputSource.new())  # the driver's tally holds this chase
	hands.driver.tally.heat = Callable()
	hands.driver.at_tick.clear()
	world.get_parent().remove_child(world)
	world.free()
	DriveStart.place_override = ""


func _raise() -> void:
	_heat.last_seen = city.target
	_heat.ever_seen = true
	_heat.meter.set_level(HEAT)
