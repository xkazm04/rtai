class_name DoctorThing
extends RefCounted
## One car or person as the picture shows it this tick, whichever part of the game drew it.

const CAR: StringName = &"car"
const PERSON: StringName = &"person"
## Half length and half width (m) of each traffic art id's drawn body, measured on
## art/p70/traffic_cards.png (side view for the length, nose view for the width), less the outline.
const HALVES: Array[Vector2] = [
	Vector2(2.35, 1.15),
	Vector2(1.9, 0.92),
	Vector2(2.35, 1.15),
	Vector2(2.3, 1.2),
	Vector2(2.78, 1.2),
	Vector2(2.48, 1.15),
	Vector2(2.78, 1.33),
	Vector2(2.38, 1.17),
	Vector2(2.43, 1.05),
	Vector2(1.0, 0.42),
]
const BUILDS: PackedStringArray = [
	"sedan",
	"small car",
	"sedan",
	"taxi",
	"van",
	"pickup",
	"ambulance",
	"grey sedan",
	"cruiser",
	"bike"
]

var kind: StringName = PERSON
## Stable while it is the same body ("traffic 12", "kerb 1042.0,880.5", "crowd 40", "foe 3").
var id: String = ""
## In words, for the report.
var who: String = ""
var pos: Vector2 = Vector2.ZERO
var head: Vector2 = Vector2.RIGHT
## A car's half length and half width (m).
var half: Vector2 = Vector2.ZERO
var alive: bool = true
## The picture's cell and limbs as one number; 0 = nobody could read it.
var pose: int = 0
## Thrown, rolling, striking, seated: his feet owe the ground nothing.
var busy: bool = false
## Comes and goes by itself (through a door, a corpse that decays).
var fades: bool = false
## A car drawn over the people (else under them).
var over_people: bool = false
## Drawn parts that have to hang together (1 = one drawing) and the air (px) between them.
var parts: int = 1
var gap_px: float = 0.0
## Never moves: parked at the kerb by the city's map.
var fixed: bool = false


static func car(p_id: String, art: int, at: Vector2, facing: Vector2) -> DoctorThing:
	var t: DoctorThing = DoctorThing.new()
	t.kind = CAR
	t.id = p_id
	t.pos = at
	t.head = facing.normalized()
	t.half = HALVES[clampi(art, 0, HALVES.size() - 1)]
	t.who = "%s (%s)" % [BUILDS[clampi(art, 0, BUILDS.size() - 1)], p_id]
	return t


static func person(p_id: String, p_who: String, at: Vector2) -> DoctorThing:
	var t: DoctorThing = DoctorThing.new()
	t.id = p_id
	t.who = "%s (%s)" % [p_who, p_id] if p_who != p_id else p_id
	t.pos = at
	return t


## The car's outline on the ground, `by` metres smaller all round.
func hull(by: float = 0.0) -> PackedVector2Array:
	var f: Vector2 = head * (half.x - by)
	var s: Vector2 = head.orthogonal() * (half.y - by)
	return PackedVector2Array([pos + f + s, pos + f - s, pos - f - s, pos - f + s])


## How deep (m) ground point `p` is inside the car; negative outside.
func depth_of(p: Vector2) -> float:
	var d: Vector2 = p - pos
	return minf(half.x - absf(d.dot(head)), half.y - absf(d.dot(head.orthogonal())))


## The share of the smaller of the two cars that the other covers (0 to 1).
static func shared(a: DoctorThing, b: DoctorThing) -> float:
	if a.pos.distance_to(b.pos) > a.half.length() + b.half.length():
		return 0.0
	var area: float = 0.0
	for part: PackedVector2Array in Geometry2D.intersect_polygons(a.hull(), b.hull()):
		area += absf(area_of(part))
	return area / (4.0 * minf(a.half.x * a.half.y, b.half.x * b.half.y))


static func area_of(points: PackedVector2Array) -> float:
	var sum: float = 0.0
	for i: int in points.size():
		sum += points[i].cross(points[(i + 1) % points.size()])
	return sum * 0.5
