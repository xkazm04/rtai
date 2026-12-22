extends GutTest
## n43 street: the city's sim cannot tell the street's life is there. One world under the real
## CityView with the life mounted by its own hook, one with nothing drawn: the same state hash all
## the way. It fails when no StreetLife was built or nobody was out: two empty runs agree too
## (a headless World builds no view, which once passed for this proof).

const TICKS: int = 600
const HASH_EVERY: int = 30
const HEAT_AT: int = 240

var _out: int = 0
var _fled: int = 0
var _steps: int = 0


func before_all() -> void:
	ViewMode.select("combo")


func after_all() -> void:
	ViewMode.select("top")
	LaunchArgs.parse()


## The hashes of one run; `drawn` puts the view, and the life the flag mounts, over it.
func _run(drawn: bool) -> PackedStringArray:
	var world: World = World.new()
	world.start(Events, Data, 7)
	add_child(world)
	var city: CitySystem = CitySystem.new(true)
	world.add_system(city)
	var life: StreetLife = _draw(world, city) if drawn else null
	var hashes: PackedStringArray = PackedStringArray()
	for tick: int in TICKS:
		if tick == HEAT_AT:
			city.sim.set_heat(2, city.target.x, city.target.y)
		world.loop().step()
		if life != null:
			_watch(life, tick)
		if tick % HASH_EVERY == 0:
			@warning_ignore("return_value_discarded")
			hashes.append(world.loop().state_hash())
	world.free()
	return hashes


func _draw(world: World, city: CitySystem) -> StreetLife:
	LaunchArgs.parse(["--street-n43=on"])
	var view: CityView = CityView.new()
	view.clock = world.context().clock
	world.add_child(view)
	view.setup(city)
	return view.get_node_or_null(^"StreetLife") as StreetLife


## A frame a tick, and a blow landed by Rivet once the police come (as the fight reports it).
func _watch(life: StreetLife, tick: int) -> void:
	var view: CityView = life.get_parent() as CityView
	view._process(0.0)
	if tick == HEAT_AT:
		@warning_ignore("return_value_discarded")
		life.ears._landed.append(life.env.rivet)
	life._process(0.0)
	_steps += life._steps
	var out: int = 0
	for place: StreetPlace in life.places:
		for p: StreetPerson in place.people:
			out += int(not p.hidden())
			_fled += int(p.state == StreetPerson.State.RUN)
	_out = maxi(_out, out)


func test_the_citys_sim_is_the_same_with_the_street_alive() -> void:
	var alive: PackedStringArray = _run(true)
	assert_gt(_steps, TICKS / 2, "a StreetLife was built and stepped with the sim")
	assert_gt(_out, 6, "people were out")
	assert_gt(_fled, 0, "and ran when shots were heard")
	var bare: PackedStringArray = _run(false)
	assert_eq(alive, bare)
	assert_ne(alive[0], alive[-1], "the sim moved")
	Log.info("street_life", "city: %d out, %d ticks of running" % [_out, _fled])


func test_with_the_flag_off_nothing_is_mounted() -> void:
	LaunchArgs.parse(["--street-n43=off"])
	assert_null(StreetLife.mount_city(null, null))
