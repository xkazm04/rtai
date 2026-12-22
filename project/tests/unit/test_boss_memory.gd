extends GutTest
## The faded counts behind a boss's read of the player (BossMemory).

const KEEP: int = 900


func _filled(ids: Array[StringName]) -> BossMemory:
	var m: BossMemory = BossMemory.new()
	for id: StringName in ids:
		BossMemory.add(m.sides, id, KEEP)
	return m


func test_a_share_needs_more_than_two_in_a_row() -> void:
	var two: BossMemory = _filled([BossMemory.LEFT, BossMemory.LEFT])
	var six: Array[StringName] = []
	for i: int in 6:
		six.append(BossMemory.LEFT)
	assert_lt(BossMemory.share(two.sides, BossMemory.LEFT, 4.0), 0.6)
	assert_gt(BossMemory.share(_filled(six).sides, BossMemory.LEFT, 4.0), 0.68)


func test_the_newest_exchange_counts_most() -> void:
	var m: BossMemory = _filled([BossMemory.LEFT, BossMemory.RIGHT])
	assert_gt(m.sides[BossMemory.RIGHT], m.sides[BossMemory.LEFT])


func test_a_row_that_gets_through_has_the_better_record() -> void:
	var m: BossMemory = BossMemory.new()
	assert_almost_eq(m.record(&"jab"), 0.5, 0.0001, "untried is a half")
	m.note_row(&"jab", true, KEEP)
	m.note_row(&"hook", false, KEEP)
	assert_gt(m.record(&"jab"), 0.5)
	assert_lt(m.record(&"hook"), 0.5)


func test_it_comes_back_bit_for_bit_through_json() -> void:
	var m: BossMemory = _filled([BossMemory.LEFT, BossMemory.AWAY, BossMemory.LEFT])
	BossMemory.add(m.others, BossMemory.ROLL, KEEP)
	m.note_row(&"jab", true, KEEP)
	m.note_row(&"jab", false, KEEP)
	var parsed: Dictionary = JSON.parse_string(JSON.stringify(m.pack()))
	var a: StreamPeerBuffer = StreamPeerBuffer.new()
	var b: StreamPeerBuffer = StreamPeerBuffer.new()
	m.write_state(a)
	BossMemory.unpack(parsed).write_state(b)
	assert_eq(a.data_array, b.data_array)


func test_fading_loses_strength_not_the_habit() -> void:
	var m: BossMemory = _filled([BossMemory.LEFT, BossMemory.LEFT, BossMemory.LEFT])
	var before: float = BossMemory.share(m.sides, BossMemory.LEFT, 0.0)
	var total: int = BossMemory.total(m.sides)
	m.fade(850)
	assert_almost_eq(BossMemory.share(m.sides, BossMemory.LEFT, 0.0), before, 0.001)
	assert_lt(BossMemory.total(m.sides), total)
