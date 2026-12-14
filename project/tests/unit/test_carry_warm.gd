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


func test_the_strips_it_asks_for_name_the_armed_run() -> void:
	var weapons: Array[StringName] = [&"machine_pistol"]
	var got: PackedStringArray = RivetStripWarm.paths("p70", weapons)
	assert_has(got, RivetStrips.DIR + "p70/" + RivetWalk.ARMED_RUN + "machine_pistol.png")
	assert_has(got, RivetStrips.DIR + "p70/" + RivetWalk.ARMED + "machine_pistol.png")
