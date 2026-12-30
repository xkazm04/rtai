class_name VehiclePursuitDrive
extends RefCounted
## Night n39 (sim, under CarsN39.on()): the stick of one hunting cruiser, by its job in the pack.
## The TAIL follows the trail Rivet drove and, inside RAM_M, comes up beside his rear quarter and
## turns in on it (the PIT: VehicleTwist spins a car struck there); under PIT_FROM m/s it shunts
## the quarter instead. The FLANK passes him on the open side, pulls in BOX_M ahead of his nose
## and slows (the box). Either rounds a slow car's flank and stops across its nose (the pin),
## and stops pushing once it stands jammed against his stopped car. Each eases off after a hit,
## follows the trail (VehiclePursuitTrail), keeps its closing speed to what the gap allows and
## steers round traffic (VehiclePursuitAvoid). No trig in the state, no draws: a replay
## reproduces it. It leaves the trail only for a car it can see on its own street.

enum Role { TAIL, FLANK }

const RAM_M: float = 14.0
const FLANK_M: float = 34.0
const PIN_MPS: float = 5.0
const PIN_SIDE_M: float = 2.9
const HOLD_M: float = 6.0
const JAM_MPS: float = 1.2
const JAM_TICKS: int = 50
## The closing speed a cruiser allows itself: CLOSE_MPS at the bumper, CLOSE_PER_M more per m.
const CLOSE_MPS: float = 7.0
const CLOSE_PER_M: float = 0.35
const TOUCH_M: float = 5.0
## Its own top speed while hunting: CRUISE_MPS, or CATCH_MPS over his when that is more.
const CRUISE_MPS: float = 22.0
const CATCH_MPS: float = 8.0
const BACKOFF_TICKS: int = 80
const REACH_M: float = 5.0
const ALIGN_COS: float = 0.7
## The PIT: from PIT_FROM m/s the tail takes the slot PIT_BACK_M behind his centre and
## PIT_SIDE_M out, and once in it (SLOT_M along) turns in for PIT_TICKS.
const PIT_FROM: float = 10.0
const PIT_BACK_M: float = 2.0
const PIT_SIDE_M: float = 2.3
const SLOT_M: float = 1.5
const PIT_TICKS: int = 26
const PIT_EASE: int = 45  ## after a PIT it drops back this long even from a car it has stopped
## The box: the flank passes PASS_SIDE_M out, pulls in BOX_M ahead and drives BOX_SLOW slower.
const PASS_SIDE_M: float = 3.0
const BOX_M: float = 8.0
const BOX_SLOW: float = 3.5

var throttle: float = 0.0
var steer: float = 0.0
var handbrake: bool = false
var wants: Vector2 = Vector2.RIGHT  ## n45: the way to what it steers at (unit), not state
## PIT strikes begun and boxes held (ticks), for the evidence.
var pits: int = 0
var box_ticks: int = 0
var _pilot: VehicleAutopilot = VehicleAutopilot.new()
var _backoff: Dictionary[int, int] = {}
var _pit_until: Dictionary[int, int] = {}
var _jam: Dictionary[int, int] = {}
var _entry: float = 99.0
var _hold: bool = false
var _want: float = -1.0


## Fills throttle, steer and handbrake for cruiser `b` hunting `p`. `still`: ticks `p` has stood.
func stick(
	pu: VehiclePursuit, b: VehicleBody, p: VehicleBody, role: Role, svc: VehicleService
) -> void:
	_hold = false
	_entry = 99.0
	_want = -1.0
	_pilot.reach_m = REACH_M
	var tick: int = pu.tick
	var aim: Vector2 = _aim(pu, b, p, role, svc)
	wants = b.pos.direction_to(aim)
	var s: Vector2 = _pilot.steer_throttle(b, aim - b.pos, _entry)
	steer = s.x
	throttle = s.y
	handbrake = false
	var vf: float = b.vel.dot(b.head)
	if _want >= 0.0:  # a slot beside or ahead of him: hold a speed, not a distance
		throttle = clampf((_want - vf) * 0.5, -1.0, 1.0)
	var gap: float = b.pos.distance_to(p.pos)
	var jammed: bool = pu.still > 30 and gap < HOLD_M and b.speed() < JAM_MPS
	_jam[b.id] = _jam.get(b.id, 0) + 1 if jammed else 0
	if _hold or _jam[b.id] >= JAM_TICKS:  # across his nose, or it cannot get there: stop pushing
		throttle = 0.0
		handbrake = true
		return
	if b.speed() - p.speed() > CLOSE_MPS + gap * CLOSE_PER_M:
		throttle = -1.0  # closing too fast for the gap (he braked, he spun): never a T-bone
		return
	if tick < _pit_until.get(b.id, 0):
		throttle = 1.0  # turning in on his tail
		return
	if absf(steer) > 0.9 and vf > 15.0:
		throttle = -0.4  # a corner on the trail: slow for it
	if vf > maxf(CRUISE_MPS, p.speed() + CATCH_MPS):
		throttle = minf(throttle, 0.0)  # no faster than it needs to catch him (traffic is ahead)
	var shunt: bool = role == Role.TAIL and p.speed() >= PIN_MPS and p.speed() < PIT_FROM
	if shunt and gap < TOUCH_M and tick >= _backoff.get(b.id, 0):
		_backoff[b.id] = tick + BACKOFF_TICKS  # it hit him: drop back before the next one
	var since_pit: int = tick - _pit_until.get(b.id, -PIT_EASE)
	if tick < _backoff.get(b.id, 0) and (p.speed() >= PIN_MPS or since_pit < PIT_EASE):
		throttle = minf(throttle, -0.3)
	throttle = VehiclePursuitGap.ease(b, pu, svc, throttle)  # d40: not into another cruiser
	var around: Vector2 = VehiclePursuitAvoid.around(b, svc, Vector2(steer, throttle))
	steer = around.x
	throttle = around.y


func forget(id: int) -> void:
	@warning_ignore("return_value_discarded")
	_backoff.erase(id)
	@warning_ignore("return_value_discarded")
	_pit_until.erase(id)
	@warning_ignore("return_value_discarded")
	_jam.erase(id)


## Where cruiser `b` steers. Sets _entry (the speed to arrive with), _want (a speed to hold) and
## _hold.
func _aim(
	pu: VehiclePursuit, b: VehicleBody, p: VehicleBody, role: Role, svc: VehicleService
) -> Vector2:
	var to: Vector2 = p.pos - b.pos
	var d: float = to.length()
	var near: float = maxf(FLANK_M if role == Role.FLANK else RAM_M, pu.head_in.reach(b.id))
	var pitting: bool = pu.tick < _pit_until.get(b.id, 0)
	var head_in: Vector3 = pu.head_in.aim(b)  # d40: on its way in from a side street
	if head_in.z >= 0.0:
		_entry = head_in.z
		return Vector2(head_in.x, head_in.y)
	var since_pit: int = pu.tick - _pit_until.get(b.id, -PIT_EASE)
	var easing: bool = (
		pu.tick < _backoff.get(b.id, 0) and (p.speed() >= PIN_MPS or since_pit < PIT_EASE)
	)
	# it leaves the trail only for a car it can see on its own street (never through a block)
	var same_street: bool = p.speed() < PIN_MPS or b.head.dot(p.head) > ALIGN_COS
	var open: bool = d <= near and same_street and VehiclePursuitSense.open_to(svc, b.pos, p.pos)
	if not pitting and (not open or easing):
		var next: Vector4 = VehiclePursuitTrail.next(pu, b, p, svc)
		_entry = next.z
		_pilot.reach_m = next.w
		return Vector2(next.x, next.y)
	pu.cursor[b.id] = pu.trail_end()
	var right: Vector2 = Vector2(-p.head.y, p.head.x)
	if p.speed() < PIN_MPS:
		return _pin(b, p, to, right)
	if role == Role.FLANK:
		return _box(b, p, right, svc)
	if p.speed() >= PIT_FROM:
		return _pit(pu.tick, b, p, right, svc)
	var side: float = 1.0 if p.head.cross(-to) >= 0.0 else -1.0
	var lead: float = d / maxf(b.speed(), 8.0)
	return p.pos + p.vel * lead - p.head * 1.6 + right * side * 0.9


## The pin: round his flank first, then across his nose, arriving stopped.
func _pin(b: VehicleBody, p: VehicleBody, to: Vector2, right: Vector2) -> Vector2:
	var side: float = 1.0 if p.head.cross(-to) >= 0.0 else -1.0
	if -to.dot(p.head) < 1.0:
		_entry = 6.0
		return p.pos + p.head * 3.0 + right * side * PIN_SIDE_M
	var nose: Vector2 = p.pos + p.head * 4.6
	_entry = 0.0
	_pilot.reach_m = 1.0
	_hold = absf(to.dot(right)) < 1.2 or nose.distance_to(b.pos) < 1.8 or -to.dot(p.head) > 7.0
	return nose


## The PIT: the slot beside his rear quarter at his speed, then the wheel into his tail.
func _pit(
	tick: int, b: VehicleBody, p: VehicleBody, right: Vector2, svc: VehicleService
) -> Vector2:
	var rel: Vector2 = b.pos - p.pos
	var across: float = rel.dot(right)
	var side: float = _side(p, right, across, svc)
	var along: float = rel.dot(p.head) + PIT_BACK_M
	if tick < _pit_until.get(b.id, 0):
		return p.pos - p.head * 1.5 + p.vel * 0.12  # turning in on the tail
	if absf(along) < SLOT_M and across * side > 1.5 and across * side < 3.2:
		_pit_until[b.id] = tick + PIT_TICKS
		_backoff[b.id] = tick + PIT_TICKS + BACKOFF_TICKS
		pits += 1
		return p.pos - p.head * 1.5 + p.vel * 0.12
	_want = p.speed() + clampf(-along * 1.2, -5.0, 6.0)
	return p.pos - p.head * PIT_BACK_M + right * side * PIT_SIDE_M + p.vel * 0.5


## The box: past him PASS_SIDE_M out, then in front of his nose and slower than he is.
func _box(b: VehicleBody, p: VehicleBody, right: Vector2, svc: VehicleService) -> Vector2:
	var rel: Vector2 = b.pos - p.pos
	var ahead: float = rel.dot(p.head)
	var across: float = rel.dot(right)
	var side: float = VehiclePursuitBox.side(svc, p, _side(p, right, across, svc))
	if ahead > BOX_M - 3.0 and absf(across) < 2.0:
		box_ticks += 1
		_want = maxf(p.speed() - BOX_SLOW, 3.0)  # in front of him: slow the pair down
		return p.pos + p.head * (BOX_M + 6.0)
	if side == 0.0 and ahead < 0.0:  # n40: no open lane to pass him in: shadow him on his line
		_want = p.speed() + clampf((-VehiclePursuitBox.SHADOW_M - ahead) * 0.5, -4.0, 4.0)
		return p.pos - p.head * VehiclePursuitBox.SHADOW_M
	_want = p.speed() + clampf((BOX_M - ahead) * 0.9, -4.0, 7.0)
	var out: float = PASS_SIDE_M if ahead < BOX_M - 2.5 else 0.0
	return p.pos + p.head * (ahead + 7.0) + right * side * out + p.vel * 0.3


## The side of `p` a cruiser works: the one it is on, else the one with no wall beside him.
func _side(p: VehicleBody, right: Vector2, across: float, svc: VehicleService) -> float:
	if absf(across) > 0.8:
		return signf(across)
	var left: Vector2 = p.pos - right * 4.0 + p.head * 4.0
	return 1.0 if svc.world.solid(left.x, left.y) else -1.0
