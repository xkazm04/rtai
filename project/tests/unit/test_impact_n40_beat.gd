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
