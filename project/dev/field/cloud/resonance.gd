class_name CloudResonance03
extends RefCounted
## Each operator reaches their own emitter. The cut follows the same socket
## until contact, then jumps to the physical ejecta, never an empty hit point.


static func cast(
	fx: CloudStreak03, d: CloudBattle03, bot: CloudFighter03, manta: CloudManta03
) -> void:
	var t: float = CloudStunt03.beat(d)
	var pin: Vector3 = manta.collectors.outlet(bot.id)
	var loose: MeshInstance3D = manta.collectors.drops[bot.id]
	var spark: Vector3 = loose.global_position if loose.visible else pin
	var power: float = smoothstep(-43, -14, t) * (1. - smoothstep(5, 32, t))
	match bot.id:
		0:
			_hook(fx, bot.palm, spark, t, power)
		1:
			_mirror(fx, bot.shade.global_position, spark, t, power)
		2:
			_mill(fx, bot.wheel, spark, t, power)
	if t >= 0.:
		fx.burst(spark, t / 27., fx.RED, 2.127)
		fx.burst(pin, (t - 5.) / 31., fx.AMBER, 1.636)
		if t < 26.:
			var drop: Vector3 = loose.global_position
			fx.stroke(drop, pin, .099 * (1. - t / 26.), fx.SUN, 0.)


static func _hook(fx: CloudStreak03, p: Vector3, q: Vector3, t: float, power: float) -> void:
	if power <= 0. or t <= -27.:
		return
	var forward: Vector3 = p.direction_to(q)
	var b := Basis(Quaternion(Vector3.BACK, forward))
	var tip: Vector3 = p.lerp(q, smoothstep(-27, 0, t))
	var spread: float = .62 * (1. - smoothstep(-14, 2, t)) + .04
	var hand: float = power * (.219 + .052 * sin(t * .372))
	fx.ring(p, b.z, hand, .067 * power, fx.BLUE)
	for side: float in [-1., 1.]:
		var hook: Vector3 = tip + b.x * side * spread
		var mid: Vector3 = p.lerp(hook, .63) - Vector3.UP * spread * .667
		fx.stroke(p, mid, .059 * power, fx.BLUE)
		fx.stroke(mid, hook, .059 * power, fx.BLUE)
		fx.stroke(hook, hook + b.z * .24 - b.x * .21 * side, .092 * power, fx.SUN, .12)
		fx.star(hook, .189 * power, fx.SUN)


static func _mirror(fx: CloudStreak03, p: Vector3, q: Vector3, t: float, power: float) -> void:
	if power <= 0.:
		return
	var from: Vector3 = p + Vector3(1.47, 6.17, -2.14)
	var u: float = smoothstep(-29, -4, t)
	var arc: float = power * (1. - smoothstep(-1, 17, t))
	fx.stroke(p, from, .257 * arc, fx.SUN, .42)
	fx.star(p, .786 * power, fx.MINT)
	var axis: Vector3 = p.direction_to(q)
	fx.ring(p, axis, .657, .081 * power, fx.AMBER)
	fx.beam(p, p.lerp(q, smoothstep(-14, 0, t)), .237 * arc, fx.SUN)
	if u > 0.:
		for i: int in 6:
			var flow: float = fposmod(i * .163 + t * .024, 1.)
			var pos: Vector3 = p.lerp(q, u * (1. - flow) if t >= 0 else u * flow)
			fx.ring(pos, axis, .137 + .319 * flow, .03 * power, fx.MINT)


static func _mill(
	fx: CloudStreak03, wheel: MeshInstance3D, q: Vector3, t: float, power: float
) -> void:
	if power <= 0.:
		return
	var p: Vector3 = wheel.global_position
	var axis: Basis = wheel.global_basis.orthonormalized()
	var radius: float = .63 + .327 * power
	fx.ring(p, axis.x, radius, .126 * power, fx.AMBER)
	fx.ring(p, axis.x, .653, .062 * power, fx.SUN)
	for i: int in 12:
		var phi: float = i * TAU / 12. + t * .436
		var a: Vector3 = axis.y * cos(phi) + axis.z * sin(phi)
		var tooth: Vector3 = p + a * radius
		var dir: Vector3 = a * .351 - axis.x.cross(a) * .194
		fx.stroke(tooth, tooth + dir, .102 * power, fx.SUN, .023)
	var angle: Vector3 = p.direction_to(q)
	var tip: Vector3 = p.lerp(q, smoothstep(-13, 0, t))
	fx.stroke(p, tip, .217 * power, fx.AMBER, .443)
	fx.ring(tip, angle, .416, .083 * power, fx.SUN)


static func relay(
	fx: CloudStreak03, d: CloudBattle03, hero: CloudFighter03, enemy: CloudManta03
) -> void:
	if d.salvage.ruined():
		return
	var off: float = d.age - d.contact
	var at: Vector3 = enemy.collectors.outlet(d.actor)
	var tone: Color = [fx.BLUE, fx.MINT, fx.AMBER][d.actor]
	var glow: float = smoothstep(-33, -9, off) * (1. - smoothstep(12, 37, off))
	if glow > .0:
		fx.star(at, glow * .319, tone)
	if off < 0.:
		return
	var origin: Vector3 = enemy.prow.global_position
	if hero.id == 1:
		origin = hero.shade.global_position
	var travel: float = smoothstep(0, 9, off)
	var tip: Vector3 = origin.lerp(at, travel)
	var wave: float = sin(PI * clampf(off / 34., 0., 1.))
	if wave > .0:
		fx.stroke(origin, tip, .064 * wave, tone, .62)
		fx.ring(at, fx.basis_view.z, .836 * travel + .371 * wave, .049 * wave, tone)
		fx.star(at, 1.311 * wave, tone)
