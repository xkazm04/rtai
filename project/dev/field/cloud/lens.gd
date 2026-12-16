class_name CloudLens03
extends Camera3D
## Home composition is fixed to the painted horizon. Instead of cutaways,
## each cast follows the moving combatants into contact and settles back.

var calm: bool = false


func pose(d: CloudBattle03, party: Array[CloudFighter03], enemy: CloudManta03) -> void:
	var t: float = d.tick * SimClock.TICK_DT
	var a: float = d.age
	var active: bool = d.stage == d.Stage.CAST and not calm
	var offset := Vector3.ZERO
	var aim := Vector3(0, 1.53, -3)
	var push: float = 0.
	var roll: float = .006 * sin(t * .71) if not calm else 0.
	if active:
		var weight: float = smoothstep(0, 26, a) * (1. - smoothstep(d.duration - 32, d.duration, a))
		var at: Vector3 = (
			enemy.position if d.actor == d.FOE else party[d.actor].chest.global_position
		)
		var point: Vector3 = (
			party[d.victim].chest.global_position if d.actor == d.FOE else enemy.position
		)
		var glance: float = smoothstep(-32, -7, a - d.contact)
		var solo: bool = d.kind == d.Action.COVER or (d.actor == 1 and d.kind == d.Action.LINK)
		var follow: float = 0. if solo else .437 * glance
		aim = aim.lerp(at.lerp(point, follow), .51 * weight)
		push = weight * (.63 + .52 * glance)
		if d.actor == 1 or (d.actor == d.FOE and d.kind != d.Action.DIVE):
			push *= .636
			aim.x -= .341 * weight
		offset = Vector3(sin(PI * a / d.duration) * .97, .41 * glance - .234, -.84) * push
		roll += (-.031 if d.actor == d.FOE else .036) * weight
	elif d.stage == d.Stage.END and d.finisher == &"win" and not calm:
		var lift: float = smoothstep(0, 104, d.age)
		aim += Vector3(.037, .767, -.263) * lift
		offset = Vector3(-.386, .126, -.745) * lift
		roll -= .024 * lift
	elif not calm:
		offset = Vector3(0, .039 * sin(t * .88), .098 * cos(t * .913))
	position = Vector3(0, 2.24, 8.) + offset
	look_at(aim)
	rotation.z += roll
	var aspect: float = get_viewport().get_visible_rect().size.aspect()
	fov = rad_to_deg(2. * atan(tan(deg_to_rad(20. - 2.17 * push)) * maxf(1., 1.58 / aspect)))
	_recoil(d, a, active)


func _recoil(d: CloudBattle03, a: float, active: bool) -> void:
	var bump: float = 1. - smoothstep(1, 13, a - d.contact)
	if active and PlayerSettings.shared().hit_reaction and a >= d.contact:
		h_offset = sin(a * 2.7) * bump * .048
		v_offset = cos(a * 1.7) * bump * .061
	else:
		h_offset = 0.
		v_offset = 0.
