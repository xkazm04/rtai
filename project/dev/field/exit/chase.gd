class_name ExitChase04
extends RefCounted
## Trade a little speed for yaw in a drift. Release with charge for a short dash.

const PACKETS := 24
const TIME := 82 * 60
const LOST := 116.
const TAIL := 25.
const DT := 1. / 60.
const RAIL := 6.14

var freight := ExitFreight04.new()
var drivers := preload("res://dev/field/exit/drivers.gd").new(freight)
var tick: int = 0
var s: float = 0.
var x: float = -.85
var speed: float = 34.6
var slide: float = 0.
var steer: float = 0.
var bend: float = 0.
var truck: float = 21.
var route: int = 0
var bridge: StringName = &""
var collected: int = 0
var charge: float = 0.
var drifting: bool = false
var dash: int = 0
var impact: int = 0
var caught: int = 0
var burst: int = 0
var struck: int = 0
var braking: bool = false
var last_packet: float = 0.
var airborne: int = 0
var lift: float = 0.
var pitch: float = 0.
var landing: int = 0
var jumps: int = 0
var dodged: int = 0
var boosts: int = 0
var knocked: int = -1
var knock_side: float = 0.


func advance(command: Vector3) -> StringName:
	tick += 1
	impact = maxi(0, impact - 1)
	caught = maxi(0, caught - 1)
	burst = maxi(0, burst - 1)
	dash = maxi(0, dash - 1)
	bend = ExitRoad04.bend(s, route)
	_engine(command)
	_steering(command.x)
	var previous: float = s
	s += speed * DT
	_divide(previous)
	truck = drivers.next_distance(truck, s, DT)
	_interactions()
	_ballistic()
	if s >= ExitRoad04.FINISH:
		return &"win" if collected >= PACKETS or truck - s <= TAIL else &"loss"
	if tick >= TIME or (truck - s > LOST and collected < PACKETS):
		return &"loss"
	return &""


func pilot() -> Vector3:
	return drivers.pilot(self)


func truck_x() -> float:
	return drivers.truck_lane(truck)


func _engine(command: Vector3) -> void:
	var held: bool = command.z > .1 and speed > 22.
	if held:
		var skill: float = absf(bend) + minf(.35, absf(slide) / 18.)
		charge = clampf(charge + (skill * 1.35 - .19) * DT, 0., 1.)
	elif drifting:
		if charge > .27:
			_boost(22 + roundi(charge * 62.))
		charge = 0.
	drifting = held
	braking = command.y < -.2
	var target: float = 26. + 13. * command.y
	if drifting:
		target -= 3.
	if dash > 0 and not braking:
		target = 44.
	speed = move_toward(speed, target, DT * (21. if braking or dash > 0 else 8.6))


func _steering(axis: float) -> void:
	steer = move_toward(steer, axis, .158)
	var pull: float = bend * 3.45 * pow(speed / 40., 2.)
	var sideways: float = steer * (12.7 if drifting else 10.9) - pull
	if airborne > 0:
		sideways *= .84
	slide = move_toward(slide, sideways, (44. if drifting else 67.) * DT)
	x += slide * DT
	var boundary: float = RAIL
	if route:
		boundary = minf(boundary, 8. - 13.52 / ExitRoad04.width(s))
	if absf(x) >= boundary:
		x = signf(x) * (boundary - .02)
		if impact == 0:
			_crash(6.6)
		slide = -signf(x) * 3.2


func _divide(previous: float) -> void:
	if previous < ExitRoad04.FORK and s >= ExitRoad04.FORK:
		route = 1 if x >= 0. else -1
		bridge = &"sidings" if route == 1 else &"overpass"
		x = clampf(x * 2. - route * ExitRoad04.EDGE, -4.5, 4.5)
	if previous < ExitRoad04.JOIN and s >= ExitRoad04.JOIN:
		x = x * .5 + route * ExitRoad04.EDGE * .5
		route = 0


func _interactions() -> void:
	while freight.next < freight.items.size():
		var d: ExitFreight04.Drop = freight.items[freight.next]
		if s + 1. < d.s:
			break
		freight.next += 1
		if route != d.side:
			continue
		var distance: float = absf(d.x - x)
		match d.kind:
			ExitFreight04.Kind.BLOCK:
				if distance < 3.3 and lift < 1.46:
					_scatter(d, 15.)
				else:
					dodged += 1
			ExitFreight04.Kind.TUG:
				if distance < 3.12:
					_scatter(d, 16.)
				else:
					dodged += 1
			ExitFreight04.Kind.RAMP:
				if distance < 2.37:
					airborne = 58
					jumps += 1
					_boost(91)
			ExitFreight04.Kind.PAD:
				if distance < 2.6:
					_boost(84)
			ExitFreight04.Kind.PARCEL:
				if distance < 2.05:
					collected += 1
					caught = 32
					last_packet = d.x - x
					speed = minf(speed + 2.4, 44.)


func _scatter(drop: ExitFreight04.Drop, penalty: float) -> void:
	knocked = freight.next - 1
	knock_side = 1. if drop.x >= x else -1.
	_crash(penalty)


func _boost(length_ticks: int) -> void:
	boosts += 1
	dash = maxi(dash, length_ticks)
	burst = 28


func _crash(amount: float) -> void:
	impact = 34
	dash = 0
	charge = 0.
	speed = maxf(14., speed - amount)
	struck += 1


func _ballistic() -> void:
	landing = maxi(0, landing - 1)
	lift = 0.
	pitch = 0.
	if airborne > 0:
		airborne -= 1
		var u: float = 1. - airborne / 58.
		lift = (.64 + 9.2 * u) * (1. - u)
		pitch = .138 - .282 * u
		if airborne == 0:
			landing = 15
		return
	for i: int in range(freight.next, freight.items.size()):
		var d: ExitFreight04.Drop = freight.items[i]
		var ahead: float = d.s - s
		if ahead > 9.:
			break
		if d.kind == ExitFreight04.Kind.RAMP and d.side == route and absf(d.x - x) < 2.37:
			var rise: float = 1. - smoothstep(1., 9., ahead)
			lift = .64 * rise
			pitch = .126 * minf(1., rise * 3.)
