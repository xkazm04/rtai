class_name MailFlight
extends RefCounted
## One fixed host tick. The pilot and human both fly with the same acceleration,
## ring-crossing tests, brake assist and recovery rules.

const CRUISE := 34.9
const BURN := 51.
const GLIDE := 24.6
const RATE := Vector2(22.8, 20.4)
const MAX_HULL := 4
const DEADLINE := 85 * 60
const PERFECT := .425
const IGNITION := .003
const DRAIN := .004

var parcel := MailParcel.new()
var roll := MailRoll.new()
var tick: int
var p := MailChart.SPAWN
var velocity: Vector2
var speed := CRUISE
var bank: Vector2
var index: int
var hull := MAX_HULL
var energy := .7
var boost: bool
var throttle_held: bool
var brake: bool
var heat: int
var chain: int
var top_chain: int
var hits: int
var express: int
var bullseyes: int
var repaired: int
var missed: int
var streak: int
var invulnerable: int
var hurt: int
var flash: int
var grade: StringName
var score: int
var burned: int
var slowed: int
var outcome: StringName = &""


func advance(c: MailControls) -> void:
	tick += 1
	invulnerable = maxi(0, invulnerable - 1)
	hurt = maxi(0, hurt - 1)
	flash = maxi(0, flash - 1)
	heat = maxi(0, heat - 1)
	if roll.advance(c, index, energy, bank.x):
		energy -= roll.COST
	_throttle(c)
	var origin := p
	_motion(c)
	_lane()
	if p.z <= MailChart.STOPS[index].z:
		_cross(origin)
	if hull <= 0 or tick >= DEADLINE:
		outcome = &"loss"


func next_speed(current: float, burn: bool, delay: int) -> float:
	var target := BURN if burn else CRUISE
	if brake or hurt > delay:
		target = GLIDE
	return move_toward(current, target, .61 if brake else .424)


func _throttle(c: MailControls) -> void:
	brake = c.brake
	throttle_held = c.boost
	boost = not brake and (heat > 0 or (throttle_held and energy > IGNITION))
	if brake:
		slowed += 1
	elif boost:
		burned += 1
		if heat == 0:
			energy = maxf(0., energy - DRAIN)
	elif not throttle_held:
		energy = minf(1., energy + .00058)
	speed = next_speed(speed, boost, 0)


func _motion(c: MailControls) -> void:
	var requested := c.steer * RATE
	var left := p.z - MailChart.STOPS[index].z
	if brake and left < 37.:
		var delta := MailChart.offset(index, p)
		var gain := (1. - smoothstep(10., 24., delta.length())) * (1. - smoothstep(20., 37., left))
		var help := (delta * 1.65).limit_length(15.)
		requested = requested.lerp(help, gain * .71)
	if parcel.aboard:
		var cap := parcel.lift(index, p) * RATE.y
		requested.y = minf(requested.y, cap)
		velocity.y = minf(velocity.y, cap)
	var accel := 1.96 if brake else 1.53
	velocity = velocity.move_toward(requested, accel)
	bank = bank.lerp(velocity / RATE, .117)
	p += Vector3(velocity.x, velocity.y, -speed) / 60.


func _lane() -> void:
	var limits := MailChart.rails(index, p)
	var safe := MailChart.xy(p).clamp(limits.position, limits.end)
	var aligned := Vector3(safe.x, safe.y, p.z)
	if not p.is_equal_approx(aligned):
		var n := MailChart.xy(aligned - p).normalized()
		p = aligned
		velocity = velocity.slide(n) + n * 7.
		_damage(&"edge")


func _damage(reason: StringName) -> void:
	parcel.spill(tick)
	chain = 0
	streak = 0
	heat = 0
	if not invulnerable:
		hull -= 1
		hurt = 24
		invulnerable = 76
		grade = reason
		flash = 54


func _cross(origin: Vector3) -> void:
	# The gate can land between ticks. Test the crossing, including at the
	# thin boundary where a gold gate is nearer but the larger ring is valid.
	var u := inverse_lerp(origin.z, p.z, MailChart.STOPS[index].z)
	var at := origin.lerp(p, u)
	var gold := MailChart.near(index, at)
	var error := MailChart.offset(index, at).length() / MailChart.aperture(index, at)
	var clean := error <= PERFECT or (gold and error <= 1.)
	if roll.crossing(index, clean):
		score += roll.BONUS
		energy = minf(1., energy + roll.REFILL)
	if error <= 1.:
		_stamp(gold, error)
		score += parcel.arrive(tick, roll.gate == index, roll.won)
		if MailChart.below(index, at):
			parcel.pick(tick)
	else:
		missed += 1
		_damage(&"miss")
	index += 1
	if index == MailChart.STOPS.size():
		outcome = &"win" if error <= 1. else &"loss"


func _stamp(gold: bool, error: float) -> void:
	hits += 1
	chain += 1
	top_chain = maxi(chain, top_chain)
	flash = 54
	grade = &"hit"
	var clean := error <= PERFECT
	if gold:
		express += 1
		heat = 83
		grade = &"gold"
	if clean:
		bullseyes += 1
		if not gold:
			grade = &"center"
	energy = minf(1., energy + (.54 if gold else (.257 if clean else .117)))
	score += 100 + mini(125, chain * 5) + (250 if gold else 0) + (75 if clean else 0)
	streak = streak + 1 if clean else 0
	if gold or streak >= 3:
		if hull < MAX_HULL:
			hull += 1
			repaired += 1
			grade = &"repair"
		streak = 0


func report() -> Dictionary:
	var summary: Dictionary = {
		"stamps": hits,
		"clean": bullseyes,
		"chain": top_chain,
		"gold": express,
		"missed": missed,
		"boost_ticks": burned,
		"brake_ticks": slowed,
		"repaired": repaired,
		"hull": hull,
		"score": score
	}
	if roll.attempts:
		summary["rolls"] = roll.attempts
		summary["perfect_rolls"] = roll.landed
	parcel.report(summary)
	return summary
