extends GutTest
## n43 claw: the grab's hit marks lie under the held man; every other mark stays in front.

var _hold: ClawHold


func before_each() -> void:
	_hold = ClawHold.new()
	_hold.arena = _arena()
	_hold.arena.tick = 200
	_hold.at_tick = 200
	var host: Node2D = add_child_autofree(Node2D.new())
	var rig: CutRig = CutRig.new()
	host.add_child(rig)
	HoldMarks.open(_hold, rig)


func _arena() -> CombatArena:
	var bus: EventBus = autofree(EventBus.new())
	var rng: RandomNumberGenerator = RngRegistry.new(3).stream(&"combat")
	return CombatArena.new(CombatTuning.shipped(), bus, rng)


func _ring(tick: int, off_m: float) -> StanceMarks.Burst:
	var b: StanceMarks.Burst = StanceMarks.Burst.new()
	b.at = _hold.arena.rivet.pos + Vector2(off_m, 0.0)
	b.tick = tick
	b.size_m = 1.0
	b.wave = true
	return b


func test_a_mark_of_the_grab_goes_under_the_bodies() -> void:
	assert_true(HoldMarks.takes(_hold.arena, _ring(200, 1.0)))
	var marks: HoldMarks = _hold.arena.get_meta(HoldMarks.KEY)
	assert_true(HoldMarks.covers(_hold.arena, 200, _hold.arena.rivet.pos), "no rakes either")
	assert_false(marks.z_as_relative)
	assert_lt(marks.z_index, RenderLayers.z(&"actors"))


func test_older_later_and_far_marks_stay_in_front() -> void:
	assert_false(HoldMarks.takes(_hold.arena, _ring(199, 1.0)), "before the grab")
	assert_false(HoldMarks.takes(_hold.arena, _ring(200, 9.0)), "another fight")
	_hold.released = 16
	assert_false(HoldMarks.takes(_hold.arena, _ring(216, 1.0)), "after the throw")
	assert_false(HoldMarks.takes(_arena(), _ring(200, 1.0)), "no hold at all")


func test_a_clash_once_taken_stays_under_when_the_hold_is_over() -> void:
	var row: ImpactTable.Row = ImpactTable.shipped().rows.values()[0]
	var at: Vector2 = _hold.arena.rivet.pos
	var clash: ClashBurst = ClashBurst.make(row, at, Vector2.RIGHT, 201)
	var all: Array[ClashBurst] = [clash]
	assert_eq(HoldMarks.front(_hold.arena, all).size(), 0)
	_hold.released = 1
	assert_eq(HoldMarks.front(_hold.arena, all).size(), 0)
