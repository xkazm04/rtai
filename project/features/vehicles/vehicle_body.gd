class_name VehicleBody
extends RefCounted
## One driveable car (the player's, a parked one or a wreck): the arcade top-down handling step.
## The velocity is split into forward and lateral parts along the heading; throttle, brake,
## reverse and rolling drag act on the forward part, a friction-limited grip bleeds the lateral
## part, and above drift_at of lateral slip (or with the handbrake held) the grip drops to the
## slide grip, so the car drifts. The heading turns at a speed-shaped steer rate. Fixed tick
## only, and + - * / sqrt only (no trig in the state), so a replay reproduces it exactly.

enum State { INTACT, D1, D2, HIJACKED, WRECK }

## The full parked card footprint, in metres, also bounds the door approach.
const PARKED_HALF: Vector2 = Vector2(3.2, 1.6)

## The shared handling constants (steer_full_v, steer_high_fade, handbrake_yaw, handbrake_decel,
## grip_yaw, restore: the slip-restoring yaw, so a slide ends off the handbrake) are a data preset
## since w07 VC-10 (VehicleTuning; `shipped` = the old constants). Drift leaves at DRIFT_EXIT x
## drift_at (hysteresis: no flicker at the threshold).
const DRIFT_EXIT: float = 0.6
## Impact spin (rad/s): kicked by an off-centre hit (VehicleDamage.collide), capped, and bled by
## the tyres at SPIN_DAMP rad/s2 so a shunt turns the car and the grip catches it.
const SPIN_MAX: float = 4.0
const SPIN_DAMP: float = 5.0
const GYRATION_SQ: float = 2.2
## Steering slew (steering-feel shaping): the wheel turns in over profile.steer_in_s and comes back
## (a release, or the first half of a counter-steer) STEER_RELEASE times faster, so a digital key
## does not snap to full lock and letting go settles the nose quickly.
const STEER_RELEASE: float = 2.0

var id: int = 0
var profile: VehicleProfile = null
var art: int = 0
var pos: Vector2 = Vector2.ZERO
## Unit heading (nose direction); the art's +x.
var head: Vector2 = Vector2.RIGHT
var vel: Vector2 = Vector2.ZERO
var hp_lost: float = 0.0
var state: State = State.INTACT
var soul_hijacked: bool = false
## Seconds since the car became a wreck.
var wreck_t: float = 0.0
## w07 VC-04: seconds a fight car has burned on its fuse (-1: not burning); view only, set by car
## combat from its hashed fuse state.
var fire_t: float = -1.0
## w07 VC-07: Rivet sits in this car on a combat stage (ArenaCars skips it when pushing bodies).
var seated: bool = false
## Last step's lateral slip (m/s) and whether the car was sliding (traces, skid FX).
var slip: float = 0.0
var sliding: bool = false
var spin: float = 0.0
## The shaped steer actually applied (-1..1), slewed toward the input each tick.
var wheel: float = 0.0
## Braking or on the handbrake while moving (view only: the n39 brake lamps; not hashed).
var braking: bool = false
## The speed (m/s) the hull dragged along a wall at this tick, 0 when clear, and where (view
## only: the n39 scrape sparks; not hashed).
var scrape: float = 0.0
var scrape_at: Vector2 = Vector2.ZERO


func _init(p_id: int, p_profile: VehicleProfile, p_pos: Vector2, p_head: Vector2) -> void:
	id = p_id
	profile = p_profile
	pos = p_pos
	head = p_head.normalized() if p_head.length_squared() > 1e-9 else Vector2.RIGHT


## One tick. throttle and steer in -1..1 (steer > 0 turns clockwise on screen, y down).
func step(dt: float, throttle: float, steer: float, handbrake: bool) -> void:
	if state == State.WRECK:
		throttle = 0.0
		steer = 0.0
		handbrake = true
	steer = _slew(steer, dt)
	var right: Vector2 = Vector2(-head.y, head.x)
	var vf: float = vel.dot(head)
	braking = state != State.WRECK and vf > 0.5 and (handbrake or throttle < 0.0)
	scrape = 0.0
	var vl: float = vel.dot(right)
	vf = _longitudinal(vf, throttle, handbrake, dt)
	slip = vl
	var exit_at: float = profile.drift_at * (DRIFT_EXIT if sliding else 1.0)
	sliding = handbrake or absf(vl) > exit_at
	var tu: VehicleTuning = VehicleTuning.active()
	var g: float = profile.slide_grip if sliding else profile.grip
	if handbrake:
		g = minf(g, profile.grip * profile.handbrake_grip)
	elif sliding:
		g += tu.slide_visc * absf(vl)
	else:
		g *= tu.corner_grip
	var bleed: float = minf(absf(vl), g * dt)
	vl -= bleed if vl > 0.0 else -bleed
	vel = head * vf + right * vl
	_turn(vf, steer, handbrake, throttle, dt)
	if not handbrake and absf(vf) > 1.0:
		var rs: float = tu.restore_slide if sliding and tu.restore_slide >= 0.0 else tu.restore
		_rotate(clampf(rs * vl / vf, -rs, rs) * dt)
	if spin != 0.0:
		_rotate(spin * dt)
		spin = _toward(spin, 0.0, SPIN_DAMP * dt)
	pos += vel * dt


## Moves the wheel toward the input: turn-in at 1 / steer_in_s per second, release faster.
func _slew(target: float, dt: float) -> float:
	if profile.steer_in_s <= 0.0:
		wheel = target
		return wheel
	var rate: float = dt / profile.steer_in_s
	if absf(target) < absf(wheel) or target * wheel < 0.0:
		rate *= STEER_RELEASE
	wheel = _toward(wheel, target, rate)
	return wheel


## A yaw kick from an impulse dv (m/s along -n for this body) hitting `lever` m ahead of centre.
func kick(lever: float, n: Vector2, dv: float) -> void:
	var r: Vector2 = head * lever
	var j: Vector2 = -n * dv
	spin = clampf(spin + (r.x * j.y - r.y * j.x) / GYRATION_SQ, -SPIN_MAX, SPIN_MAX)


## The hull dragged along a wall at `at` this tick (view only).
func mark_scrape(at: Vector2) -> void:
	scrape = vel.length()
	scrape_at = at


func speed() -> float:
	return vel.length()


## The slip angle in degrees (0 = rolling straight; traces only, never fed back).
func slip_angle_deg() -> float:
	var vf: float = absf(vel.dot(head))
	return rad_to_deg(atan2(absf(slip), vf)) if vf + absf(slip) > 0.3 else 0.0


func _longitudinal(vf: float, throttle: float, handbrake: bool, dt: float) -> float:
	var p: VehicleProfile = profile
	if handbrake:
		vf = _toward(vf, 0.0, VehicleTuning.active().handbrake_decel * dt)
	if throttle > 0.0:
		if vf < 0.0:
			return minf(0.0, vf + p.brake * throttle * dt)
		return minf(p.vmax, vf + p.accel * throttle * (1.0 - 0.5 * maxf(vf, 0.0) / p.vmax) * dt)
	if throttle < 0.0:
		if vf > 0.0:
			return maxf(0.0, vf + p.brake * throttle * dt)
		return maxf(-p.reverse_max, vf + p.accel * 0.6 * throttle * dt)
	return _toward(vf, 0.0, p.drag * dt)


## Rotates the heading by the tick's yaw (sin of the step angle, then renormalised).
func _turn(vf: float, steer: float, handbrake: bool, throttle: float, dt: float) -> void:
	var tu: VehicleTuning = VehicleTuning.active()
	var a: float = absf(vf)
	# n39 hb_spin: the handbrake's yaw follows the whole speed, so the tail keeps swinging when
	# the car is already sideways (vf near 0), and never flips sign mid-swing
	var spin_on: bool = handbrake and tu.hb_spin
	var turn_v: float = vel.length() if spin_on else a
	var shape: float = minf(1.0, turn_v / tu.steer_full_v)
	var high: float = maxf(0.0, turn_v / profile.vmax - 0.6) / 0.4
	shape *= 1.0 - tu.steer_high_fade * minf(1.0, high)
	var yaw: float = steer * profile.steer_rate * shape * (tu.handbrake_yaw if handbrake else 1.0)
	if not handbrake and a > 1.0:
		# grip-limited yaw: v * yaw stays under grip_yaw * grip, so a full-lock turn at speed
		# carves a wide arc instead of spinning; the handbrake is the way to rotate hard
		# (n39 power_yaw: a little more at full throttle, past what the tyres hold)
		var cap: float = tu.grip_yaw * profile.grip / a
		if throttle > 0.9:
			cap *= tu.power_yaw
		elif throttle < -0.5 and vf > 0.0:
			cap *= tu.brake_yaw  # n39: braking puts the weight on the nose (turn-in bites)
		yaw = clampf(yaw, -cap, cap)
	if vf < 0.0 and not spin_on:
		yaw = -yaw
	_rotate(yaw * dt)


## Rotates the heading by s (the sine of the step angle), renormalised.
func _rotate(s: float) -> void:
	if absf(s) < 1e-12:
		return
	var c: float = sqrt(maxf(0.0, 1.0 - s * s))
	head = Vector2(head.x * c - head.y * s, head.x * s + head.y * c)
	head /= head.length()


static func _toward(v: float, target: float, step_by: float) -> float:
	if v > target:
		return maxf(target, v - step_by)
	return minf(target, v + step_by)
