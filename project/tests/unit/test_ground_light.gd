extends GutTest
## n39 gfx round 2: under the look the light model's lights are printed into the ground
## (GroundLight -> StreetWear) instead of added over the whole page.


func after_each() -> void:
	LookN39.forced = -1
	SkyN39.forced = &""


func _layer() -> LightLayer:
	var layer: LightLayer = LightLayer.new()
	add_child_autofree(layer)
	return layer


func test_a_live_light_becomes_one_row_in_metres() -> void:
	var layer: LightLayer = _layer()
	var h: int = layer.add(&"headlight", Vector2(320.0, 64.0), PI * 0.5, 0)
	assert_gt(h, -1)
	var rows: Array[PackedVector4Array] = GroundLight.rows(layer._pool, layer.kinds, 0)
	assert_eq(rows[0].size(), 1)
	var k: Dictionary = layer.kinds[&"headlight"]
	var radius: float = k["radius_m"]
	var strength: float = k["intensity"]
	var steps: float = k["steps"]
	assert_almost_eq(
		rows[0][0], Vector4(10.0, 2.0, radius, strength), Vector4(0.01, 0.01, 0.01, 0.01)
	)
	assert_almost_eq(rows[1][0].x, PI * 0.5, 0.001, "the cone's heading")
	assert_gt(rows[1][0].y, 0.0, "a cone")
	assert_eq(rows[1][0].z, steps)


func test_a_timed_light_fades_and_then_leaves_the_rows() -> void:
	var layer: LightLayer = _layer()
	@warning_ignore("return_value_discarded")
	layer.add(&"muzzle_flash", Vector2.ZERO, 0.0, 10)
	var k: Dictionary = layer.kinds[&"muzzle_flash"]
	var life_ticks: float = k["life_ticks"]
	var life: int = int(life_ticks)
	var first: float = GroundLight.rows(layer._pool, layer.kinds, 10)[0][0].w
	var later: float = GroundLight.rows(layer._pool, layer.kinds, 10 + life - 1)[0][0].w
	assert_gt(first, later)
	assert_gt(later, 0.0)
	assert_eq(GroundLight.rows(layer._pool, layer.kinds, 10 + life)[0].size(), 0)


func test_the_rows_are_padded_to_the_shader_array() -> void:
	var rows: Array[PackedVector4Array] = [
		PackedVector4Array([Vector4.ONE]), PackedVector4Array(), PackedVector4Array()
	]
	for r: PackedVector4Array in GroundLight.padded(rows):
		assert_eq(r.size(), GroundLight.MAX)


func test_without_the_look_the_lights_stay_additive_quads() -> void:
	LookN39.forced = 0
	assert_null(StreetWear.live)
	var layer: LightLayer = _layer()
	@warning_ignore("return_value_discarded")
	layer.add(&"fire", Vector2.ZERO, 0.0, 0)
	layer.step(1, Vector2.ZERO)
	assert_eq(layer._mm.visible_instance_count, 1)


func test_under_the_look_the_ground_takes_the_lights_and_the_quads_hide() -> void:
	LookN39.forced = 1
	var host: Node = Node.new()
	add_child_autofree(host)
	var wear: StreetWear = StreetWear.mount(host)
	assert_eq(StreetWear.live, wear)
	var layer: LightLayer = _layer()
	@warning_ignore("return_value_discarded")
	layer.add(&"fire", Vector2.ZERO, 0.0, 0)
	layer.step(1, Vector2.ZERO)
	assert_eq(layer.active, 1, "the pool still counts it")
	assert_eq(layer._mm.visible_instance_count, 0, "nothing is added over the actors")
	assert_eq(wear.lights, 1)
	var n: int = wear._mat.get_shader_parameter(&"light_n")
	assert_eq(n, 1)
	var grade: ShaderMaterial = layer._grade.material
	var graded: int = grade.get_shader_parameter(&"light_n")
	assert_eq(graded, 1, "the grade lifts inside the same lights")
	host.remove_child(wear)
	wear.free()
	assert_null(StreetWear.live, "a freed layer lets go")


func test_a_tick_with_no_light_clears_the_ground_and_the_grade() -> void:
	LookN39.forced = 1
	var host: Node = Node.new()
	add_child_autofree(host)
	var wear: StreetWear = StreetWear.mount(host)
	var layer: LightLayer = _layer()
	var h: int = layer.add(&"fire", Vector2.ZERO, 0.0, 0)
	layer.step(1, Vector2.ZERO)
	layer.remove(h)
	layer.step(2, Vector2.ZERO)
	assert_eq(wear.lights, 0)
	var grade: ShaderMaterial = layer._grade.material
	var graded: int = grade.get_shader_parameter(&"light_n")
	assert_eq(graded, 0)


func test_a_burning_wreck_lights_the_ground_by_day_only_while_the_ground_takes_light() -> void:
	LookN39.forced = 1
	var svc: VehicleService = VehicleService.new()
	svc.profiles = VehicleProfile.load_all()
	svc.world = VehicleWorld.new()
	var b: VehicleBody = svc.spawn_parked(&"sedan", Vector2(10, 0), Vector2.RIGHT)
	b.state = VehicleBody.State.WRECK
	var layer: LightLayer = _layer()
	var fire: VehicleFire = autofree(VehicleFire.new())
	fire.service = svc
	fire.lights = layer
	fire._process(0.0)
	assert_eq(fire._lit.size(), 0, "no wear layer: daylight as before")
	var host: Node = Node.new()
	add_child_autofree(host)
	var wear: StreetWear = StreetWear.mount(host)
	fire._process(0.0)
	assert_eq(fire._lit.size(), 1, "printed into the ground, the fire lights by day")
	host.remove_child(wear)
	wear.free()
	fire._process(0.0)
	assert_eq(fire._lit.size(), 0)


func test_a_city_lamp_post_holds_the_drawn_pool_under_the_look_and_the_table_kind_without() -> void:
	var layer: LightLayer = _layer()
	var lamps: CityPropLights = CityPropLights.new(layer, CityGen.read_json(CitySystem.TEXTURES))
	LookN39.forced = 0
	assert_eq(lamps.pool_kind(), lamps.kind)
	LookN39.forced = 1
	assert_eq(lamps.pool_kind(), CityPropLights.LOOK_KIND)
	assert_true(layer.kinds.has(CityPropLights.LOOK_KIND))
