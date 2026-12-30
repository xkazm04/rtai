class_name DoctorWalls
extends RefCounted
## What is solid under the picture: the city's building cells and a stage's walls and crates.

const STEP_M: float = 0.1
const MOST_M: float = 3.0
## A box up to this many times a car's half diagonal round the car is the car's own cover.
const COVER_K: float = 2.6

var city: CitySystem = null
var _boxes: Array[Rect2] = []


## The stage's boxes this tick, without those that are its cars' own cover.
func read(stage: ArenaStage, cars: Array[DoctorThing]) -> void:
	_boxes.clear()
	if stage.walls == null:
		return
	for box: Rect2 in stage.walls.boxes:
		var own: bool = false
		for c: DoctorThing in cars:
			own = own or (box.has_point(c.pos) and box.size.length() < c.half.length() * COVER_K)
		if not own:
			_boxes.append(box)


## How deep (m) `at` is in one of them, 0 outside.
func depth(at: Vector2) -> float:
	var deep: float = _in_cells(at) if city != null else 0.0
	for box: Rect2 in _boxes:
		if box.has_point(at):
			var d: Vector2 = (at - box.position).min(box.end - at)
			deep = maxf(deep, minf(d.x, d.y))
	return deep


func _in_cells(at: Vector2) -> float:
	if city.sim.cell_at(at.x, at.y) != SimConst.C_BUILD:
		return 0.0
	var best: float = MOST_M
	for dir: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
		for k: int in range(1, roundi(MOST_M / STEP_M)):
			var p: Vector2 = at + dir * k * STEP_M
			if city.sim.cell_at(p.x, p.y) != SimConst.C_BUILD:
				best = minf(best, k * STEP_M)
				break
	return best
