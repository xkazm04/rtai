class_name ExitChase04
extends RefCounted
## Pursuit rules. The same 60 Hz steering, grip and contacts apply to either driver.

const PACKETS := 24
const TIME := 82 * 60
const LOST := 116.
const TAIL := 0.
const CHARGE_FLOOR := .28
const DT := 1. / 60.
const RAIL := 6.14

var grip := ExitGrip04.new()
var contacts := preload("res://dev/field/exit/intercept.gd").new()
var freight := ExitFreight04.new()
var drivers := preload("res://dev/field/exit/drivers.gd").new(freight)
var rivals := preload("res://dev/field/exit/field.gd").new()
var crowd := preload("res://dev/field/exit/crowd.gd").new()
var tick: int = 0
var s: float = 0.
var x: float = -.85
var speed: float:
	get:
		return grip.speed
var slide: float:
	get:
		return grip.slide
var steer: float:
	get:
		return grip.steering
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
var scuffs: int = 0
var smashed: int = 0
var style: int = 0
var slides: int = 0
var contact_side: float = 0.
var severity: float = .0
var contact: StringName = &""
var skim: int = 0
var passes: int = 0


func advance(command: Vector3, horn: bool = false) -> StringName:
	tick += 1
	impact = maxi(0, impact - 1)
	caught = maxi(0, caught - 1)
	burst = maxi(0, burst - 1)
	dash = maxi(0, dash - 1)
	bend = ExitRoad04.bend(s, route)
	skim = maxi(0, skim - 1)
	rivals.pack.begin(self)
	_drive(command)
	var previous: float = s
	s += speed * DT * maxf(.942, cos(grip.slip))
	_divide(previous)
	contacts.rails(self)
	rivals.step(self)
	truck = maxf(rivals.pink, rivals.cyan)
	crowd.step(self, horn)
	if s >= ExitRoad04.FINISH:
		return &"win" if collected >= PACKETS or truck - s <= TAIL else &"loss"
	if tick >= TIME or (truck - s > LOST and collected < PACKETS):
		return &"loss"
	return &""


## Collect pickups after every driver moved. Resolve a jump or landing before
## the final body projection, so the recorded positions match the visible rig.
func track_contacts() -> void:
	contacts.check(self)
	_ballistic()
	contacts.rails(self)


func pilot() -> Vector3:
	return drivers.pilot(self)


func truck_x() -> float:
	return rivals.lane(0 if rivals.pink > rivals.cyan else 1)


func charged() -> bool:
	return charge >= CHARGE_FLOOR


func _drive(command: Vector3) -> void:
	braking = command.y < -.2
	var can_slide: bool = speed > ExitGrip04.MIN_DRIFT_SPEED and airborne == 0
	var held: bool = command.z > .1 and can_slide
	if not held and drifting:
		# A jump or low speed can break a slide without the driver lifting the lever.
		if charged() and can_slide and not braking:
			slides += 1
			boost(24 + roundi(charge * 62.))
		charge = 0.
	drifting = held
	grip.advance(command, bend, airborne > 0, dash > 0 and not braking)
	if held:
		var gain: float = .84 * absf(bend) + .98 * grip.scrub - .21
		charge = clampf(charge + gain * DT, .0, 1.)
		if grip.scrub > .275:
			style += 1
	# Local lane coordinates widen and narrow with the physical split deck.
	var scale: float = ExitRoad04.EDGE / ExitRoad04.width(s) if route else 1.
	x += slide * scale * DT


func _divide(previous: float) -> void:
	if previous < ExitRoad04.FORK and s >= ExitRoad04.FORK:
		route = 1 if x >= 0. else -1
		bridge = &"sidings" if route == 1 else &"overpass"
		x = x * 2. - route * ExitRoad04.EDGE
	if previous < ExitRoad04.JOIN and s >= ExitRoad04.JOIN:
		x = x * .5 + route * ExitRoad04.EDGE * .5
		route = 0


func boost(length_ticks: int) -> void:
	boosts += 1
	dash = maxi(dash, length_ticks)
	burst = 28


func crash(type: StringName, away: float, loss: float, push: float) -> void:
	impact = 34
	contact = type
	contact_side = -away
	severity = clampf(loss / 15., .22, 1.)
	dash = 0
	charge = 0.
	grip.strike(away, loss, push)
	struck += 1
	if type == &"tug":
		smashed += 1
	elif type == &"rail":
		scuffs += 1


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
