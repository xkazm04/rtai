extends GutTest
## n36 hudfx: the damage numbers as data (DamageNumberFeed): a stream merges inside the window,
## a kill pops and stops merging, the text in hp units and the size by amount and read.


func test_a_stream_merges_inside_the_window_and_a_kill_pops() -> void:
	var feed: DamageNumberFeed = DamageNumberFeed.new()
	var a: DamageNumberFeed.Number = feed.add(4, 0.5, 1.0, false, 100)
	var m: int = DamageNumberFeed.MERGE_TICKS
	assert_same(feed.add(4, 0.5, 1.0, false, 100 + m), a, "inside the window: one number")
	assert_almost_eq(a.total, 1.0, 1e-6)
	assert_eq(a.hits, 2)
	var b: DamageNumberFeed.Number = feed.add(4, 0.25, 1.0, false, 100 + 2 * m + 1)
	assert_ne(b, a, "past the window: a new number")
	assert_ne(feed.add(5, 1.0, 1.0, false, 100 + 2 * m + 1), b, "another victim: its own")
	assert_same(feed.add(4, 0.25, 0.3, true, 100 + 2 * m + 2), b, "the killing bite joins")
	assert_true(b.kill)
	assert_eq(b.rate, TypeHint.POOR, "the latest hit's read")
	assert_eq(feed.live.size(), 3)
	feed.step(100 + 2 * m + 2 + DamageNumberFeed.LIFE_TICKS)
	assert_eq(feed.live.size(), 1, "the kill pop lives longer")
	assert_same(feed.live[0], b)
	feed.step(100 + 2 * m + 2 + DamageNumberFeed.KILL_LIFE_TICKS)
	assert_eq(feed.live.size(), 0)


func test_a_one_hit_kill_is_only_the_kill_pop() -> void:
	var feed: DamageNumberFeed = DamageNumberFeed.new()
	var n: DamageNumberFeed.Number = feed.add(9, 1.0, 1.0, true, 50)
	assert_eq(feed.live.size(), 1)
	assert_true(n.kill)
	assert_ne(feed.add(9, 1.0, 1.0, false, 51), n, "a kill number never merges more")


func test_number_text_size_and_rate() -> void:
	assert_eq(DamageNumberFeed.text_of(0.85), "0.9")
	assert_eq(DamageNumberFeed.text_of(0.02), "0.1", "never 0")
	assert_eq(DamageNumberFeed.text_of(1.0), "1")
	assert_eq(DamageNumberFeed.text_of(2.54), "2.5")
	assert_eq(DamageNumberFeed.text_of(9.96), "10")
	assert_eq(DamageNumberFeed.text_of(26.4), "26")
	assert_almost_eq(DamageNumberFeed.font_px(9.0, TypeHint.NORMAL, false), 26.0, 1e-4)
	assert_almost_eq(DamageNumberFeed.font_px(0.0, TypeHint.NORMAL, false), 16.0, 1e-4)
	assert_almost_eq(DamageNumberFeed.font_px(9.0, TypeHint.EFFECTIVE, false), 29.9, 1e-4)
	assert_almost_eq(DamageNumberFeed.font_px(0.0, TypeHint.POOR, false), 13.12, 1e-4)
	assert_almost_eq(DamageNumberFeed.font_px(9.0, TypeHint.NORMAL, true), 37.7, 1e-4)
	assert_almost_eq(DamageNumberFeed.font_px(9999.0, TypeHint.NORMAL, false), 44.0, 1e-4)
	assert_eq(DamageNumberFeed.rate_of(3.0), TypeHint.EFFECTIVE)
	assert_eq(DamageNumberFeed.rate_of(1.0), TypeHint.NORMAL)
	assert_eq(DamageNumberFeed.rate_of(0.12), TypeHint.POOR)
