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


func test_a_saw_grind_plays_one_stagger_on_a_full_rig_and_does_not_restart_it() -> void:
	var events: EventBus = autofree(EventBus.new())
	var rng: RngRegistry = RngRegistry.new(9)
	var arena: CombatArena = CombatArena.new(CombatTuning.shipped(), events, rng.stream(&"combat"))
	var cop: Fighter = Fighter.make(Fighter.Kind.GUARD, 9, Vector2(4.0, 0.0), 8.0)
	cop.archetype = &"patrol_cop"
	arena.hostiles.append(cop)
	var rigs: CharacterRigs = add_child_autofree(CharacterRigs.new())
	@warning_ignore("return_value_discarded")
	rigs.feed.put(0, cop.id, BodyPlan.Kind.COP, cop.pos * SimConst.PX_PER_M, Vector2.ZERO)
	var ctx_events: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	rigs.setup(World.build_context(ctx_events, data, 9))
	rigs.step_ticks(1)
	var link: ReactLink = ReactLink.make(arena)
	arena.rivet.pos = Vector2.ZERO
	arena.wounded.emit(cop, &"chainsaw")
	link.apply(rigs)
	var r: HumanReact = rigs.rig_for(cop.id).react
	assert_eq(r.kind, &"stagger", "the grind staggers him, a drawn hit cell")
	r.t = r.length * 0.5
	for tick: int in range(1, MeleeWound.SAW_GAP_TICKS):
		arena.tick = tick
		arena.wounded.emit(cop, &"chainsaw")
		link.apply(rigs)
	assert_gte(r.t, r.length * 0.5, "a grind tick inside the gap did not restart the family")


func test_the_grind_stun_does_not_redraw_over_the_saw_stagger() -> void:
	var events: EventBus = autofree(EventBus.new())
	var rng: RngRegistry = RngRegistry.new(9)
	var arena: CombatArena = CombatArena.new(CombatTuning.shipped(), events, rng.stream(&"combat"))
	var cop: Fighter = Fighter.make(Fighter.Kind.GUARD, 9, Vector2(4.0, 0.0), 8.0)
	arena.hostiles.append(cop)
	var link: ReactLink = ReactLink.make(arena)
	arena.areas = FightAreas.new()
	var e: FighterFx = FighterFx.new()
	arena.areas.fx[cop.id] = e
	e.stun_ticks = 16
	assert_eq(link.state_family(cop), &"stun", "an ordinary stun holds the stun family")
	arena.wounded.emit(cop, &"chainsaw")
	assert_eq(link.state_family(cop), &"", "the saw's own grind stun stands aside for the stagger")
	arena.tick += MeleeWound.SAW_GAP_TICKS
	e.stun_ticks = 16
	assert_eq(link.state_family(cop), &"stun", "and gives it back once the stagger is over")
	LaunchArgs.parse(["--chain-bite=off"])
	arena.wounded.emit(cop, &"chainsaw")
	assert_eq(link.state_family(cop), &"stun", "--chain-bite=off keeps the old redraw")
