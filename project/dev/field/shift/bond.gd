extends Node3D
## One instrument changes hands. Its hinges, locks and the gold remain in
## the same coordinate system as it is caught, worn or spent on the staff.

var _lid: MeshInstance3D
var _gold: MeshInstance3D
var _launch := Transform3D.IDENTITY
var _saved := false
var _throw := Transform3D.IDENTITY
var _thrown := false
var _glint := OmniLight3D.new()
var _shadow := Node3D.new()


func build(material: Material) -> void:
	const Chest = preload("res://dev/field/shift/counter.gd")
	const Shade = preload("res://dev/field/shift/pool.gd")
	@warning_ignore("return_value_discarded")
	ShiftKit01.mount(self, Chest.new().briefcase(), material)
	_lid = ShiftKit01.mount(self, Chest.new().lid(), material, Vector3(0, .039, -.355))
	_gold = ShiftKit01.mount(self, Chest.new().advance(), material)
	_gold.visible = false
	add_child(_glint)
	_glint.position.y = .176
	_glint.omni_range = 1.74
	_glint.light_color = Color("ffac38")
	_glint.light_energy = 0.
	_glint.light_volumetric_fog_energy = .31
	_glint.light_specular = .181
	add_child(_shadow)
	_shadow.top_level = true
	_shadow.visible = false
	Shade.cast(_shadow, Vector2(1.64, 1.126))


func handoff(c: ShiftCase01, hand: Node3D, rivet: Node3D, seal: float) -> void:
	var local := Transform3D(
		Basis(Vector3.RIGHT, .076 + .037 * sin(c.tick * .067)), Vector3(0, .286, .337 + seal * .143)
	)
	var offered := hand.global_transform * local
	var take := c.aired - 8
	if take < 0:
		global_transform = offered
	else:
		_catch(take, offered, rivet)
	if c.paid >= 0 and not c.debt:
		if c.carries_gold():
			_pack(c.paid, rivet)
		else:
			_spend(c.paid)


func _catch(age: int, offered: Transform3D, rivet: Node3D) -> void:
	if not _saved:
		_launch = offered
		_saved = true
	var held := Transform3D(Basis.IDENTITY, Vector3(0, 1.253, .667))
	var impact := smoothstep(19., 24., age) * (1. - smoothstep(24., 38., age))
	held.origin.y -= .107 * impact
	held.basis = Basis(Vector3.RIGHT, .088 * impact)
	var f := clampf(age / 23., 0., 1.)
	global_transform = _launch.interpolate_with(rivet.global_transform * held, f)
	global_position.y += 1.956 * f * (1. - f)
	rotate_object_local(Vector3.BACK, -.412 * sin(f * PI))


func _pack(age: int, rivet: Node3D) -> void:
	if not _thrown:
		_throw = global_transform
		_thrown = true
	var strap := Transform3D(Basis(Vector3.RIGHT, PI * .5), Vector3(0, .949, -.443))
	var f := smoothstep(.0, 36., age)
	global_transform = _throw.interpolate_with(rivet.global_transform * strap, f)
	global_position.y += 1.242 * sin(PI * f)


func _spend(age: int) -> void:
	if not _thrown:
		_throw = global_transform
		_thrown = true
	var end := Transform3D(Basis(Vector3.UP, -.128), Vector3(2.443, .149, 9.082))
	var t := minf(1., age / 28.)
	global_transform = _throw.interpolate_with(end, t)
	var bounce := clampf((age - 28.) / 9., 0., 1.)
	global_position.y += 4.192 * t * (1. - t) + .366 * bounce * (1. - bounce)
	rotate_object_local(Vector3.BACK, .36 * sin(t * PI) + .125 * sin(bounce * PI))
	var open := smoothstep(27., 48., age)
	_lid.rotation.x = -1.932 * open + .117 * sin(PI * smoothstep(48., 57., age))
	_gold.visible = age >= 27
	_glint.light_energy = open * (1.053 + .97 * sin(PI * smoothstep(33., 69., age)))
	_shadow.visible = age >= 27
	_shadow.global_position = Vector3(end.origin.x, 0., end.origin.z)
