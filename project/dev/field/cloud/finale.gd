class_name CloudFinale03
extends RefCounted
## A rescue syncs three antennae. Breaking the armor instead releases a
## chain of sparks along the departing collectors before the dive to sea.


static func play(
	fx: CloudStreak03, d: CloudBattle03, crew: Array[CloudFighter03], enemy: CloudManta03
) -> void:
	if d.finisher == &"loss":
		return
	var eye: Vector3 = enemy.prow.to_global(Vector3(0, 0, .53))
	var fade: float = 1. - smoothstep(42, 82, d.age)
	if d.healed:
		for i: int in 3:
			var p: Vector3 = crew[i].hands[1].to_global(Vector3.DOWN * CloudLimbs03.REACH[i])
			var tint: Color = [fx.BLUE, fx.MINT, fx.AMBER][i]
			fx.beam(p, eye, .097 * fade, tint)
			fx.star(p, .222 * fade, tint)
			fx.burst(eye, (d.age - i * 9.) / 47., tint, 2.96)
		var pulse: float = smoothstep(13, 73, d.age)
		fx.ring(eye, fx.basis_view.z, 4.7 * pulse, .053 * fade, fx.MINT)
	else:
		for j: int in 8:
			var part: MeshInstance3D = enemy.wing[j * 3]
			fx.burst(part.global_position, (d.age - j * 5.) / 29., fx.AMBER, 1.346)
		fx.burst(eye, d.age / 39., fx.RED, 3.825)
	if d.age > 25 and not PlayerSettings.shared().reduced_motion:
		_streamers(fx, d.age - 25)


static func _streamers(fx: CloudStreak03, age: int) -> void:
	for i: int in 37:
		var start: float = float((i * 3) % 29)
		var u: float = clampf((age - start) / 62., 0., 1.)
		if u <= 0. or u >= 1.:
			continue
		var aim := Vector3(sin(i * 1.633), 1.2 + .49 * cos(i * 2.813), .67 * cos(i * .879))
		var p := Vector3(-2.861, .16, -4.854) + aim * (6.317 * u) - Vector3.UP * (7.27 * u * u)
		if p.y < 0.:
			continue
		var spin: float = u * 20. + i * 2.941
		var trail: Vector3 = fx.basis_view.x * sin(spin) + fx.basis_view.y * cos(spin)
		var tint: Color = [fx.MINT, fx.AMBER, fx.BLUE, fx.SUN][i % 4]
		fx.stroke(p, p + trail * .123, .024 * (1. - smoothstep(.734, 1., u)), tint, .94)
