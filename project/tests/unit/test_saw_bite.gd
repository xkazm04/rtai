extends GutTest
## n34 react 03y-b: the saw's grind plays a heavy stagger once per family, and its bite draws at
## the saw bar, not the chest.

var _launch: PackedStringArray = PackedStringArray()


func before_each() -> void:
	LaunchArgs.parse([])


func after_each() -> void:
	LaunchArgs.parse(_launch)


func test_the_saw_wound_is_a_heavy_stagger_and_other_blades_stay_melee() -> void:
	var table: ReactTable = ReactTable.shipped()
	assert_eq(MeleeWound.hit_class_of(&"chainsaw", table), &"heavy")
	assert_eq(table.reaction_for(&"heavy", Vector2.LEFT, false, false), &"stagger")
	assert_eq(MeleeWound.hit_class_of(&"katana", table), &"melee")
	assert_eq(MeleeWound.hit_class_of(&"claw", table), &"melee")


func test_the_grind_requeues_no_sooner_than_the_stagger_ends() -> void:
	var table: ReactTable = ReactTable.shipped()
	var ticks: int = ceili(table.length(&"stagger") / SimClock.TICK_DT)
	assert_gte(MeleeWound.gap_of(&"chainsaw"), ticks, "the family is over before the next one")
	assert_eq(MeleeWound.gap_of(&"katana"), MeleeWound.GAP_TICKS)
	var w: MeleeWound = MeleeWound.new()
	assert_true(w.admit(7, 100, MeleeWound.gap_of(&"chainsaw")))
	assert_false(w.admit(7, 100 + MeleeWound.GAP_TICKS, MeleeWound.gap_of(&"chainsaw")))
	assert_true(w.admit(7, 100 + MeleeWound.SAW_GAP_TICKS, MeleeWound.gap_of(&"chainsaw")))


func test_the_bite_sits_at_the_bar_on_a_human_and_lower_on_a_machine() -> void:
	var man: Fighter = Fighter.make(Fighter.Kind.GUARD, 1, Vector2.ZERO, 8.0)
	var bot: Fighter = Fighter.make(Fighter.Kind.GUARD, 2, Vector2.ZERO, 8.0)
	bot.machine = true
	assert_lt(ClawMarks.lift_k(&"chainsaw", man), ClawMarks.TORSO_K)
	assert_lt(ClawMarks.lift_k(&"chainsaw", bot), ClawMarks.lift_k(&"chainsaw", man))
	assert_eq(ClawMarks.lift_k(&"katana", man), ClawMarks.TORSO_K)


func test_chain_bite_off_is_the_old_spin_gap_and_chest_height() -> void:
	LaunchArgs.parse(["--chain-bite=off"])
	var man: Fighter = Fighter.make(Fighter.Kind.GUARD, 1, Vector2.ZERO, 8.0)
	assert_eq(MeleeWound.hit_class_of(&"chainsaw", ReactTable.shipped()), &"melee")
	assert_eq(MeleeWound.gap_of(&"chainsaw"), MeleeWound.GAP_TICKS)
	assert_eq(ClawMarks.lift_k(&"chainsaw", man), ClawMarks.TORSO_K)
