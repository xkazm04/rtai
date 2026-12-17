class_name RelayCarrier02
extends Node3D
## The hit volume follows Flight. Secondary motion only moves the skinned
## assemblies. Shell, arms, crown and severed hardware share the same mounts.

var unit: RelayRoute02.Flight
var _head: MeshInstance3D
var _load: MeshInstance3D
var _plate: MeshInstance3D
var _yoke: MeshInstance3D
var _arms: Array[MeshInstance3D] = []
var _fans: Array[MeshInstance3D] = []
var _skin := RelayPaint02.enamel(true)
var _stock: RelayStock02
var _separated: int
var _broken: bool
var _hull := RelayFall02.new()
var _calm: bool
var _alarm: float
var _look: Vector2


func build(flight: RelayRoute02.Flight, parts: RelayStock02) -> void:
	unit = flight
	_stock = parts
	_load = RelayPaint02.mount(self, parts.loads[unit.kind], _skin)
	_yoke = RelayPaint02.mount(self, parts.yoke, _skin, Vector3.UP * .472)
	_head = RelayPaint02.mount(self, parts.heads[unit.kind], _skin, Vector3.UP * .789)
	if unit.kind == &"shield":
		_plate = RelayPaint02.mount(_load, parts.shield, _skin, Vector3.BACK * .528)
	for side: float in [-1., 1.]:
		var arm := RelayPaint02.mount(self, parts.clamp_arm, _skin, Vector3(side * .48, .234, .0))
		var fan := RelayPaint02.mount(self, parts.fan, _skin, Vector3(side * .823, .702, .0))
		var disc := RelayPaint02.mount(fan, parts.rotor, parts.prop, Vector3.UP * .041)
		disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_fans.append(fan)
		_arms.append(arm)
	visible = false


func animate(d: RelayRun02, debris: RelayScrap02, calm: bool) -> void:
	_calm = calm
	if _broken:
		_tumble(debris)
		return
	visible = not unit.passed and unit.position.z > -34.
	if not visible:
		return
	var frame := d.tick
	var f := unit.impact
	var pending := frame - f.tick < RelayCurrent02.CONTACT
	var wobble := Vector3.ZERO if pending else f.flinch(frame) * (.44 if calm else 1.)
	var swing := sin(frame * .091 + unit.serial * 1.33)
	var size := smoothstep(-34., -27., unit.position.z)
	var rise := 0.
	if unit.kind == &"relay":
		size *= 1.41
	elif unit.kind == &"boost" and not unit.layers and not pending:
		rise = 1. - unit.blink / 11.
		size *= 1. - rise * rise
		wobble *= .22
	var drift := clampf((unit.position.x - position.x) * 60., -5., 5.)
	position = unit.position + Vector3.UP * (rise * rise * 2.7)
	rotation = Vector3(.079, unit.facing, unit.facing * .109 + .072 * swing) + wobble
	scale = Vector3.ONE * maxf(.001, size)
	_track(d.eye, d.focus == unit)
	_act(frame, swing, wobble)
	if f.ordinal > _separated and frame - f.tick >= 3:
		_separated = f.ordinal
		_split(debris, drift)


func _track(eye: Vector3, alerted: bool) -> void:
	var aim := eye - (position + Vector3.UP * .789)
	var yaw := clampf(atan2(aim.x, aim.z) - unit.facing, -.52, .52)
	var pitch := clampf(atan2(-aim.y, maxf(.21, aim.z)), -.22, .45)
	_look = _look.lerp(Vector2(yaw, pitch), .193)
	_alarm = lerpf(_alarm, 1. if alerted else 0., .3)


func _act(frame: int, swing: float, kick: Vector3) -> void:
	var shock := absf(kick.x)
	var blink := unit.kind == &"post" and (frame + unit.serial * 57) % 161 > 154
	var light := .0 if frame - unit.impact.tick < RelayCurrent02.CONTACT else unit.blink / 10.
	_skin.set_shader_parameter(&"flash", pow(light, 2.8) * .268)
	_head.mesh = _stock.blink if blink else _stock.heads[unit.kind]
	var listen := .071 + .51 * _look.y + .041 * swing
	_head.rotation = Vector3(listen, _look.x, -.091 * swing) - kick * .56
	_head.position.y = .789 + _alarm * .067 - .17 * shock
	_load.rotation = Vector3(-.121, swing * .073, -.097 * swing) - kick * .34
	for i: int in 2:
		var s := -1. if i == 0 else 1.
		_fans[i].rotation = Vector3(0., frame * s * .411, .09 * s)
		var flap := .41 + swing * .245 * s + _alarm * (1.07 + .24 * s)
		if unit.kind == &"boost":
			flap = 1.8 + .44 * swing
		if unit.kind == &"shield" and unit.layers == 1:
			flap += .3
		_arms[i].rotation = Vector3(-.37, .1 * s, s * (flap + shock * 4.7))


func _split(debris: RelayScrap02, drift: float) -> void:
	var side := unit.impact.side
	if unit.kind == &"boost":
		_load.visible = false
		return
	if _plate and _plate.visible:
		var spin := Vector3(.97, side * .11, -.4) * 11.
		debris.toss(
			_plate.mesh, _plate.global_transform, Vector3(side * 5.3 + drift, -.42, .61), spin, .27
		)
		_plate.visible = false
	if unit.layers > 0:
		debris.shear(unit, _load.global_transform)
		return
	debris.tear(unit, _head.global_transform, _yoke.global_transform)
	for i: int in 2:
		var s := -1. if i == 0 else 1.
		var turn := Vector3(.51, .41 * s, .96 * s) * 11.
		var toss := Vector3(s * 4.67, .21 - s * side * 2.2, -.8)
		debris.toss(_fans[i].mesh, _fans[i].global_transform, toss, turn, .28)
		_fans[i].visible = false
	debris.scatter(unit, _load.global_transform)
	_rupture()


func _rupture() -> void:
	_broken = true
	_head.visible = false
	_yoke.visible = false
	_skin.set_shader_parameter(&"flash", .0)
	_load.mesh = _stock.hull
	_load.rotation = Vector3.ZERO
	var direction := signf(unit.position.x)
	var twist := -unit.impact.side
	var push := Vector3(1.9 * direction, -1.02, -1.68)
	var spin := Vector3(-3.17, -2.104 * twist, 6.404 * twist)
	var weight := .67 if _calm else 1.
	if unit.impact.amplified:
		weight *= 1.24
	_hull.toss(transform, push * weight, spin * weight, .294 * scale.x)


func _tumble(debris: RelayScrap02) -> void:
	_hull.step(debris.advance)
	visible = _hull.alive
	if not visible:
		return
	transform = _hull.pose.scaled_local(Vector3.ONE * _hull.scale)
	var age := _hull.age
	if _hull.bounced:
		_skin.set_shader_parameter(&"flash", .224)
	elif age >= 4 and _hull.sparks < 5:
		_skin.set_shader_parameter(&"flash", .0)
	for i: int in 2:
		var arm := _arms[i]
		if not arm.visible:
			continue
		var s := -1. if i == 0 else 1.
		var recoil := sin(age * .526) * (.21 if _calm else .77)
		arm.rotation.z = lerpf(arm.rotation.z, s * (1.42 + recoil * 1.6), .392)
		arm.rotation.x = lerpf(arm.rotation.x, recoil * s, .292)
		arm.position.y = lerpf(arm.position.y, .087, .4)
		var first := s == unit.impact.side
		if age == (9 if first else 18):
			var toss := _hull.velocity * .51 + Vector3(s * 2.77, 3.61, -s * 2.07)
			var turn := Vector3(.71, -.28 * s, .74 * s) * 11.
			debris.toss(arm.mesh, arm.global_transform, toss, turn, .174)
			arm.visible = false
