class_name DuelFx3D
extends Node3D
## Marks are projected from the live collision centres. The sparks are visual only.
const HEAT: Color = Color(2.6, .24, .018)
const GHOST: Color = Color(.06, 2.1, 1.73)
const CORE: Color = Color(3, 2.5, 1.37)
var _gear := ServoEffects3D.new()
var _trail := preload("res://dev/boss3d/duel_trail_3d.gd").new()
var _mark := DuelWarning3D.new()
var _lines: ImmediateMesh = ImmediateMesh.new()
var _streak: StandardMaterial3D = StandardMaterial3D.new()
var _drawing: bool = false
var _eye: Vector3
var _facing: Vector3 = Vector3.BACK
var _sparks: Array[Spark] = []


func _ready() -> void:
	add_child(_mark)
	var strands: MeshInstance3D = MeshInstance3D.new()
	strands.mesh = _lines
	strands.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(strands)
	_streak.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_streak.cull_mode = BaseMaterial3D.CULL_DISABLED
	_streak.vertex_color_use_as_albedo = true
	_streak.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA


func animate(d: DuelState3D, worker: DuelWorker3D, rig: DuelRig3D) -> void:
	_begin_frame(d)
	var chest: Vector3 = worker.coat.global_position
	var visor: Vector3 = rig.eye()
	var target: Vector3 = DuelKit3D.at(d.target, .09)
	if not d.ended() and (not d.gear or d.parry or d.burst or d.charge >= 100):
		for i: int in 2:
			var hand: MeshInstance3D = worker.glove[i]
			var tip: Vector3 = hand.to_global(Vector3(.22, -.45, .05))
			if i == 1 or d.charge >= 50:
				bolt(tip, hand.to_global(Vector3(-.2, -.19, .23)), (d.tick >> 1) + i * 22)
	if _mark.visible and d.move.id == &"drop" and d.left > 0:
		beam(visor, target, .019, HEAT)
		beam(visor, target, .07, Color(1, .08, .01, .23))
	if d.returning and rig.projectile and not ServoReply3D.ranged(d):
		bolt(rig.projectile.global_position, chest, d.tick)
	if d.slam:
		var r: float = d.score.slam_range * (1. - d.slam / 29.)
		_arc(DuelKit3D.at(d.player, .14), r, 0, TAU, GHOST)
		_arc(DuelKit3D.at(d.player, .12), r * .75, .6, TAU, CORE)
	elif d.burst:
		bolt(chest, visor, d.tick)
		bolt(chest, rig.body.global_position, d.tick + 37)
	if d.dodge:
		beam(chest, chest - DuelKit3D.at(d.dash_dir, 0) * 1.95, .18, GHOST)
	if d.parry or d.riposte:
		_arc(chest, .86, 0, TAU, GHOST)
	if d.gear:
		_gear.paint(d, worker, rig, self)
	elif _trail.sample(d, worker):
		_begin_lines()
		_trail.draw(_lines, _facing, d.combo == 3)
		if _trail.hit > .21:
			var plate: Vector3 = rig.conductor(_trail.point)
			if plate.distance_squared_to(_trail.point) < 6.25:
				bolt(_trail.point, plate, d.tick)
	_events(d, chest, rig)
	_particles()
	if _drawing:
		_lines.surface_end()


func _begin_frame(d: DuelState3D) -> void:
	var lens: Camera3D = get_viewport().get_camera_3d()
	if lens:
		_facing = lens.global_basis.z
		_eye = lens.global_position
	_lines.clear_surfaces()
	_drawing = false
	_mark.project(d)


func _events(d: DuelState3D, chest: Vector3, rig: DuelRig3D) -> void:
	for cue: StringName in d.cues:
		match cue:
			&"counter", &"burst", &"slam", &"slip", &"punish":
				shower(chest, GHOST, 44)
			&"hurt":
				shower(chest, HEAT, 31)
			&"impact":
				if d.move.id == &"drop":
					shower(DuelKit3D.at(d.target, .14), HEAT, 29)
				elif d.move.id == &"sort":
					@warning_ignore("integer_division")
					var slot: int = -d.left / DuelPattern3D.INTERVAL
					shower(DuelKit3D.at(d.pattern.marks[slot], .14), HEAT, 29)
				else:
					for rim: MeshInstance3D in rig.impacts:
						shower(rim.global_position, HEAT, 26)
			&"hit":
				if d.gear and (&"fire" in d.cues or &"slash" in d.cues or &"spray" in d.cues):
					continue
				var point: Vector3 = chest.lerp(DuelKit3D.at(d.boss, 1.51), .64)
				if d.swing and d.swing == d.LENGTH[d.combo] - d.CONTACT[d.combo]:
					point = _trail.point
				shower(point if d.distance() < 3.5 else rig.body.global_position, CORE, 24)
			&"win", &"phase", &"break":
				for bay: MeshInstance3D in rig.vents:
					shower(bay.global_position, HEAT, 69)


func shower(pos: Vector3, color: Color, count: int) -> void:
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


func bolt(a: Vector3, b: Vector3, tick: int) -> void:
	var last: Vector3 = a
	for i: int in range(1, 14):
		var p: Vector3 = a.lerp(b, i / 13.)
		if i < 13:
			p += Vector3(sin(i * 12. + tick), cos(i * 4. + tick), sin(i * 7. + tick)) * .119
		beam(last, p, .06, Color(.04, .94, .74, .22))
		beam(last, p, .018, Color(.94, 2.4, 2.31))
		last = p


func _arc(origin: Vector3, r: float, yaw: float, span: float, color: Color) -> void:
	var last: Vector3 = origin + Vector3(sin(yaw), 0, cos(yaw)) * r
	for i: int in range(1, 29):
		var u: float = i / 28.
		var a: float = yaw + span * u
		var p: Vector3 = origin + Vector3(sin(a), .21 * sin(TAU * u), cos(a)) * r
		beam(last, p, .012 + .066 * sin(u * PI), color)
		last = p


func _begin_lines() -> void:
	if not _drawing:
		_lines.surface_begin(Mesh.PRIMITIVE_TRIANGLES, _streak)
		_drawing = true


func beam(a: Vector3, b: Vector3, r: float, color: Color) -> void:
	_begin_lines()
	var w: Vector3 = (b - a).cross(_facing).normalized() * r
	_lines.surface_set_color(color)
	for point: Vector3 in [a - w, b + w, a + w, a - w, b - w, b + w]:
		_lines.surface_add_vertex(point)


## A tapered stroke on the same batched surface as the sparks and trails.
func wedge(a: Vector3, b: Vector3, tip: Vector3, base: Color, tail: Color) -> void:
	_begin_lines()
	_lines.surface_set_color(base)
	_lines.surface_add_vertex(a)
	_lines.surface_add_vertex(b)
	_lines.surface_set_color(tail)
	_lines.surface_add_vertex(tip)


class Spark:
	var pos: Vector3
	var dir: Vector3
	var life: int
	var color: Color
