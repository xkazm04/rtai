class_name GauntletCars
extends RefCounted
## Parked cars in the gauntlet street (w07 VC-06, `--street-cars=on`): a VehicleService over an
## ArenaCars world (no seat: the street's cars stay static, owner Call 10 a) parks each window
## segment's vehicle_combat.json `street_cars` rows when the street's window brings the segment
## in and drops them when it leaves. Each car's footprint is a cover_low prop in its segment, so
## walls, blasts and the squad's route map see it; car combat (`--car-combat`) adds the rest
## (rounds, damage, the fuse). Ghost powers find the cars through stage.vehicles. No RNG.

const FLAG: String = "--street-cars"
## The cover prop's size round a parked car (the drawn hull, 4.6 x 1.9 m).
const FOOT: Vector2 = Vector2(4.6, 1.9)

## Tests and dev benches: &"on" / &"off" overrides the flag; &"" reads it.
static var mode: StringName = &""

var service: VehicleService = null
var street: GauntletStreet = null
var stage: ArenaStage = null
## "segment id@start x#row" -> the parked car.
var parked: Dictionary[String, VehicleBody] = {}
## car id -> the box it was parked with, and where (StreetCarSolids).
var _feet: Dictionary[int, Foot] = {}
var _rows: Dictionary = VehicleCombatRules.shipped().street_rows(CarsN40.on())  # d40: n40 more


## Only the vehicle draws here. Painting the low cover as street furniture as well
## would leave a crate and its ink shadow on the held floor when Dent takes the car.
class CarFootprint:
	extends ArenaStation.Prop


class Foot:
	var station: ArenaStation
	var prop: ArenaStation.Prop
	var at: Vector2


static func on() -> bool:
	if mode != &"":
		return mode == &"on"
	return LaunchArgs.value(FLAG) == "on"


## Adds the street's cars to `world` after the stage (null when off).
static func attach(world: World, p_stage: ArenaStage, p_street: GauntletStreet) -> GauntletCars:
	if not on():
		return null
	var cars: ArenaCars = ArenaCars.new()
	var svc: VehicleService = VehicleService.new()
	svc.world = cars
	cars.service = svc
	world.add_system(svc)
	p_stage.vehicles = svc
	if SquadCarBreak.enabled() or LaunchArgs.on(SquadDecision.FLAG):
		p_stage.arena.set_meta(SquadCarBoxes.STREET, svc)
	var combat: ArenaCarCombat = ArenaCarCombat.attach(world, p_stage.arena, svc)
	var g: GauntletCars = GauntletCars.new()
	g.service = svc
	g.street = p_street
	g.stage = p_stage
	@warning_ignore("return_value_discarded")
	p_street.window_changed.connect(g.sync)
	g.sync()
	if StreetCarSolids.on():
		var solids: StreetCarSolids = StreetCarSolids.new()
		solids.cars = g
		solids.combat = combat
		world.add_system(solids)
	return g


## `b` stands where it was parked and its box is still there.
func at_kerb(b: VehicleBody) -> bool:
	var foot: Foot = _feet.get(b.id)
	return foot != null and _stands(b, foot) and foot.prop in foot.station.props


## Takes the boxes whose car has gone off their stations. True when one went: the street's lists
## must be built again.
func drop_empty() -> bool:
	var standing: Dictionary[int, bool] = {}
	for b: VehicleBody in service.cars:
		if _feet.has(b.id) and _stands(b, _feet[b.id]):
			standing[b.id] = true
	var dropped: bool = false
	for id: int in _feet.keys():
		if standing.has(id):
			continue
		var foot: Foot = _feet[id]
		if foot.prop in foot.station.props:
			foot.station.props.erase(foot.prop)
			dropped = dropped or foot.station in stage.stations.stations
		@warning_ignore("return_value_discarded")
		_feet.erase(id)
	return dropped


static func _stands(b: VehicleBody, foot: Foot) -> bool:
	return (
		b.pos.distance_to(foot.at) < StreetCarSolids.AT_KERB_M
		and absf(b.head.x) > StreetCarSolids.STRAIGHT
	)


## Parks the window's cars, drops the ones whose segment left, and rebuilds the walls and route
## map when a segment gained its car props.
func sync() -> void:
	var want: Dictionary[String, bool] = {}
	var dressed: bool = false
	for seg: GauntletSegment in street.window:
		var rows: Array = _rows.get(String(seg.id), [])
		for i: int in rows.size():
			var key: String = "%s@%d#%d" % [seg.id, roundi(seg.start_x), i]
			var row: Dictionary = rows[i]
			var at: Array = row["at"]
			var x: float = at[0]
			if not RouteTail.keeps_car(seg, x):  # n45 road-ahead
				continue
			want[key] = true
			if not parked.has(key):
				parked[key] = _park(seg, row)
				dressed = true
	for key: String in parked.keys():
		if not want.has(key):
			service.cars.erase(parked[key])
			@warning_ignore("return_value_discarded")
			parked.erase(key)
	if dressed:
		street._install(stage)


func _park(seg: GauntletSegment, row: Dictionary) -> VehicleBody:
	var at_v: Array = row.get("at", [0, 0])
	var x: float = at_v[0]
	var y: float = at_v[1]
	var at: Vector2 = Vector2(seg.start_x + x, y)
	var prop: ArenaStation.Prop = (
		CarFootprint.new() if LaunchArgs.on("--dent-n41") else ArenaStation.Prop.new()
	)
	prop.kind = "cover_low"
	prop.at = at
	prop.size = FOOT
	seg.station.props.append(prop)
	var kind: StringName = StringName(str(row.get("kind", "sedan")))
	var at_m: Vector2 = stage.plan.base + at
	var car: VehicleBody = service.spawn_parked(kind, at_m, Vector2.RIGHT, parked.size() % 8)
	var foot: Foot = Foot.new()
	foot.station = seg.station
	foot.prop = prop
	foot.at = at_m
	_feet[car.id] = foot
	return car
