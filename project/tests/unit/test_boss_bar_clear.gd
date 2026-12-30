extends GutTest
## n45 bar-clear: off the bar is the shipped one; on, it goes up for whoever stands under the paper,
## does not flutter at the paper's edge, comes back once the place is free.

const SCREEN: Vector2 = Vector2(1280.0, 800.0)


func after_each() -> void:
	BossBarClear.forced = -1


func test_off_there_is_nothing_to_move_the_bar() -> void:
	BossBarClear.forced = 0
	assert_null(BossBarClear.of(BossHook.new()))
	var bar: BossBar = autofree(BossBar.new())
	assert_eq(bar.thin(), 0.0)


func test_whole_bar_and_stance_stand_where_they_always_stood() -> void:
	var r: Rect2 = BossBar.bar_rect(SCREEN, 0.0)
	assert_eq(r.position.y, BossBar.TOP)
	assert_eq(r.size, Vector2(SCREEN.x * BossBar.WIDTH_K, BossBar.BAR_H))
	assert_eq(BossBar.paper_at(r, 18.0, 0.0), BossBar.paper_of(r).grow_side(SIDE_BOTTOM, 18.0))
	var stance: Rect2 = BossStanceBar.frame(SCREEN, 0.0)
	assert_eq(stance.position.y, BossBar.TOP + BossBar.BAR_H + BossStanceBar.GAP)
	assert_eq(stance.size.y, BossStanceBar.HEIGHT)


func test_the_strip_is_thin_and_holds_both_bars() -> void:
	var r: Rect2 = BossBar.bar_rect(SCREEN, 1.0)
	var paper: Rect2 = BossBar.paper_at(r, 18.0, 1.0)
	assert_lt(paper.end.y, 22.0, "a fifth of the banner's depth")
	assert_almost_eq(
		r.size.x, SCREEN.x * BossBar.WIDTH_K, 0.01, "as long as ever: read at a glance"
	)
	assert_gt(r.position.y, 0.0)
	assert_lt(
		BossStanceBar.frame(SCREEN, 1.0).end.y,
		paper.end.y - 14.0 * BossBar.STRIP_TORN,
		"over the torn edge"
	)


func test_it_goes_up_at_once_and_comes_down_when_the_place_is_free() -> void:
	var c: BossBarClear = BossBarClear.new()
	c.step(200.0, 1)
	assert_eq(c.k, 0.0)
	for i: int in int(BossBarClear.UP_TICKS):
		c.step(0.0, 1)
	assert_eq(c.k, 1.0)
	c.step(200.0, BossBarClear.FREE_TICKS - 1)
	assert_eq(c.k, 1.0, "not yet")
	for i: int in int(BossBarClear.DOWN_TICKS) + 1:
		c.step(200.0, 1)
	assert_eq(c.k, 0.0)


func test_a_boss_at_the_edge_does_not_make_it_flutter() -> void:
	var c: BossBarClear = BossBarClear.new()
	var lowest: float = 1.0
	c.step(0.0, 20)
	for i: int in 300:
		c.step(BossBarClear.NEAR_PX + (12.0 if i % 30 < 15 else -12.0), 1)
		lowest = minf(lowest, c.k)
	assert_eq(lowest, 1.0)


func test_gap_is_nothing_under_the_paper_and_the_air_beside_it() -> void:
	var paper: Rect2 = Rect2(256.0, -40.0, 786.0, 136.0)
	var under: Array[Rect2] = [Rect2(600.0, 40.0, 100.0, 200.0)]
	var below: Array[Rect2] = [Rect2(600.0, 126.0, 100.0, 200.0)]
	assert_eq(BossBarClear.gap(paper, under), 0.0)
	assert_eq(BossBarClear.gap(paper, below), 30.0)
	below.append_array(under)
	assert_eq(BossBarClear.gap(paper, below), 0.0, "the nearest counts")


func test_the_crest_belongs_to_what_the_bar_covers() -> void:
	var r: Rect2 = BossBar.bar_rect(SCREEN, 0.0)
	assert_eq(BossBar.whole_of(r, 0.0, false), BossBar.paper_of(r))
	assert_lt(BossBar.whole_of(r, 0.0, true).position.x, r.position.x - BossBar.CREST_R * 2.0)


func test_a_body_is_as_wide_and_tall_on_screen_as_it_is_drawn() -> void:
	var world: Transform2D = Transform2D().scaled(Vector2.ONE * 32.0)
	var box: Rect2 = BossBarClear.body_rect(world, Vector2(10.0, 10.0), 4.0, 3.0)
	assert_almost_eq(box.size.x, 192.0, 0.01)
	assert_almost_eq(box.end.y, 320.0, 0.01, "his feet")
	assert_lt(box.position.y, 320.0, "he stands up from them")
