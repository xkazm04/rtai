extends GutTest
## d40 frames: a gun Rivet gains mid-fight (a slot or the ground) is seen once and its strips asked
## of a worker; nothing without a carry.


func test_no_view_or_pilot_is_quiet() -> void:
	var w: CarryWarm = CarryWarm.new()
	add_child_autofree(w)
	w._process(0.0)
	assert_eq(w.asked, 0)


func test_each_gun_is_seen_once() -> void:
	var w: CarryWarm = CarryWarm.new()
	autofree(w)
	var cards: bool = ViewMode.shared().cards
	w.see(&"machine_pistol")
	w.see(&"machine_pistol")
	w.see(&"")
	assert_eq(w.asked, 1 if cards else 0, "one ask a gun, none for an empty slot")
	assert_eq(w._guns.size(), WarmArts.arts().size() if cards else 0, "one list an art")


func test_the_strips_it_asks_for_name_the_armed_run() -> void:
	var weapons: Array[StringName] = [&"machine_pistol"]
	var got: PackedStringArray = RivetStripWarm.paths("p70", weapons)
	assert_has(got, RivetStrips.DIR + "p70/" + RivetWalk.ARMED_RUN + "machine_pistol.png")
	assert_has(got, RivetStrips.DIR + "p70/" + RivetWalk.ARMED + "machine_pistol.png")


func test_a_tiny_budget_asks_one_step_a_frame() -> void:
	var w: CarryWarm = CarryWarm.new()
	autofree(w)
	w._paths = PackedStringArray(["res://a.png", "res://b.png", "res://c.png"])
	assert_eq(w.step(0), 2, "one request a step")
	assert_eq(w.step(0), 1)
	w._guns.append([&"machine_pistol", "p70"])
	while w.step(100000) > 0:
		pass
	assert_eq(w.step(0), 0, "drained")


func test_the_held_part_at_the_boss_pitch_is_listed() -> void:
	var got: PackedStringArray = CarryWarm.held_paths(&"chainsaw", "p55")
	assert_has(got, "res://features/combat/weapons/art/held_55/chainsaw.png")
	assert_has(got, "res://features/combat/weapons/art/held_55/chainsaw_small.png")
	assert_eq(CarryWarm.held_paths(&"chainsaw", "top").size(), 0, "no pitch: nothing")
