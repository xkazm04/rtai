class_name PocketFights
extends RefCounted
## The hunt's random gauntlet runs from wave 5: how long Rivet had no way out (PocketRoom), shut
## in by walls and cars, or held by a robot's body, and where the longest of it was.

const EVERY: int = 10
const NAMES: Array[String] = ["open", "held", "shut"]

var limit: int = 5400
var _total: Array[int]
var _longest: Array[int]
var _spell: Array[int]
var _from: Vector2
var _roamed: float
var _where: String


func play(seed_value: int) -> String:
	RunMemory.restore({})  # what a boss learned in the seed before
	var case: WaveCase = WaveCase.new()
	case.seed = seed_value
	case.mode = &"gauntlet"
	case.start_wave = 5
	var bus: EventBus = EventBus.new()
	var data: DataStore = DataStore.new()
	var pilot: FuzzMutant = FuzzMutant.new()
	pilot.configure(&"average", &"random", seed_value)
	var run: WavePlay = case.open(bus, data, pilot)
	run.owned = [bus, data]
	_total = [0, 0, 0]
	_longest = [0, 0, 0]
	_spell = [0, 0, 0]
	_where = ""
	while run.session.tick() < limit and not run.over():
		run.step()
		if run.session.tick() % EVERY == 0:
			_look(run.session.stage, run.session.tick())
	var said: String = (
		"seed %d: %d ticks, held %d (longest %d), shut %d (longest %d) %s"
		% [seed_value, run.session.tick(), _total[1], _longest[1], _total[2], _longest[2], _where]
	)
	run.close()
	return said


func _look(stage: ArenaStage, tick: int) -> void:
	var way: PocketRoom.Way = PocketRoom.way(stage.arena)
	var at: Vector2 = stage.arena.rivet.pos
	if way == PocketRoom.Way.OPEN:
		_from = at
		_roamed = 0.0
	_roamed = maxf(_roamed, at.distance_to(_from))
	_total[way] += EVERY
	for k: int in 3:
		_spell[k] = _spell[k] + EVERY if k == way else 0
		if _spell[k] > _longest[k] and k > 0:
			_where = (
				"%s to tick %d at %s, roamed %.1f m, by %s"
				% [NAMES[k], tick, at.snappedf(0.1), _roamed, _near(stage, at)]
			)
		_longest[k] = maxi(_longest[k], _spell[k])


## The cars and boxes that touch his 3 m.
func _near(stage: ArenaStage, at: Vector2) -> String:
	var out: Array[String] = []
	for b: VehicleBody in stage.vehicles.cars:
		if b.pos.distance_to(at) < 5.0:
			var state: String = VehicleBody.State.keys()[b.state]
			out.append(
				"car %s %s %.0f deg" % [state, b.pos.snappedf(0.1), rad_to_deg(b.head.angle())]
			)
	for box: Rect2 in stage.walls.boxes:
		if box.grow(1.4).has_point(at):
			out.append("box %s %s" % [box.position.snappedf(0.1), box.size.snappedf(0.1)])
	return "; ".join(PackedStringArray(out))
