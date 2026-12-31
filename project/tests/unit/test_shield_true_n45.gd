extends GutTest
## n45 (--shield-true-n45): an ordinary street officer is drawn as patrol, near, far and dead; the
## squad's riot and SWAT officers, passers-by and every figure of a quest keep their drawing.

const FOOT: int = SimConst.ART_COP


func after_each() -> void:
	LaunchArgs.parse()


## A slot whose number picked the riot officer.
static func _riot_by_number() -> int:
	for slot: int in SimConst.CAP:
		if RigVariant.crowd_index_for(slot, BodyPlan.Kind.COP) == ShieldTrue.RIOT:
			return slot
	return -1


static func _looks(look: int) -> PackedByteArray:
	var out: PackedByteArray = PackedByteArray()
	@warning_ignore("return_value_discarded")
	out.resize(SimConst.CAP)
	out.fill(look)
	return out


func test_the_switch_and_the_night_turn_it_on() -> void:
	LaunchArgs.parse(PackedStringArray([]))
	assert_null(ShieldTrue.make())
	LaunchArgs.parse(PackedStringArray(["--shield-true-n45=on"]))
	assert_not_null(ShieldTrue.make())
	LaunchArgs.parse(PackedStringArray(["--n45=on"]))
	assert_not_null(ShieldTrue.make())
	LaunchArgs.parse(PackedStringArray(["--n45=on", "--shield-true-n45=off"]))
	assert_null(ShieldTrue.make())


func test_the_drawing_is_what_the_fight_makes_of_him() -> void:
	for look: int in [FOOT, 0, ShieldTrue.PATROL, ShieldTrue.RIOT, RigVariant.SWAT]:
		var kind: StringName = RoamCops.archetype(look)
		var drawn: RigVariant = RigVariant.crowd(ShieldTrue.look_of(look))
		assert_eq(drawn.kind, BodyPlan.Kind.COP)
		assert_eq(drawn.shield, kind == &"riot_cop", "%s, look %d" % [kind, look])


func test_near_and_far_rows_of_the_street() -> void:
	var rigs: CharacterRigs = CharacterRigs.new()
	add_child_autofree(rigs)
	rigs.setup(World.build_context(Events, Data, 18))
	var slot: int = _riot_by_number()
	var given: Array[int] = [FOOT, ShieldTrue.RIOT, RigVariant.SWAT, FOOT]
	var kinds: Array[BodyPlan.Kind] = [
		BodyPlan.Kind.COP, BodyPlan.Kind.COP, BodyPlan.Kind.COP, BodyPlan.Kind.PED
	]
	for i: int in given.size():
		var row: int = rigs.feed.put(i, slot + i, kinds[i], Vector2(i * 40.0, 0.0), Vector2.ZERO)
		rigs.feed.looks[row] = given[i]
	assert_eq(_far_row(rigs, 0), ShieldTrue.RIOT, "the fault: by his number")
	ShieldTrue.new().dress(rigs.feed)
	rigs.step_ticks(1)
	var tags: Array[String] = ["patrol", "riot", "swat", "overalls-bald"]
	var rows: Array[int] = [ShieldTrue.PATROL, ShieldTrue.RIOT, ShieldTrue.PATROL, 7]
	for i: int in given.size():
		assert_eq(rigs.rig_for(slot + i).variant.tag, tags[i])
		assert_eq(_far_row(rigs, i), rows[i])


func _far_row(rigs: CharacterRigs, i: int) -> int:
	return floori(rigs.baked_cell(i, 0.0) / float(CrowdAtlas.FRAMES_PER_LOOK))


func test_the_far_crowd_is_told_who_has_a_shield() -> void:
	var looks: PackedByteArray = _looks(FOOT)
	var have: Array[int] = [0, 31, 32, 300, SimConst.CAP - 1]
	for slot: int in have:
		looks[slot] = ShieldTrue.RIOT
	var m: ShaderMaterial = CrowdAtlas.new().crowd_material()
	var told_yet: bool = m.get_shader_parameter("shields_true") == true
	assert_false(told_yet, "nobody told it: as it was")
	ShieldTrue.new().tell(m, looks)
	told_yet = m.get_shader_parameter("shields_true") == true
	assert_true(told_yet)
	var bits: PackedInt32Array = m.get_shader_parameter("riot_slots")
	assert_eq(bits.size(), 16, "crowd_atlas_vertex.gdshaderinc: riot_slots")
	for slot: int in SimConst.CAP:
		var told: bool = ((bits[slot >> 5] >> (slot % 32)) & 1) == 1
		if told != (slot in have):
			fail_test("slot %d told %s" % [slot, told])


func test_a_kept_body_lies_in_the_drawing_he_stood_in() -> void:
	var slot: int = _riot_by_number()
	var snap: PackedFloat64Array = PackedFloat64Array()
	assert_eq(snap.resize(SimConst.SNAP_STRIDE), OK)
	snap[0] = slot
	snap[1] = SimConst.K_COP
	snap[2] = SimConst.M_DEAD
	var looks: PackedByteArray = _looks(FOOT)
	var remains: CrowdRemains = autofree(CrowdRemains.new())
	var before: int = remains._read(snap, 0, looks).cell
	remains.shields = true
	var after: int = remains._read(snap, 0, looks).cell
	assert_eq(floori(before / float(CrowdAtlas.FRAMES_PER_LOOK)), ShieldTrue.RIOT)
	assert_eq(before - after, CrowdAtlas.FRAMES_PER_LOOK, "the same moment of the patrol row")
	looks[slot] = ShieldTrue.RIOT
	assert_eq(remains._read(snap, 0, looks).cell, before, "a real one keeps his shield")


## Quest 1 draws its street with the same CityCharacters and its figures through the same
## RigVariant.look_for: neither asks for the switch.
func test_a_figure_of_a_quest_keeps_its_look() -> void:
	LaunchArgs.parse(PackedStringArray(["--shield-true-n45=on"]))
	for id: int in 200:
		var by_number: int = RigVariant.crowd_index_for(id, BodyPlan.Kind.COP)
		assert_eq(RigVariant.look_for(FOOT, id, BodyPlan.Kind.COP), by_number)
	var world: World = World.new()
	world.start(Events, Data, 7)
	add_child_autofree(world)
	var city: CitySystem = CitySystem.new(true)
	world.add_system(city)
	var view: CityView = CityView.new()
	world.add_child(view)
	view.setup(city)
	var people: CityCharacters = CityCharacters.new(city, view, world.context())
	assert_null(people.shields, "as Quest1Game makes it")
	RoamWorld.bind_characters(null, people)
	assert_null(people.shields, "no free roam, no switch")
	var roam: RoamWorld = autofree(RoamWorld.new())
	RoamWorld.bind_characters(roam, people)
	assert_not_null(people.shields)
