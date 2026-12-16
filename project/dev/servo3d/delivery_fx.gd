class_name DeliveryFx
extends Node3D
## Marks are projected from the live collision centres. The sparks are visual only.
const HEAT: Color = Color(2.6, .24, .018)
const GHOST: Color = Color(.06, 2.1, 1.73)
const CORE: Color = Color(3, 2.5, 1.37)
var _mark: MeshInstance3D = MeshInstance3D.new()
var _shader: ShaderMaterial = ShaderMaterial.new()
var _lines: ImmediateMesh = ImmediateMesh.new()
var _streak: StandardMaterial3D = StandardMaterial3D.new()
var _drawing: bool = false
var _eye: Vector3
var _facing: Vector3 = Vector3.BACK
var _sparks: Array[Spark] = []


func _ready() -> void:
	var plane: PlaneMesh = PlaneMesh.new()
	plane.size = Vector2(48, 48)
	_mark.mesh = plane
	_mark.position.y = .038
	_shader.shader = preload("res://dev/servo3d/hazard.gdshader")
	_mark.material_override = _shader
	add_child(_mark)
	var strands: MeshInstance3D = MeshInstance3D.new()
	strands.mesh = _lines
	strands.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(strands)
	_streak.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_streak.cull_mode = BaseMaterial3D.CULL_DISABLED
	_streak.vertex_color_use_as_albedo = true
	_streak.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA


func animate(d: DeliveryDuel, worker: DeliveryWorker, hub: DeliveryHub) -> void:
	_begin_frame(d)
	var chest: Vector3 = worker.coat.global_position
	var visor: Vector3 = hub.hub.to_global(Vector3(0, .49, 1.17))
	var target: Vector3 = DeliveryKit.at(d.target, .09)
	if not d.ended():
		for i: int in 2:
			var hand: MeshInstance3D = worker.glove[i]
			var tip: Vector3 = hand.to_global(Vector3(.22, -.45, .05))
			if i == 1 or d.charge >= 50:
				_bolt(tip, hand.to_global(Vector3(-.2, -.19, .23)), (d.tick >> 1) + i * 22)
	if _mark.visible and d.move.id == &"drop" and d.left > 0:
		_beam(visor, target, .019, HEAT)
		_beam(visor, target, .07, Color(1, .08, .01, .23))
	if d.returning:
		_bolt(hub.parcel.global_position, chest, d.tick)
	if d.slam:
		var r: float = d.score.slam_range * (1. - d.slam / 29.)
		_arc(DeliveryKit.at(d.player, .14), r, 0, TAU, GHOST)
		_arc(DeliveryKit.at(d.player, .12), r * .75, .6, TAU, CORE)
	elif d.burst:
		_bolt(chest, visor, d.tick)
		_bolt(chest, hub.hub.global_position, d.tick + 37)
	if d.dodge:
		_beam(chest, chest - DeliveryKit.at(d.dash_dir, 0) * 1.95, .18, GHOST)
	if d.parry:
		_arc(chest, .86, 0, TAU, GHOST)
	if d.swing:
		var hand: MeshInstance3D = worker.glove[0 if d.combo == 2 else 1]
		var point: Vector3 = hand.to_global(Vector3.DOWN * .49)
		var t: float = 1. - d.swing / (30. if d.combo == 3 else 20.)
		if t > .12 and t < .66:
			_arc(chest, 1.55, worker.rotation.y - 1.42 + t * 2., 1.64, GHOST)
			_bolt(point, point + Vector3.UP * .15, d.tick)
	_events(d, chest, hub)
	_particles()
	if _drawing:
		_lines.surface_end()


func _begin_frame(d: DeliveryDuel) -> void:
	var lens: Camera3D = get_viewport().get_camera_3d()
	if lens:
		_facing = lens.global_basis.z
		_eye = lens.global_position
	_lines.clear_surfaces()
	_drawing = false
	var wave: bool = d.move.id == &"pulse" and d.left <= 0
	var rush: bool = d.move.id == &"rush" and d.left >= -d.RUSH_TICKS
	_mark.visible = (
		d.tick >= d.INTRO and (d.left > 0 or wave or rush) and not d.ended() and not d.broken
	)
	if not _mark.visible:
		return
	var kind: int = 2 if wave else (1 if d.move.id == &"rush" else 0)
	var pos: Vector2 = d.boss if d.move.id == &"pulse" else d.target
	var radius: float = 3.6 if d.move.id == &"pulse" else d.move.reach
	_shader.set_shader_parameter(&"start", d.boss)
	_shader.set_shader_parameter(&"target", d.destination() if rush else pos)
	_shader.set_shader_parameter(&"attack", kind)
	_shader.set_shader_parameter(&"fill_amount", 1. - float(d.left) / d.duration)
	_shader.set_shader_parameter(&"reach", radius)
	_shader.set_shader_parameter(&"wave", d.wave())
	_shader.set_shader_parameter(&"tick", float(d.tick))


func _events(d: DeliveryDuel, chest: Vector3, hub: DeliveryHub) -> void:
	for cue: StringName in d.cues:
		match cue:
			&"counter", &"burst", &"slam":
				_shower(chest, GHOST, 44)
			&"hurt":
				_shower(chest, HEAT, 31)
			&"impact":
				if d.move.id == &"drop":
					_shower(DeliveryKit.at(d.target, .14), HEAT, 29)
				else:
					for rim: MeshInstance3D in hub.rotor:
						_shower(rim.global_position, HEAT, 26)
			&"hit":
				var point: Vector3 = chest.lerp(DeliveryKit.at(d.boss, 1.51), .64)
				_shower(point if d.distance() < 3.5 else hub.hub.global_position, CORE, 24)
			&"win", &"phase", &"break":
				for bay: MeshInstance3D in hub.rack:
					_shower(bay.global_position, HEAT, 69)


func _shower(pos: Vector3, color: Color, count: int) -> void:
	for j: int in count:
		var sp: Spark = Spark.new()
		sp.pos = pos
		sp.dir = (
			Vector3(sin(j * 2.39), .72 + sin(j * 3.94), cos(j * 2.39))
			* (.09 + .13 * absf(sin(j * 17.)))
		)
		sp.life = 11 + j % 20
		sp.color = CORE if j % 4 == 0 else color
		_sparks.append(sp)


func _particles() -> void:
	for i: int in range(_sparks.size() - 1, -1, -1):
		var sp: Spark = _sparks[i]
		sp.pos += sp.dir
		sp.dir.y -= .012
		sp.life -= 1
		var depth: float = (_eye - sp.pos).dot(_facing)
		var width: float = .0016 * sp.life * smoothstep(.86, 3.8, depth)
		if width > .001:
			_shard(sp, width)
		if sp.life == 0 or sp.pos.y < .01:
			_sparks.remove_at(i)


func _shard(sp: Spark, width: float) -> void:
	_begin_lines()
	var w: Vector3 = sp.dir.cross(_facing).normalized() * width
	var shoulder: Vector3 = sp.pos - sp.dir * .32
	_lines.surface_set_color(sp.color)
	for point: Vector3 in [sp.pos, shoulder - w, shoulder + w, shoulder - w, shoulder + w]:
		_lines.surface_add_vertex(point)
	_lines.surface_set_color(Color(sp.color, .14))
	_lines.surface_add_vertex(sp.pos - sp.dir * 2.45)


func _bolt(a: Vector3, b: Vector3, tick: int) -> void:
	var last: Vector3 = a
	for i: int in range(1, 14):
		var p: Vector3 = a.lerp(b, i / 13.)
		if i < 13:
			p += Vector3(sin(i * 12. + tick), cos(i * 4. + tick), sin(i * 7. + tick)) * .119
		_beam(last, p, .06, Color(.04, .94, .74, .22))
		_beam(last, p, .018, Color(.94, 2.4, 2.31))
		last = p


func _arc(origin: Vector3, r: float, yaw: float, span: float, color: Color) -> void:
	var last: Vector3 = origin + Vector3(sin(yaw), 0, cos(yaw)) * r
	for i: int in range(1, 29):
		var u: float = i / 28.
		var a: float = yaw + span * u
		var p: Vector3 = origin + Vector3(sin(a), .21 * sin(TAU * u), cos(a)) * r
		_beam(last, p, .012 + .066 * sin(u * PI), color)
		last = p


func _begin_lines() -> void:
	if not _drawing:
		_lines.surface_begin(Mesh.PRIMITIVE_TRIANGLES, _streak)
		_drawing = true


func _beam(a: Vector3, b: Vector3, r: float, color: Color) -> void:
	_begin_lines()
	var w: Vector3 = (b - a).cross(_facing).normalized() * r
	_lines.surface_set_color(color)
	for point: Vector3 in [a - w, b + w, a + w, a - w, b - w, b + w]:
		_lines.surface_add_vertex(point)


class Spark:
	var pos: Vector3
	var dir: Vector3
	var life: int
	var color: Color
