class_name RewireHand09
extends Node2D
## Five independently transformed faces plus the card in flight.
const STAGE = RewireClock09.Stage
const ORIGIN := Vector2(151, 696)
const ACTIVE := Vector2(650, 632)
const STACK := Vector2(1185, 714)
var faces: Array[RewireCard09] = []
var flight := RewireCard09.new()
var target := RewireGrid09.EMPTY
var focus: Vector2
var calm: bool
var raised: int
var flight_from: Vector2
var flight_zoom: float


func _ready() -> void:
	for i: int in 5:
		var obj := RewireCard09.new()
		add_child(obj)
		faces.append(obj)
	add_child(flight)
	flight.z_index = 22


func ray(point: Vector2) -> int:
	# Ask the raised card before cards tucked under either edge.
	if raised >= 0 and raised < faces.size() and _inside(raised, point):
		return raised
	for index: int in range(faces.size() - 1, -1, -1):
		if _inside(index, point):
			return index
	return -1


func _inside(index: int, point: Vector2) -> bool:
	var obj: RewireCard09 = faces[index]
	if not obj.visible or obj.scale.x < .3:
		return false
	var local: Vector2 = obj.transform.affine_inverse() * point
	return RewireCard09.RECT.has_point(local)


func update(d: RewireClock09) -> void:
	var draft: bool = d.stage in [STAGE.DRAFT, STAGE.TAKE]
	var decision: bool = d.stage in [STAGE.HAND, STAGE.DRAFT]
	var flying: bool = d.stage in [STAGE.PLAY, STAGE.TAKE]
	if flying and d.age == 0:
		flight_from = faces[d.slot].position
		flight_zoom = faces[d.slot].scale.x
		flight.show_face(d.card, d.preview(d.card), true, true, draft)
	raised = d.pick if decision else -1
	var hand: Array[int] = d.cards()
	for i: int in faces.size():
		var seen: bool = i < hand.size() and d.stage != STAGE.END
		seen = seen and not (d.stage == STAGE.TAKE and d.slot == i)
		var fresh: bool = not faces[i].visible or d.tick == 0
		faces[i].visible = seen
		if seen:
			_ink(i, d, draft)
			_place(i, d, draft, fresh)
	flight.visible = flying
	if flying:
		_flight(d, draft)


func _ink(index: int, d: RewireClock09, draft: bool) -> void:
	var card: int = d.cards()[index]
	var from: Vector2i = target if d.stage == STAGE.HAND and target != d.grid.EMPTY else d.grid.hero
	var legal: bool = draft or (d.COST[card] <= d.energy and d.grid.legal(card, from))
	var active: bool = index == raised
	faces[index].show_face(card, d.preview(card, false, from), legal, active, draft)
	faces[index].z_index = 10 if active else index


func _place(index: int, d: RewireClock09, draft: bool, fresh: bool) -> void:
	var obj: RewireCard09 = faces[index]
	var choose: bool = index == raised
	var side: float = index - (d.cards().size() - 1) * .5
	var hover: float = 0. if calm else sin(d.tick * .078) * 3.
	var x: float = 650 + side * (267 if draft else 169)
	if raised >= 0 and not draft and d.cards().size() == 5:
		x += 17. * signi(index - raised)
	x -= 10. if draft and side > 0. else 0.
	var y: float = 627. + side * side * 2.
	var rot: float = .091 * side
	var size: float = .79
	if choose:
		y = (557 if draft else 611) + hover + 4. * absf(side)
		size = 1.213 if draft else .927
		rot = .024 * side
		x += sin(d.error * 1.13) * 6. * minf(1., d.error * .071)
	elif draft:
		y = 584
		size = 1.109
		rot = .033 * side
	if d.stage == STAGE.PLAY:
		var near: float = 1. if side >= 0 else -1.
		x = 650. + near * (209. + 165. * floorf(absf(side + .2)))
		y = 633. + 4. * absf(side)
		size = .755
	var rate: float = 1. if fresh or calm else .286
	if d.stage in [STAGE.DRAW, STAGE.DRAFT] and not calm:
		var u: float = smoothstep(index * 3., index * 3. + 21., d.age)
		rot = lerpf(-1.06, rot, u)
		size = lerpf(.229, size, u)
		var start: Vector2 = STACK if draft else ORIGIN
		x = lerpf(start.x, x, u)
		y = lerpf(start.y, y, u) - 143. * sin(PI * u)
		rate = 1.
	obj.position = obj.position.lerp(Vector2(x, y), rate)
	obj.rotation = lerpf(obj.rotation, rot, rate)
	obj.scale = Vector2.ONE * lerpf(obj.scale.x, size, rate)
	if choose:
		focus = obj.position - Vector2(0, 116 * obj.scale.y)


func _flight(d: RewireClock09, draft: bool) -> void:
	if d.stage == STAGE.PLAY and d.precise and d.age < d.contact:
		flight.show_face(d.card, d.preview(d.card, true), true, true)
	var lift: float = smoothstep(0., 19., d.age)
	var from: int = 19 if draft else d.contact + 6
	var to: int = d.TRANSFER if draft else d.duration()
	var away: float = smoothstep(from, to, d.age)
	var center: Vector2 = ACTIVE + Vector2.UP * 17.
	var direction: Vector2 = ORIGIN if draft else STACK
	flight.position = flight_from.lerp(center, lift).lerp(direction, away)
	flight.position.y -= sin(away * PI) * 102.
	flight.rotation = away * (-.642 if draft else .631)
	flight.scale = Vector2.ONE * lerpf(lerpf(flight_zoom, .972, lift), .244, away)
	flight.modulate.a = 1. - smoothstep(.76, 1., away)
