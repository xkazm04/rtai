extends "res://dev/boss3d/examples/kiln_mesh.gd"
## One batched mesh for spent cartridges. Independent world-space trajectories
## survive a turn or dodge, bounce once on the deck and shrink out of view.
const COUNT := 18
const LIFE := 60.
const GRAVITY := .00497
var _pool: MultiMesh
var _active: Array[Case] = []


func reset() -> void:
	_active.clear()
	if _pool:
		_pool.visible_instance_count = 0


func _mount(g: ServoGrip3D) -> void:
	var instance := MultiMeshInstance3D.new()
	drum(Vector3.ZERO, .041, .163, GOLD)
	drum(Vector3.DOWN * .082, .046, .017, STEEL)
	drum(Vector3.DOWN * .092, .023, .011, CLAY)
	drum(Vector3.UP * .082, .038, .007, INK)
	_pool = MultiMesh.new()
	_pool.transform_format = MultiMesh.TRANSFORM_3D
	_pool.mesh = finish()
	_pool.custom_aabb = AABB(Vector3(-20., 0., -20.), Vector3(40., 12., 40.))
	_pool.instance_count = COUNT
	instance.multimesh = _pool
	instance.material_override = g.frame.material_override
	g.frame.add_child(instance)
	instance.top_level = true
	instance.global_transform = Transform3D.IDENTITY


func eject(d: DuelState3D, g: ServoGrip3D) -> void:
	if not _pool:
		_mount(g)
	var c := Case.new()
	var phase := d.tick * 1.736
	c.at = d.tick
	c.start = g.frame.to_global(Vector3(-.152, .235, .022))
	c.speed = (
		g.frame.global_basis * Vector3(-.069 - .024 * cos(phase), .069, -.024 + .034 * sin(phase))
	)
	c.speed.y += .024
	c.yaw = phase
	var fall := maxf(.01, c.start.y - .052)
	c.ground = (c.speed.y + sqrt(c.speed.y * c.speed.y + 4. * GRAVITY * fall)) / (2. * GRAVITY)
	_active.append(c)
	if _active.size() > COUNT:
		@warning_ignore("return_value_discarded")
		_active.pop_front()


func animate(tick: int) -> void:
	if not _pool or _active.is_empty():
		return
	while _active and tick - _active[0].at >= LIFE:
		@warning_ignore("return_value_discarded")
		_active.pop_front()
	_pool.visible_instance_count = _active.size()
	for i: int in _active.size():
		var c := _active[i]
		var t := float(tick - c.at)
		var slide := maxf(0., t - c.ground)
		var travel := minf(t, c.ground) + slide * .42 / (1. + .056 * slide)
		var point := c.start + c.speed * travel - Vector3.UP * GRAVITY * t * t
		if slide > 0.:
			point.y = .052 + maxf(0., .069 * slide - GRAVITY * slide * slide)
		var roll := c.yaw + .74 * t
		var stop := c.yaw + .74 * (c.ground + 12.)
		var flat := roundf((stop - PI * .5) / PI) * PI + PI * .5
		roll = lerpf(roll, flat, smoothstep(6., 14., slide))
		var turn := Basis(Vector3.UP, c.yaw + .31 * travel) * Basis(Vector3.RIGHT, roll)
		turn = turn.scaled(Vector3.ONE * maxf(.01, 1. - smoothstep(LIFE - 12., LIFE, t)))
		_pool.set_instance_transform(i, Transform3D(turn, point))


class Case:
	var at: int
	var start: Vector3
	var speed: Vector3
	var yaw: float
	var ground: float
