class_name ArenaCarSeat
extends RefCounted
## Rivet in the driver's seat on a combat stage (w07 VC-07, `--car-seat=on`): what ArenaCars asks
## when it has a seat. The world's player is the stage's Rivet (key 1 beside a car gets in), the
## focus moves his fighter with the car and hides him from rounds (exposed = not in the car), the
## car meets the stage's walls and the city cells, and the car he sits in is no obstacle to him.
## Hits on the car reach him from D2 on (seat_share, owner Call 3 b; ArenaCarHits).

const FLAG: String = "--car-seat"
## wk 05 GA-21 (d): set on Rivet's fighter while he sits in a car; his rig hides then.
const SEATED: StringName = &"car_seated"

## Tests and dev benches: &"on" / &"off" overrides the flag; &"" reads it.
static var mode: StringName = &""

var rivet: Fighter = null
var walls: ArenaWalls = null
var cells: StageCells = null


static func on() -> bool:
	if mode != &"":
		return mode == &"on"
	return LaunchArgs.value(FLAG) == "on"


## A seat over `fight`'s Rivet and walls (and the city cells when the stage stands on the city);
## null when off.
static func make(fight: CombatArena, city_cells: StageCells) -> ArenaCarSeat:
	if not on():
		return null
	var s: ArenaCarSeat = ArenaCarSeat.new()
	s.rivet = fight.rivet
	s.walls = fight.walls
	s.cells = city_cells
	return s


func player_pos() -> Vector2:
	return rivet.pos


## Rivet rides with the car (in_car) or stands at `at` (out); rounds reach him only on foot.
func set_focus(at: Vector2, in_car: bool, svc: VehicleService) -> void:
	rivet.pos = at
	rivet.exposed = not in_car
	rivet.set_meta(SEATED, in_car)
	for b: VehicleBody in svc.cars:
		b.seated = in_car and b == svc.driving


func solid(x: float, y: float) -> bool:
	if cells != null and cells.solid(floori(x), floori(y)):
		return true
	if walls != null:
		for box: Rect2 in walls.boxes:
			if box.has_point(Vector2(x, y)):
				return true
	return false


## wk 05 GA-21 (d): Rivet's rig (and its held gun) hides while he sits in a car; the car card is
## his read. Before: his figure stood in the middle of the car's roof.
static func show_rivet(rigs: CharacterRigs, r: Fighter) -> void:
	var rig: CutRig = rigs.rig_for(r.id)
	if rig != null:
		rig.visible = not r.get_meta(SEATED, false)
