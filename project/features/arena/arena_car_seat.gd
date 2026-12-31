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


## Rivet rides with the car (riding) or stands at `at` (out); rounds reach him only on foot.
func set_focus(at: Vector2, riding: bool, svc: VehicleService) -> void:
	rivet.pos = at
	rivet.exposed = not riding
	rivet.set_meta(SEATED, riding)
	for b: VehicleBody in svc.cars:
		b.seated = riding and b == svc.driving


func solid(x: float, y: float) -> bool:
	if cells != null and cells.solid(floori(x), floori(y)):
		return true
	if walls != null:
		for box: Rect2 in walls.boxes:
			if box.has_point(Vector2(x, y)):
				return true
	return false


## wk 05 GA-21 (d): Rivet's rig (it carries SEATED for later views), held gun and reload magazine
## hide while he sits in a car; the car card is his read. Before: his figure stood in the middle of
## the car's roof.
static func show_rivet(rigs: CharacterRigs, r: Fighter) -> void:
	var seated: bool = r.get_meta(SEATED, false)
	var rig: CutRig = rigs.rig_for(r.id)
	if rig != null:
		rig.visible = not seated
		rig.set_meta(SEATED, seated)  # n45: GhostFormView shows him again each frame, but not then
	var layer: Node = rigs.get_parent()
	if layer != null:
		for n: Node in layer.get_children():  # the held gun and the reload magazine follow his rig
			if n is CanvasItem and n.get("rivet_id") == r.id:
				(n as CanvasItem).visible = not seated


## For 06 ("1: drive"): the car Rivet at `at` could get into now (the nearest not wrecked within
## VehicleService.ENTER_R), or null; null too when the seat is off (nobody gets in).
static func near_car(svc: VehicleService, at: Vector2) -> VehicleBody:
	if svc == null or not on() or svc.driving != null:
		return null
	var best: VehicleBody = null
	for b: VehicleBody in svc.cars:
		var d: float = b.pos.distance_to(at)
		if b.state != VehicleBody.State.WRECK and d < VehicleService.ENTER_R:
			if best == null or d < best.pos.distance_to(at):
				best = b
	return best


## For 06 ("get out" with ArenaCarCombat.burning(car.id)): the car Rivet sits in, or null.
static func in_car(svc: VehicleService) -> VehicleBody:
	return svc.driving if svc != null else null
