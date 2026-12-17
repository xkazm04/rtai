class_name DuelCamera3D
extends Camera3D

const RUSH_LEAD: int = 6

var rig: DuelRig3D
var back: Vector2 = Vector2.DOWN
var trauma: float = 0.0
var _yaw: float = 0
var _zoom: float = 0
var _wide: float = 0
var _lift: float = 0
var _lane: float = 0.
var _courier: float = 0.
var _end: float = 0
var _lift_frame: float = 0.
var _retreat: float = 0.
var _top: float = 0.
var _bottom: float = 0.
var _side: float = 0.
var _slope: float = 0.
var _aspect: float = 1.6


func face(d: DuelState3D) -> void:
	back = d.boss.direction_to(d.player)
	_yaw = atan2(back.x, back.y)
	trauma = 0.


func rise(tick: int) -> float:
	return smoothstep(DuelIntro3D.CUT - 5, DuelState3D.INTRO - 5, tick)


func animate(d: DuelState3D) -> void:
	var dir: Vector2 = d.boss.direction_to(d.player)
	_yaw = lerp_angle(_yaw, atan2(dir.x, dir.y), .145)
	back = Vector2(sin(_yaw), cos(_yaw))
	var side: Vector2 = Vector2(back.y, -back.x)
	_zoom = lerpf(_zoom, 1. - smoothstep(2., 11., _focus_range(d)), .18)
	_wide = lerpf(_wide, smoothstep(11., 20., d.distance()), .12)
	_end = minf(1., _end + .013) if d.ended() else 0.
	# Give the full-width arena breathing room after the reveal.
	var settle: float = smoothstep(d.INTRO, d.INTRO + 43, d.tick) * (1. - _zoom)
	_track(d)
	var eye: Vector2 = d.player + back * (5.24 + 2.76 * _zoom + 1.55 * _wide + .55 * settle)
	eye += side * (3.35 + .35 * _zoom - .4 * settle)
	eye += (side * 3.49 + back * 1.71) * _lane
	var aim: Vector2 = d.player.lerp(d.boss, .49) + side * .24
	var from: Vector3 = DuelKit3D.at(eye, 1.75 + 3.65 * _zoom + .99 * settle + .38 * _wide)
	var to: Vector3 = DuelKit3D.at(aim, 1.58 + .60 * _zoom)
	from.y += _lift * 2.45 + _lane * 2.18
	to.y -= _lift * .42
	if d.gear:
		from = _shoulder(d, from, to)
	_frame(d, from, to)
	_shake(d)


## Show the striking arm against clear ground. Ease back to the wider overhead
## view while the boss closes two blades over Rivet's feet.
func _shoulder(d: DuelState3D, eye: Vector3, aim: Vector3) -> Vector3:
	var t := smoothstep(d.INTRO - 6, d.INTRO + 38, d.tick)
	var swing: bool = d.gear.id == &"sword"
	var near := _zoom * (1. - .72 * _lift)
	var offset: Vector3 = eye - aim
	# Keep Rivet clear of the courier line when closing with a blade.
	var angle: float = (.635 - .185 * _lift - .314 * _courier) * _zoom if swing else .148
	offset = offset.rotated(Vector3.UP, angle * t)
	if swing:
		offset.x *= 1. - .35 * near * t
		offset.z *= 1. - .35 * near * t
		offset.y -= (.78 + 1.22 * near) * t
	else:
		offset -= DuelKit3D.at(back * .804, .513) * t
	return aim + offset


func _shake(d: DuelState3D) -> void:
	trauma *= .81
	if &"hurt" in d.cues or &"break" in d.cues or &"win" in d.cues:
		trauma = .18
	elif &"hit" in d.cues or &"counter" in d.cues:
		trauma = .044 + .071 * d.weight
		if d.gear and d.gear.id == &"machine_gun" and &"spray" in d.cues:
			trauma *= .33
	if trauma > 0. and SettingsStore.shared().b(&"reduced_motion"):
		trauma = 0.
	h_offset = trauma * sin(d.tick * 2.7)
	v_offset = trauma * cos(d.tick * 1.6)


## Ease into the overview before the tools have finished spreading. A run
## in depth needs an oblique sightline all the way through its third landing.
func _track(d: DuelState3D) -> void:
	var id: StringName = d.move.id
	var wide: bool = id in [&"sort", &"clamp", &"sweep", &"vent", &"shear"]
	var live: float = 0.
	if wide and not d.ended() and not d.broken:
		var age: int = -d.left - DuelThreat3D.last(id)
		live = smoothstep(0, 25, d.duration - d.left) * (1. - smoothstep(3, 26, age))
	_courier = lerpf(_courier, 1. if id == &"sort" and not d.ended() else 0., .135)
	var runway: float = live if id == &"sort" and d.pattern.column else 0.
	_lane = lerpf(_lane, runway, .18 if runway > _lane else .11)
	_lift = lerpf(_lift, live, .17 if live > _lift else .12)


## Look a few steps down the committed rush so the close framing arrives with the boss.
func _focus_range(d: DuelState3D) -> float:
	if d.move.id != &"rush" or d.left > RUSH_LEAD or d.left <= -d.RUSH_TICKS:
		return d.distance()
	return d.player.distance_to(d.rush_at(RUSH_LEAD - d.left))


func _frame(d: DuelState3D, eye: Vector3, aim: Vector3) -> void:
	fov = 48 + 6 * _zoom - 3 * _end + 4 * _lift + _lane * 2.51
	if d.recoil and not SettingsStore.shared().b(&"reduced_motion"):
		fov -= d.weight * smoothstep(0, 10, d.recoil) * 2.3
	if d.tick < d.INTRO - 5:
		# Orbit the midpoint. A straight line cuts too close to see either fighter.
		var orbit: float = rise(d.tick)
		var center: Vector2 = (d.player + d.boss) * .5
		var start: Vector3 = DuelKit3D.at(center * smoothstep(.5, 2., center.length()))
		var overhead: Vector3 = Vector3(0, 25 + 4 * _wide, .1)
		var offset: Vector3 = overhead.slerp(eye - aim, orbit)
		aim = start.lerp(aim, orbit)
		eye = aim + offset
		fov = lerpf(54, fov, orbit)
	position = eye
	look_at(aim, Vector3.UP)
	_compose(d)


## The shell, moving tools and Rivet define planes in camera space. Move
## parallel to the image first, only retreat if both edges need room. This
## leaves the orbit, facing and input axis untouched.
func _compose(d: DuelState3D) -> void:
	if not rig or d.tick < d.INTRO:
		return
	_slope = tan(deg_to_rad(fov * .5))
	var screen: Vector2 = get_viewport().get_visible_rect().size
	_aspect = screen.aspect()
	_top = 0.
	_bottom = INF
	_side = 0.
	_include(DuelKit3D.at(d.player), .1)
	_include(DuelKit3D.at(d.player, 2.26 + d.height()), .22)
	if not d.ended():
		_frame_rig(d)
	var withdraw: float = maxf(_side, (_top - _bottom) / (_slope * 1.5))
	# A narrow display needs more travel when Rivet runs across a locked row.
	var narrow: float = 1. - smoothstep(1.3, 1.59, _aspect)
	withdraw = clampf(withdraw, 0., 2.2 + 1.06 * _lane + 1.79 * narrow)
	var roof: float = maxf(0., _top - withdraw * _slope * .69)
	var raise: float = minf(roof, _bottom + withdraw * _slope * .81)
	raise = clampf(raise, -.25 - .4 * _lane, 1.14)
	var zoom: float = lerpf(_retreat, withdraw, .24 if withdraw > _retreat else .071)
	var pan: float = lerpf(_lift_frame, raise, .25 if raise > _lift_frame else .084)
	_retreat = move_toward(_retreat, zoom, .11)
	_lift_frame = move_toward(_lift_frame, pan, .079)
	position += basis.y * _lift_frame + basis.z * _retreat


func _frame_rig(d: DuelState3D) -> void:
	_include(rig.body.global_position, 1.28)
	for top: MeshInstance3D in rig.vents:
		if not top.top_level:
			_include(top.global_position, .81 if rig.rotors.is_empty() else 1.52)
	for tool: MeshInstance3D in rig.impacts:
		_include(tool.global_position, 1.17)
		if d.move.id == &"pulse":
			_include(tool.global_position + Vector3.UP * 1.67, .72)
	if d.broken:
		return
	if d.move.id == &"drop" and d.left > -19 and not rig.drones.is_empty():
		_include(rig.drones[0].global_position, .31)
	elif d.move.id == &"sort" and d.left >= -DuelPattern3D.INTERVAL * 2:
		var lock: int = DuelThreat3D.lock_time(d.move.id)
		var spread: float = 1. - smoothstep(lock + 8, lock + 31, d.left)
		for i: int in 3:
			var eta: int = d.left + i * DuelPattern3D.INTERVAL
			if eta >= -3:
				var lane: Vector2 = d.player.lerp(d.pattern.marks[i], spread)
				_include(DuelKit3D.at(lane, .34), .39)
		for drone: MeshInstance3D in rig.drones:
			if drone.visible:
				var gather: float = spread * smoothstep(-34, -9, d.left)
				_include(drone.global_position, .42, gather)


func _include(point: Vector3, radius: float, horizontal: float = 1.) -> void:
	var local: Vector3 = basis.transposed() * (point - position)
	var height: float = -local.z * _slope
	_top = maxf(_top, local.y + radius - height * .69)
	_bottom = minf(_bottom, local.y - radius + height * .81)
	var right: float = (absf(local.x) + radius) / (_slope * _aspect * .91)
	_side = maxf(_side, (right + local.z) * horizontal)
