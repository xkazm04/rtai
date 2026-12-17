extends MeshInstance3D
## One live batch for the spray, muzzle star and cutting arc. Each porter
## has one reusable floor stamp for the rest of the shift.
const RED := Color(.727, .001, .004)
const DARK := Color(.27, .0, .003)
const SMOKE := Color(.002, .003, .005)
const LIGHT := Color(1., .96, .853)
const SPLASH := Color(.974, .013, .009)
var _stains: Array[MeshInstance3D] = []
var _ink := ImmediateMesh.new()
var _moving: bool
var _drawn: bool
var _eye := Basis.IDENTITY


func setup(moving: bool) -> void:
	_moving = moving
	mesh = _ink
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var wax := ShaderMaterial.new()
	wax.shader = preload("res://dev/field/silent/wax.gdshader")
	material_override = wax
	for i: int in 3:
		var art := preload("res://dev/field/silent/stain.gd").new()
		var pool := SilentArt06.mount(self, art.build(i), wax)
		pool.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		pool.visible = false
		_stains.append(pool)
	custom_aabb = AABB(Vector3(-15., -1., -19.), Vector3(34., 12., 35.))


func sync(s: SilentRun06, actors: Array[SilentActor06], m: SilentActor06) -> void:
	_ink.clear_surfaces()
	var shot: SilentShot06 = s.orders.shot
	if s.orders.victims == 0 and not shot.active() and s.recall.target < 0:
		return
	_eye = get_viewport().get_camera_3d().global_basis
	_drawn = false
	_floor(s)
	if shot.active():
		if shot.age >= shot.LAUNCH - 2 and shot.age < shot.HIT + 7:
			_blast(shot, actors[shot.aim] if shot.incoming else m)
		if shot.age >= shot.HIT and not shot.killed:
			var p := SilentArt06.world(shot.dest, 1.26 if shot.incoming else 1.84)
			_sparks(p, shot.age - shot.HIT)
	if _drawn:
		_ink.surface_end()


func _floor(s: SilentRun06) -> void:
	for i: int in _stains.size():
		var pool: MeshInstance3D = _stains[i]
		var press: bool = i == s.recall.target
		pool.visible = i < s.watch.guards.size() and s.watch.guards[i].scrapped
		if not pool.visible:
			continue
		var g: SilentWarden06 = s.watch.guards[i]
		var t: int = s.recall.age - s.recall.IMPACT if press else s.tick - g.struck
		pool.visible = t >= 0
		if not pool.visible:
			continue
		var age: int = t if _moving else 59
		var size_m: float = 1.358 if press else .941
		var axis: Vector2 = Vector2.RIGHT if press else g.force
		var pivot: Vector2 = g.at if press else g.at + axis * .379
		pool.position = SilentArt06.world(pivot, .046)
		pool.rotation.y = -axis.angle()
		pool.scale = Vector3.ONE * size_m * (.04 + smoothstep(-1., 28., age))
		if age < 43:
			_spray(g.at, axis, age, size_m)


func _spray(at: Vector2, axis: Vector2, age: int, scale_m: float) -> void:
	for i: int in 51:
		var t: float = clampf((age - i % 5) / (20. + (i % 7) * 3.82), 0., 1.)
		if t <= .0 or t >= 1.:
			continue
		var dir := axis.rotated(sin(i * 3.755) * (1.05 if i % 4 else PI))
		var len: float = 1.337 + fposmod(i * .723, 1.954)
		var pt := at + dir * (len * scale_m * t)
		var start: float = .476 if scale_m > 1. else 1.782
		var arc: float = 4. * t * (1. - t)
		var high: float = start * (1. - t) + arc * (.283 + (i % 6) * .145)
		var place := SilentArt06.world(pt, high)
		var velocity := SilentArt06.world(dir, (1. - 2. * t) * 1.434)
		var size_m: float = .021 + (i % 4) * .022
		var shade: Color = [RED, DARK, SPLASH, SMOKE][i % 4]
		_slash(place - velocity * size_m * 4., place, size_m, shade)
		_slash(place + velocity * size_m * .96, place, size_m, shade)
		if i % 3 == 0:
			_drops(place, velocity, i, size_m)


func _drops(p: Vector3, velocity: Vector3, n: int, width: float) -> void:
	for j: int in 3:
		var scatter := _eye.x * sin(n * 2.71 + j) + _eye.y * cos(n * 3.19 + j)
		var spot: Vector3 = p + scatter * (.127 + j * .093)
		var radius: float = width * (.711 - j * .164)
		var horizontal: Vector3 = _eye.x * radius
		var vertical: Vector3 = _eye.y * radius
		_tri(spot + vertical, spot + horizontal, spot - horizontal, RED)
		_tri(spot - vertical, spot + horizontal, spot - horizontal, RED)
		_slash(spot - velocity * radius * 2.79, spot, radius, SPLASH)


func _blast(shot: SilentShot06, body: SilentActor06) -> void:
	var src: Vector3 = body.muzzle()
	var dest := SilentArt06.world(shot.dest, 1.42 if shot.incoming else 1.916)
	var tick: int = shot.age - shot.LAUNCH
	if shot.blade:
		_shear(shot, tick)
		return
	if tick < 0:
		return
	var beam: Vector3 = src.lerp(dest, clampf((tick + 1.) / 5., .14, 1.))
	if tick < 8:
		var start: Vector3 = src.lerp(dest, smoothstep(4., 9., tick))
		_slash(beam, start, .105, SMOKE)
		_slash(beam, start, .064, LIGHT)
	var r: float = (1. - smoothstep(2., 9., tick)) * .64
	for i: int in 14:
		var dir := _eye.x * cos(i * 2.399) + _eye.y * sin(i * 2.399)
		var point := src + dir * r * (.41 + .24 * (i % 4))
		_slash(point, src, r * .186, SMOKE)
		_slash(src.lerp(point, .91), src, r * .137, LIGHT)


func _shear(shot: SilentShot06, tick: int) -> void:
	var side: Vector2 = shot.origin.direction_to(shot.dest)
	var radius: float = clampf(shot.origin.distance_to(shot.dest) + .17, 1.153, 1.84)
	var origin := SilentArt06.world(shot.origin, 1.477)
	for i: int in 19:
		var angle: float = .158 * i - .924
		var point := origin + SilentArt06.world(side.rotated(angle) * radius, angle * .327)
		var back := (
			origin + SilentArt06.world(side.rotated(angle - .184) * radius, (angle - .184) * .327)
		)
		if i >= tick * 2 + 5 or i <= tick * 2 - 9:
			continue
		_slash(point, back, .084, SMOKE)
		_slash(point, back, .053, LIGHT)


func _sparks(origin: Vector3, tick: int) -> void:
	for i: int in 23:
		var t: float = minf(1., float(tick + 1) / (9. + (i % 5) * 2.))
		if t >= 1.:
			continue
		var arc: float = 1.78 * t * (1. - t)
		var dir := Vector2.from_angle(i * 2.355) * (.813 + (i % 5) * .216)
		var p := origin + SilentArt06.world(dir * t, arc - .64 * t)
		var shade: Color = [LIGHT, SMOKE, RED][i % 3]
		_slash(origin.lerp(p, .64), p, .041, shade)


func _slash(tip: Vector3, base: Vector3, width: float, tone: Color) -> void:
	var dir: Vector3 = tip.direction_to(base)
	var across: Vector3 = dir.cross(_eye.z).normalized() * width
	_tri(tip, base - across, base + across, tone)


func _tri(a: Vector3, b: Vector3, c: Vector3, tone: Color) -> void:
	if not _drawn:
		_drawn = true
		_ink.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	_ink.surface_set_color(tone)
	_ink.surface_add_vertex(a)
	_ink.surface_add_vertex(b)
	_ink.surface_add_vertex(c)
