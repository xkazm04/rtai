class_name VehiclePursuitLead
extends RefCounted
## n45 (sim, --chase-bites-n45): a cruiser that is ahead of Rivet on his street stays there. It
## lets him come up, keeps his line with the lag of a driver who has to see him move, and slows
## the two of them down; the other one closes up behind instead of striking his tail. He sees
## both and has the answer: a late swerve past, a turn-off before it closes, or the brake. It is
## no faster than any cruiser is. Sums and products only: a replay reproduces it.

const FROM_M: float = 3.0
const TO_M: float = 45.0
const WIDE_M: float = 7.0
const ALIGNED: float = 0.7
const COME_MPS: float = 6.0  ## so much slower than he is while he is far behind
const HOLD_M: float = 14.0  ## with him this near the pair slows down, on this much brake
const SLOW_GAS: float = -0.22
## It gives way to his nose when he closes faster than CLOSE_MPS, and CLOSE_PER_M more a metre.
const CLOSE_MPS: float = 2.0
const CLOSE_PER_M: float = 0.6
const TOUCH_M: float = 5.0
const REACH_M: float = 11.0
const REACT: float = 0.08  ## the share of his sideways move it takes up in a tick
const TAIL_M: float = 7.0
const TAIL_FROM_M: float = 26.0

## Ticks a cruiser led him with him within HOLD_M (evidence).
var held: int = 0
var _line: Dictionary[int, float] = {}
var _leads: int = -1


## The stick in `d` for `b`; false: neither ahead of him nor behind one that is.
func steer(d: VehiclePursuitDrive, b: VehicleBody, p: VehicleBody, svc: VehicleService) -> bool:
	var rel: Vector2 = b.pos - p.pos
	var ahead: float = rel.dot(p.head)
	var right: Vector2 = Vector2(-p.head.y, p.head.x)
	var across: float = rel.dot(right)
	var with_him: bool = b.head.dot(p.head) > ALIGNED and absf(across) < WIDE_M
	if with_him and ahead > FROM_M and ahead < TO_M:
		_leads = b.id
		return _lead(d, b, p, Vector2(ahead, across), svc)
	if _leads == b.id:
		_leads = -1
	forget_line(b.id)
	var front: VehicleBody = VehiclePursuit.body(svc, _leads)
	if front == null or front.pos.distance_to(p.pos) > HOLD_M or not with_him:
		return false
	if ahead > -TAIL_M * 0.6 or ahead < -TAIL_FROM_M:
		return false
	_go(d, b, p.pos - p.head * 2.0, p.speed() + clampf((-ahead - TAIL_M) * 0.8, -4.0, 6.0))
	return true


func forget(id: int) -> void:
	forget_line(id)
	_leads = -1 if _leads == id else _leads


func forget_line(id: int) -> void:
	@warning_ignore("return_value_discarded")
	_line.erase(id)


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(held)
	out.put_32(_leads)
	for id: int in _line:
		out.put_double(_line[id])


## `rel`: metres ahead of him, and to his right.
func _lead(
	d: VehiclePursuitDrive, b: VehicleBody, p: VehicleBody, rel: Vector2, svc: VehicleService
) -> bool:
	var right: Vector2 = Vector2(-p.head.y, p.head.x)
	var line: float = _line.get(b.id, rel.y)
	_line[b.id] = lerpf(line, 0.0, REACT)
	var to: Vector2 = p.pos + p.head * (rel.x + REACH_M) + right * _line[b.id]
	_go(d, b, to, maxf(p.speed() - COME_MPS, 0.0))
	if rel.x < HOLD_M:
		held += 1
		var most: float = CLOSE_MPS + maxf(rel.x - TOUCH_M, 0.0) * CLOSE_PER_M
		var over: float = p.speed() - b.vel.dot(b.head) - most
		d.throttle = SLOW_GAS if over < 0.0 else minf(over * 0.5, 1.0)
	var stick: Vector2 = VehiclePursuitAvoid.around(b, svc, Vector2(d.steer, d.throttle))
	d.steer = stick.x
	d.throttle = stick.y
	return true


static func _go(d: VehiclePursuitDrive, b: VehicleBody, to: Vector2, mps: float) -> void:
	d.wants = b.pos.direction_to(to)
	d.steer = clampf(b.head.cross(d.wants) * 3.0, -1.0, 1.0)
	d.throttle = clampf((mps - b.vel.dot(b.head)) * 0.5, -1.0, 1.0)
	d.handbrake = false
