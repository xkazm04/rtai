extends GutTest
## n40 impact: the boss perfect-parry beat keeps one flare, one deflect, one star and one teal
## ring; the two white rings that also left the contact go with the pass on, and only there.


func after_each() -> void:
	ImpactN40.mode = &""


func test_the_boss_perfect_row_loses_its_ring_with_the_pass_on() -> void:
	ImpactN40.mode = &"on"
	assert_true(ImpactN40.quiet_ring(&"perfect"))
	assert_false(ImpactN40.quiet_ring(&"perfect_street"), "the street keeps its one ring")
	assert_false(ImpactN40.quiet_ring(&"counter"))


func test_the_pass_off_keeps_every_ring() -> void:
	ImpactN40.mode = &"off"
	assert_false(ImpactN40.quiet_ring(&"perfect"))
	assert_true(ImpactN40.parry_ring(true))
	assert_true(ImpactN40.parry_ring(false))


func test_the_parry_flash_ring_goes_only_on_a_perfect_parry() -> void:
	ImpactN40.mode = &"on"
	assert_false(ImpactN40.parry_ring(true), "perfect: the star alone")
	assert_true(ImpactN40.parry_ring(false), "a plain parry keeps its ring and star")


func test_the_shipped_table_still_names_the_boss_perfect_row() -> void:
	assert_true(ImpactTable.shipped().rows.has(&"perfect"))


func _burst(id: StringName, tick: int) -> ClashBurst:
	var row: ImpactTable.Row = ImpactTable.shipped().rows[id]
	return ClashBurst.make(row, Vector2(1.0, 2.0), Vector2.RIGHT, tick)


func test_the_answer_ends_the_perfect_flare_still_burning() -> void:
	ImpactN40.mode = &"on"
	var perfect: ClashBurst = _burst(&"perfect", 455)
	var bursts: Array[ClashBurst] = [perfect]
	var answer: ClashBurst = ImpactN40.over(bursts, _burst(&"answer", 459))
	assert_eq(perfect.cut_tick, 459, "the perfect flare stops where the answer starts")
	assert_eq(answer.cut_tick, -1, "the answer's own flare runs its whole flash")


func test_other_contacts_leave_the_perfect_flare_alone() -> void:
	ImpactN40.mode = &"on"
	var perfect: ClashBurst = _burst(&"perfect", 455)
	var bursts: Array[ClashBurst] = [perfect]
	var kept: ClashBurst = ImpactN40.over(bursts, _burst(&"robot_hit", 457))
	assert_eq(perfect.cut_tick, -1)
	assert_eq(kept.row.id, &"robot_hit")


func test_the_pass_off_keeps_both_flares() -> void:
	ImpactN40.mode = &"off"
	var perfect: ClashBurst = _burst(&"perfect", 455)
	var bursts: Array[ClashBurst] = [perfect]
	var kept: ClashBurst = ImpactN40.over(bursts, _burst(&"answer", 459))
	assert_eq(perfect.cut_tick, -1, "off: as on main")
	assert_eq(kept.cut_tick, -1)


func test_a_boss_answer_draws_no_ring_and_a_street_one_keeps_it() -> void:
	ImpactN40.mode = &"on"
	var boss: Array[ClashBurst] = [_burst(&"perfect", 455)]
	assert_true(ImpactN40.over(boss, _burst(&"answer", 459)).ring_cut)
	var street: Array[ClashBurst] = [_burst(&"perfect_street", 455)]
	assert_false(ImpactN40.over(street, _burst(&"answer", 459)).ring_cut)
