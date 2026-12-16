extends MeshInstance3D
## Cast hot fragments into the same world-space surface as the flame.
const WHITE := Color(2., 1.86, .98)
const LEMON := Color(1.82, 1., .11)
const ORANGE := Color(1., .25, .018)
const COAL := Color(.79, .04, .008, .78)
const DARK := Color(.23, .021, .015, .61)

var _plume := ImmediateMesh.new()
var _flame := ShaderMaterial.new()
var _camera: Vector3
var _t: float


func _init() -> void:
	top_level = true
	mesh = _plume
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_flame.shader = preload("res://dev/boss3d/examples/kiln_heat.gdshader")


func _spray(d: DuelState3D) -> void:
	var r: float = d.wave()
	var launch: Vector3 = DuelKit3D.at(d.boss)
	var count: int = mini(137, 12 + floori(r * 11.))
	for k: int in count:
		var u: float = fposmod(_t * (4.1 + .77 * sin(k)) + .239 * k, 1.)
		var outward := Vector3(sin(k * 2.4), 0., cos(k * 2.4))
		var heat: float = .61 + .39 * sin(k * 4.36)
		var arc: float = 4. * u * (1. - u) * heat
		var point: Vector3 = launch + outward * (r + .26 - u * .91)
		point.y = .37 + .51 * arc - .27 * u
		var tail: Vector3 = -outward * .24 + Vector3.UP * .32 * heat * (2. * u - 1.)
		_shard(point, tail * (1. - u), .031 * heat, WHITE, ORANGE)


## Two pressure reliefs, one per stack. Their ejection points stay on the
## displaced chimneys while the casing recovers from the ground pound.
func _purge(d: DuelState3D, rig: DuelRig3D, age: int) -> void:
	for i: int in 2:
		var first: bool = (i == 0) == (d.pattern.side > 0.)
		var t: float = age - (16 if first else 35)
		if t < 0. or t > 28.:
			continue
		var amount: float = smoothstep(0., 5., t) * (1. - smoothstep(10., 28., t))
		var stack: Transform3D = rig.transform * rig.body.transform * rig.vents[i].transform
		var mouth: Vector3 = stack * (Vector3.UP * .78)
		for j: int in 24:
			var u: float = fposmod(_t * (3.4 + sin(j)) + j * .31, 1.)
			var radial: Vector3 = stack.basis.x * sin(j * 2.4) + stack.basis.z * cos(j * 2.4)
			var spread: Vector3 = radial * (.09 + u * .31)
			var head: Vector3 = mouth + spread + stack.basis.y * u * 1.36 * amount
			var axis: Vector3 = (stack.basis.y + spread) * .68 * amount
			var color: Color = WHITE if u < .37 else ORANGE
			_shard(head, axis, .052 * amount, color, COAL)


func _exhaust(d: DuelState3D, rig: DuelRig3D, age: int) -> void:
	var ready: float = smoothstep(-42., -9., age)
	var boost: float = smoothstep(-9., 0., age) * (1. - smoothstep(13., d.RUSH_TICKS, age))
	var fall: float = 1. - smoothstep(d.RUSH_TICKS - 1., d.RUSH_TICKS + 13., age)
	for i: int in 2:
		var stack: Transform3D = rig.transform * rig.body.transform * rig.vents[i].transform
		var p: Vector3 = stack * Vector3.UP * .78
		var axis: Vector3 = stack.basis.y
		var ray: Vector3 = stack.basis.x
		for k: int in 19:
			var u: float = fposmod(_t * (4.9 + .66 * sin(k)) + .269 * k, 1.)
			var swirl: Vector3 = ray * cos(k * 2.49) + stack.basis.z * sin(k * 2.49)
			var spread: Vector3 = swirl * (.14 + .14 * u)
			var ember: Vector3 = p + spread + axis * u * (.74 + 1.2 * boost) * ready
			var speed: Vector3 = (axis * (.3 + .32 * boost) + spread) * ready * fall
			_shard(ember, speed, .048 * ready * fall, WHITE if u < .5 else LEMON, COAL)
		if age >= d.RUSH_TICKS:
			var skid: Vector3 = rig.transform * (rig.feet[i].position + Vector3.UP * .06)
			_shower(skid, 1. - fall, 1.43)


func _shower(p: Vector3, age: float, size: float) -> void:
	for j: int in 39:
		var velocity := Vector3(sin(2.4 * j), .47 + absf(sin(4.3 * j)), cos(2.4 * j))
		velocity *= .94 + .38 * sin(j * 6.79)
		var at: Vector3 = p + velocity * size * age + Vector3.DOWN * size * age * age * 1.35
		var off: Vector3 = (velocity - 2.7 * age * Vector3.UP) * .43 * (1. - age)
		_shard(at, off, .035 * (1. - age), WHITE, LEMON if j % 3 == 0 else ORANGE)


func _shard(p: Vector3, line: Vector3, width: float, head: Color, tail: Color) -> void:
	var cross: Vector3 = (_camera - p).cross(line).normalized() * width
	var center: Vector3 = p + line * .33
	_point(p, head)
	_point(center + cross, tail)
	_point(center - cross, tail)
	_point(center + cross, tail)
	_point(center - cross, tail)
	_point(p + line, Color(tail, .07))


func _point(p: Vector3, tint: Color) -> void:
	_plume.surface_set_color(tint)
	_plume.surface_add_vertex(p)
