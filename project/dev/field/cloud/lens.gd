class_name CloudLens03
extends Camera3D
## Home composition is fixed to the painted horizon. Instead of cutaways,
## each cast follows the moving combatants into contact and settles back.

var calm: bool = false
var _offset: Vector3
var _aim: Vector3
var _push: float
var _widen: float = 1.
var _settle: float


func pose(d: CloudBattle03, party: Array[CloudFighter03], enemy: CloudManta03) -> void:
	var t: float = d.tick * SimClock.TICK_DT
	var active: bool = d.stage == d.Stage.CAST and not calm
	_offset = Vector3.ZERO
	_aim = Vector3(0, 1.53, -3)
	_push = 0.
	var roll: float = .006 * sin(t * .71) if not calm else 0.
	if active:
		roll += _follow(d, party, enemy)
	elif d.stage == d.Stage.END and d.finisher == &"win" and not calm:
		var lift: float = smoothstep(0, 115, d.age)
		_aim += (Vector3(.052, .798, -.517) if d.healed else Vector3(.582, -.438, -.174)) * lift
		_offset += (Vector3(-.972, .114, -.303) if d.healed else Vector3(1.338, .837, -.582)) * lift
		roll -= .024 * lift
	elif not calm:
		_offset = Vector3(0, .039 * sin(t * .88), .098 * cos(t * .913))
	position = Vector3(0, 2.24, 8.) + _offset
	look_at(_aim)
	rotation.z += roll
	var aspect: float = get_viewport().get_visible_rect().size.aspect()
	fov = rad_to_deg(2. * atan(tan(deg_to_rad(20. - 2.17 * _push)) * maxf(1., 1.58 / aspect)))
	if active:
		_frame(d, party, enemy)
	else:
		_widen = 1.
		_settle = 0.
	_recoil(d, d.age, active)


## Fit the actor and Daystar above the lower cards. Solve for a safe field
## of view before applying any impact offset. Smooth over motion of the body.
func _frame(d: CloudBattle03, party: Array[CloudFighter03], enemy: CloudManta03) -> void:
	var height: float = get_viewport().get_visible_rect().size.y
	var heel: Vector3 = CloudFighter03.HOME[0] + Vector3(0, 0, .634)
	var bottom: float = unproject_position(heel).y / height
	var top: float = unproject_position(enemy.prow.global_position).y / height
	for bot: CloudFighter03 in party:
		top = minf(top, unproject_position(bot.head.global_position).y / height)
	var tangent: float = tan(deg_to_rad(fov * .5))
	var room: float = maxf(1., (bottom - top) / .594)
	var wt: float = smoothstep(0, 14, d.age) * (1. - smoothstep(d.duration - 18, d.duration, d.age))
	_widen = lerpf(_widen, lerpf(1., minf(1.307, room), wt), .327)
	fov = rad_to_deg(2. * atan(tangent * _widen))
	var desired: float = atan((bottom - .5) * 2. * tangent) - atan(.594 * tangent * _widen)
	_settle = lerpf(_settle, maxf(0., desired) * wt, .491)
	rotation.x -= _settle


func _follow(d: CloudBattle03, party: Array[CloudFighter03], enemy: CloudManta03) -> float:
	var a: float = CloudStunt03.beat(d) + d.contact
	var weight: float = smoothstep(0, 26, a) * (1. - smoothstep(d.duration - 32, d.duration, a))
	var at: Vector3 = enemy.position if d.actor == d.FOE else party[d.actor].chest.global_position
	var point: Vector3 = (
		party[d.victim].chest.global_position if d.actor == d.FOE else enemy.position
	)
	var glance: float = smoothstep(-32, -7, a - d.contact)
	var solo: bool = d.kind == d.Action.COVER or (d.actor == 1 and d.kind == d.Action.LINK)
	var follow: float = 0. if solo else .437 * glance
	_aim = _aim.lerp(at.lerp(point, follow), .51 * weight)
	_push = weight * (.63 + .52 * glance)
	if d.actor == 1 or (d.actor == d.FOE and d.kind != d.Action.DIVE):
		_push *= .636
		_aim.x -= .201 * weight
	_offset = Vector3(sin(PI * a / d.duration) * .97, .41 * glance - .234, -.84) * _push
	var view: float = weight * smoothstep(-48, -14, a - d.contact)
	if d.actor == 0 and d.kind != d.Action.COVER:
		_aim = Vector3(0, 1.53, -3).lerp(
			at.lerp(enemy.prow.global_position, .415) + Vector3(-.257, -.215, 0), weight
		)
		_offset = Vector3(1.013, -.421, .067) * weight
		_push = weight * .945
	elif d.actor == d.FOE:
		_offset += _span(d, view)
		_aim.x -= .207 * weight
		if d.victim == 1 and d.kind != d.Action.TIDE:
			_aim.x -= 1.401 * weight * (1. - .874 * glance)
		_aim.y -= .284 * weight
		_push *= .742
	elif d.actor == 1:
		_aim += Vector3(.837, -.173, 0) * weight
		_offset += Vector3(-.397, .036, .535) * view
	elif d.kind == d.Action.LINK or d.kind == d.Action.SCRAP:
		_offset += Vector3(1.47, .84, -1.381) * view
		_aim.x -= .314 * view
	if d.actor == 2:
		_aim.y -= .418 * weight
		_offset.z += .931 * weight
	return (-.031 if d.actor == d.FOE else .036) * weight


func _span(d: CloudBattle03, weight: float) -> Vector3:
	if d.kind == d.Action.TIDE:
		return Vector3(-.978, .71, .286) * weight
	if d.victim == 2:
		return Vector3(-2.499, 1.176, .214) * weight
	if d.victim == 1:
		return Vector3(-.536, .725, .341) * weight
	return Vector3(1.478, .295, .513) * weight


func _recoil(d: CloudBattle03, a: float, active: bool) -> void:
	var bump: float = 1. - smoothstep(1, 13, a - d.contact)
	if active and PlayerSettings.shared().hit_reaction and a >= d.contact:
		h_offset = sin(a * 2.7) * bump * .048
		v_offset = cos(a * 1.7) * bump * .061
	else:
		h_offset = 0.
		v_offset = 0.
