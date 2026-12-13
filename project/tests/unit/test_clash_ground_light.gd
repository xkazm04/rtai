extends GutTest
## n39 gfx round 2: an earned contact (the impact lane's ClashWatch.clashed) lights the floor.

var _lights: LightLayer


func before_each() -> void:
	_lights = LightLayer.new()
	add_child_autofree(_lights)


func after_each() -> void:
	LookN39.forced = -1


func _combat() -> ArenaCombatLights:
	var bus: EventBus = autofree(EventBus.new())
	var reg: RngRegistry = RngRegistry.new(5)
	var arena: CombatArena = CombatArena.new(CombatTuning.shipped(), bus, reg.stream(&"combat"))
	var cl: ArenaCombatLights = ArenaCombatLights.make(arena, _lights)
	cl.on = true
	add_child_autofree(cl)
	return cl


func test_nothing_is_made_with_the_look_off() -> void:
	LookN39.forced = 0
	var cl: ArenaCombatLights = _combat()
	assert_null(ClashGroundLight.attach(cl))
	assert_false(_lights.kinds.has(ClashGroundLight.KIND))


func test_a_contact_starts_one_round_pool_where_it_happened() -> void:
	LookN39.forced = 1
	var cl: ArenaCombatLights = _combat()
	var g: ClashGroundLight = ClashGroundLight.attach(cl)
	var watch: ClashWatch = ClashWatch.new(cl.arena)
	g.listen(watch)
	watch.clashed.emit(ClashWatch.PERFECT, Vector2(3.0, 2.0), Vector2.RIGHT)
	assert_eq(g.started, 1)
	assert_eq(_lights._pool.kind[0], ClashGroundLight.KIND)
	var want: Vector2 = Vector2(3.0, 2.0) * SimConst.PX_PER_M
	assert_almost_eq(_lights._pool.xf[0].origin, want, Vector2(0.01, 0.01))
	var row: Dictionary = _lights.kinds[ClashGroundLight.KIND]
	var cone: float = row["cone_deg"]
	assert_eq(cone, 0.0, "a disc under both fighters, not a fan")


func test_a_second_contact_inside_the_second_stays_dark_and_reduced_motion_lights_none() -> void:
	LookN39.forced = 1
	var cl: ArenaCombatLights = _combat()
	var g: ClashGroundLight = ClashGroundLight.attach(cl)
	var watch: ClashWatch = ClashWatch.new(cl.arena)
	g.listen(watch)
	watch.clashed.emit(ClashWatch.PARRY, Vector2.ZERO, Vector2.RIGHT)
	watch.clashed.emit(ClashWatch.RIPOSTE, Vector2.ZERO, Vector2.RIGHT)
	assert_eq(g.started, 1, "the photosensitivity budget holds")
	cl.budget.step_ticks(120)
	cl.reduced_motion = true
	watch.clashed.emit(ClashWatch.PERFECT, Vector2.ZERO, Vector2.RIGHT)
	assert_eq(g.started, 1)
