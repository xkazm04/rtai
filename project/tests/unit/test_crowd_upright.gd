extends GutTest
## n45 crowd-upright: the far figure is the near person of the same slot, upright, facing his way.

const VERTEX: String = "res://features/characters/crowd_upright_vertex.gdshaderinc"

var _saved: ViewMode = null


func before_each() -> void:
	_saved = ViewMode.shared()
	ViewMode.select("tilt70")


func after_each() -> void:
	ViewMode._shared = _saved
	LaunchArgs.parse(PackedStringArray())


func test_off_by_default_and_only_for_the_drawn_cards() -> void:
	LaunchArgs.parse(PackedStringArray())
	assert_false(CrowdUpright.on(), "off")
	LaunchArgs.parse(PackedStringArray(["--crowd-upright-n45=on"]))
	assert_true(CrowdUpright.on(), "the tilted view's drawn people")
	ViewMode.select("top")
	assert_false(CrowdUpright.on(), "straight down stays as it is")


func test_off_the_material_is_the_old_one() -> void:
	var atlas: CrowdAtlas = CrowdAtlas.new()
	atlas.bake_view = ViewMode.shared()
	var plain: ShaderMaterial = atlas.crowd_material()
	var said: bool = plain.get_shader_parameter("upright") == true
	assert_false(said)
	atlas.upright = true
	said = atlas.crowd_material().get_shader_parameter("upright") == true
	assert_true(said)


## The person drawn far off wears what the near card draws for the same slot.
func test_a_slot_is_the_same_person_near_and_far() -> void:
	for slot: int in 64:
		for look: int in CrowdAtlas.LOOKS:
			var v: RigVariant = RigVariant.crowd(look)
			var near: String = StreetCrowdCards.pick(v.tag, slot)
			var person: int = CrowdUpright.person_of(look, CrowdUpright.alt_of(slot))
			assert_eq(CrowdUpright.LOOK[person], look)
			var baked: int = CrowdUpright.actor_of(person)
			assert_eq(StreetCrowdCards.pick(v.tag, baked), near, "slot %d look %d" % [slot, look])
			assert_eq(person >= CrowdUpright.FIRST_COP, v.kind == BodyPlan.Kind.COP)


## The shader reads build, tone and card row back as the near card takes them from the slot.
func test_the_slot_bits_survive_a_float() -> void:
	for slot: int in SimConst.CAP:
		var bits: float = PackedFloat32Array([CrowdUpright.slot_bits(slot)])[0]
		var build: float = fmod(bits, 1024.0) / 1023.0 * 2.0 - 1.0
		var tone: float = fmod(floorf(bits / 1024.0), 1024.0) / 1023.0 * 2.0 - 1.0
		assert_almost_eq(build, StreetCrowdCards.vary(slot, 3), 0.002)
		assert_almost_eq(tone, StreetCrowdCards.vary(slot, 17), 0.002)
		assert_eq(int(floorf(bits / 1048576.0)), CrowdUpright.alt_of(slot))


## The numbers the vertex stage repeats are the ones of the scripts.
func test_the_shader_and_the_scripts_agree() -> void:
	var code: String = FileAccess.get_file_as_string(VERTEX)
	assert_string_contains(code, "const float UP_CELL = %.1f;" % CrowdAtlas.CELL_PX)
	assert_string_contains(code, "const float UP_LEVELS = %.1f;" % CrowdUpright.LEVELS)
	assert_string_contains(code, "const int UP_FIRST_COP = %d;" % CrowdUpright.FIRST_COP)
	assert_string_contains(code, "const float UP_FALLS = %.1f;" % CrowdUpright.FALLS)
	assert_string_contains(code, "const float UP_FALL_COLS = %.1f;" % CrowdUpright.FALL_COLS)
	var facing: PackedStringArray = PackedStringArray()
	var side: PackedStringArray = PackedStringArray()
	for octant: int in 8:
		@warning_ignore_start("return_value_discarded")
		facing.append("%.1f" % RigHeadCard.OCT_FRAME[octant])
		side.append("-1.0" if RigHeadCard.OCT_FLIP[octant] else "1.0")
		@warning_ignore_restore("return_value_discarded")
	assert_string_contains(code, "UP_FACING[8] = {%s}" % ", ".join(facing))
	assert_string_contains(code, "UP_SIDE[8] = {%s}" % ", ".join(side))


func test_every_tile_lies_on_the_sheet_and_on_no_other() -> void:
	var sheet: Rect2i = Rect2i(Vector2i.ZERO, CrowdUpright.SIZE)
	var fallen_from: int = CrowdUpright.PEOPLE * CrowdUpright.TILE.y
	var seen: Dictionary[Vector2i, bool] = {}
	for person: int in CrowdUpright.PEOPLE:
		for facing: int in CrowdUpright.FACING_DEG.size():
			for pose: int in CrowdUpright.POSES:
				var at: Vector2i = CrowdUpright.tile_at(person, facing, pose)
				assert_true(sheet.encloses(Rect2i(at, CrowdUpright.TILE)))
				assert_lte(at.y + CrowdUpright.TILE.y, fallen_from)
				seen[at] = true
		for tile: int in CrowdUpright.FALLS:
			var at: Vector2i = CrowdUpright.fall_at(person, tile)
			assert_true(sheet.encloses(Rect2i(at, CrowdUpright.FALL_TILE)))
			assert_gte(at.y, fallen_from)
			seen[at] = true
	var each: int = CrowdUpright.FACING_DEG.size() * CrowdUpright.POSES + CrowdUpright.FALLS
	assert_eq(seen.size(), CrowdUpright.PEOPLE * each)


func test_an_umbrella_is_at_head_height_over_an_upright_figure() -> void:
	LaunchArgs.parse(PackedStringArray(["--crowd-upright-n45=on"]))
	var over: StreetUmbrellas = autofree(StreetUmbrellas.new())
	over.rig_of = func(_slot: int) -> Object: return null
	over._heading[3] = Vector2.DOWN
	assert_eq(over.over(3, Vector2.ZERO), Vector2(0.0, -StreetUmbrellas.HEAD_PX))
	over.upright = false
	assert_eq(over.over(3, Vector2.ZERO), Vector2(StreetUmbrellas.CROWD_HEAD_PX, 0.0))
