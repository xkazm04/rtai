extends Node
## n45 draw-order (dev, headless): where VehicleFront's box misses somebody. Every car art at every
## 22.5 degrees, a man on every 10 cm in front of it: a third of him under the card's own pixels
## and the car still over the people is a miss; a car dropped under the people for a man it does
## not cover so far is needless. The rule as it is, and one that follows the car's own outline
## (NEAR_M in front of it, SIDE_M beside it). A line for every car.
## Usage: node tools/dev/run.mjs project/dev/draw_order/order_holes.tscn

const KNOWN_FLAGS: PackedStringArray = []
const STEP_M: float = 0.1
const HALF_X: int = 36
const FAR_Y: int = 48
const HEADINGS: int = 16
const NEAR_M: float = 1.25
const SIDE_M: float = 0.3
const COUNTED: PackedStringArray = ["covered", "missed", "needless", "missed_new", "needless_new"]

var _seen: OrderCards = OrderCards.new()


func _ready() -> void:
	var cards: VehicleCards = VehicleCards.new()
	add_child(cards)
	for art: int in VehicleCards.ROWS:
		var n: PackedInt32Array = [0, 0, 0, 0, 0]
		for turn: int in HEADINGS:
			var head: Vector2 = Vector2.from_angle(TAU * turn / HEADINGS)
			cards.begin(VehicleCards.atlas())
			cards.put(art, Vector2.ZERO, head, Color.WHITE)
			_seen.bind(cards)
			_count(DoctorThing.car("car", art, Vector2.ZERO, head), n)
		var line: Dictionary = {"car": DoctorThing.BUILDS[art]}
		for i: int in COUNTED.size():
			line[COUNTED[i]] = n[i]
		Log.info("holes", JSON.stringify(line, "", false))
	get_tree().quit(0 if _seen.ready() else 1)


func _count(car: DoctorThing, n: PackedInt32Array) -> void:
	for y: int in range(1, FAR_Y):
		for x: int in range(-HALF_X, HALF_X + 1):
			var p: DoctorThing = DoctorThing.person("man", "man", Vector2(x, y) * STEP_M)
			if p.pos.y <= OrderTally.edges(car, p.pos.x).y:
				continue
			var covered: bool = _seen.share(0, OrderTally.box_of(p)) >= OrderTally.THIRD
			var front: VehicleFront = VehicleFront.new()
			front.add(p.pos)
			var now: bool = front.blocks(Vector2.ZERO)
			var then: bool = follows(car, p.pos)
			n[0] += int(covered)
			n[1] += int(covered and not now)
			n[2] += int(now and not covered)
			n[3] += int(covered and not then)
			n[4] += int(then and not covered)


## The rule that knows the car: `d` (m from its middle) no further than NEAR_M in front of its
## outline there (a man is SIDE_M wide to each side), no further than SIDE_M beside it.
static func follows(car: DoctorThing, d: Vector2) -> bool:
	var across: float = absf(car.head.x) * car.half.x + absf(car.head.y) * car.half.y + SIDE_M
	if d.y <= 0.0 or absf(d.x) >= across:
		return false
	var edge: float = OrderTally.edges(car, d.x).y
	edge = maxf(edge, OrderTally.edges(car, d.x - SIDE_M).y)
	edge = maxf(edge, OrderTally.edges(car, d.x + SIDE_M).y)
	return d.y < edge + NEAR_M
