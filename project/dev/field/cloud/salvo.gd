class_name CloudSalvo03
extends RefCounted
## The first round owns the damage event. Following rounds share the original
## command's feedback clock, with no secondary hit or additional timing test.


static func draw(fx: CloudStreak03, d: CloudBattle03, bot: CloudFighter03, target: Vector3) -> void:
	var t: int = d.age - d.contact
	var gun: CloudRifle03 = bot.rifle
	var linked: bool = d.kind == d.Action.LINK
	var tone: Color = fx.BLUE if linked else fx.AMBER
	var p: Vector3 = bot.palm
	var axis: Vector3 = gun.global_basis.z.normalized()
	if linked and t < 0:
		var w: float = smoothstep(-36, -12, t)
		fx.star(p, w * .296, tone)
		fx.ring(p, axis, .426 - .298 * w, .053 * w, tone)
		return
	for round_at: int in CloudRifle03.ROUNDS:
		var age: int = t - round_at
		if age < 0 or age > 19:
			continue
		var hit: Vector3 = target + fx.basis_view.x * .19 * sin(round_at * .77)
		if age < 7:
			var w: float = 1. - smoothstep(1, 7, age)
			_flame(fx, p, axis, tone, w)
			var a: Vector3 = p.lerp(hit, smoothstep(1, 6, age))
			fx.stroke(a, hit, .095 * w, tone, .529)
			fx.stroke(a, hit, .037 * w, fx.SUN, .37)
			if linked:
				fx.ring(a, axis, .26 + .076 * age, .065 * w, tone)
		fx.burst(hit, age / 19., tone, 1.25 if round_at == 0 else .736)


static func _flame(fx: CloudStreak03, p: Vector3, axis: Vector3, tone: Color, w: float) -> void:
	var tip: Vector3 = p + axis * .227
	fx.stroke(p, tip, .106 * w, fx.SUN, 1.93)
	fx.stroke(tip, tip + axis * .62 * w, .298 * w, tone, .0)
	fx.stroke(tip, tip + axis * .51 * w, .175 * w, fx.SUN, .0)
	for i: int in 7:
		var rot: float = TAU * i / 7. + .117 * fx.clock
		var r: Vector3 = fx.basis_view.x * cos(rot) + fx.basis_view.y * sin(rot)
		var spike: Vector3 = (r * .331 + axis * .113) * w * (1. + .53 * float(i % 2))
		fx.stroke(tip, tip + spike, .084 * w, tone, .0)
