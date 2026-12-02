extends GutTest
## wk 04 AI-03: a SWAT pair's leg under way runs to its end under --foe-legs=commit.

var roster: EnemyRoster = EnemyRoster.shipped(EnemyRoster.TABLE, true)
var pit: EnemyPit
var mover: EnemyAgent
var pair: FoeSigPairGait


func before_each() -> void:
	LaunchArgs.parse(["--foe-legs=commit"])
	pit = EnemyPit.new(roster, null)
	pit.rivet_pos = Vector2(10, 0)
	pit.tick = 100
	mover = EnemyAgent.new()
	mover.id = 2
	mover.arch = roster.archetype(&"swat")
	mover.pos = Vector2(0, 6)
	pair = FoeSigPairGait.new(FoeGait.new(), 1, 0)
	pair.flank = Vector2(14, 6)
	pair.start_run(mover, 90)


func after_each() -> void:
	LaunchArgs.parse()


func test_the_shipped_row_and_cancel_keep_n34s_cancel() -> void:
	assert_false(roster.archetype(&"swat").sig.leg_commit, "leg_commit ships false")
	LaunchArgs.parse(["--foe-legs=cancel"])
	assert_false(FoeSigPairLeg.keeps(mover, pair, pit), "cancel = the n34 decide")
	LaunchArgs.parse()
	assert_false(FoeSigPairLeg.keeps(mover, pair, pit), "no flag: the row (false)")


func test_a_leg_under_way_is_kept_until_it_arrives_or_swap_ends() -> void:
	assert_true(FoeSigPairLeg.keeps(mover, pair, pit), "under way: the holder's state is ignored")
	mover.pos = pair.flank + Vector2(0.5, 0)
	assert_false(FoeSigPairLeg.keeps(mover, pair, pit), "arrived")
	mover.pos = Vector2(0, 6)
	pit.tick = pair.swap_tick
	assert_false(FoeSigPairLeg.keeps(mover, pair, pit), "swap_s is over")


func test_the_mover_inside_danger_m_cancels() -> void:
	mover.pos = pit.rivet_pos + Vector2(0, mover.arch.danger_m - 0.5)
	assert_false(FoeSigPairLeg.keeps(mover, pair, pit))


func test_no_leg_no_keep() -> void:
	var idle: FoeSigPairGait = FoeSigPairGait.new(FoeGait.new(), 1, 0)
	idle.flank = Vector2(14, 6)
	assert_false(FoeSigPairLeg.keeps(mover, idle, pit))
