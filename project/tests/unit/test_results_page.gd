extends GutTest
## ResultsPage (UX-03): the lines of a canned death, a run with no death block, a capped run,
## the picks and wave seconds, area 02's extra_rows hook; Retry takes the focus, ui_cancel is Back.

const DEATH: Dictionary = {
	"schema": "gtai.gauntlet-run/1",
	"seed": 7,
	"wave_reached": 4,
	"picks": [{"wave": 1, "offered": [], "taken": "rapid_fire"}],
	"waves": [{"n": 1, "seconds": 31.6}, {"n": 2, "seconds": 40.2}],
	"death": {"wave": 4, "by": "robot_gunner"},
}


func after_each() -> void:
	ResultsPage.extra_rows = Callable()


func test_a_death_names_the_wave_and_the_killer() -> void:
	var lines: PackedStringArray = ResultsPage.describe(DEATH, "Survival")
	assert_eq(lines[0], "Survival")
	assert_eq(lines[1], "Seed 7")
	assert_eq(lines[2], "Reached wave 4")
	assert_eq(lines[3], "Down in wave 4, by the robot gunner")
	assert_eq(lines[4], "Picks: rapid fire")
	assert_eq(lines[5], "Seconds per wave: 32 s / 40 s")


func test_no_death_block_and_a_capped_run() -> void:
	var lines: PackedStringArray = ResultsPage.describe(
		{"seed": 1, "wave_reached": 10, "capped": true}
	)
	assert_eq(Array(lines), ["Seed 1", "Reached wave 10", "Stopped at the wave cap"])


func test_extra_rows_hook_adds_lines() -> void:
	ResultsPage.extra_rows = func(result: Dictionary) -> Array: return ["Scrap %d" % result["seed"]]
	var lines: PackedStringArray = ResultsPage.describe({"seed": 3, "wave_reached": 1})
	assert_eq(lines[-1], "Scrap 3")


func test_page_focuses_retry_and_cancel_is_back() -> void:
	var stack: MenuStack = MenuStack.new()
	add_child_autofree(stack)
	var page: ResultsPage = ResultsPage.new(DEATH)
	watch_signals(page)
	stack.push(page)
	assert_eq(get_viewport().gui_get_focus_owner(), page.retry_button)
	page.cancel()
	assert_signal_emitted(page, "back_pressed")
	assert_eq(page.page_id, &"results")


func test_every_row_and_the_footer_are_there() -> void:
	var page: ResultsPage = autofree(ResultsPage.new(DEATH, "", true))
	var texts: Array[String] = []
	for c: Control in page.focusables():
		texts.append((c as Button).text)
	assert_has(texts, Loc.t(&"MENU__BACK_TO_TEST_MENU"))
	assert_has(texts, Loc.t(&"MENU__WORKSHOP"))
	assert_eq(page.column.find_children("*", "FooterHints", false, false).size(), 1)


func test_defaults_and_tick_counters() -> void:
	var lines: PackedStringArray = ResultsPage.describe({"waves": [{"ticks": 120}, {"ticks": 30}]})
	assert_eq(lines[0], "Seed 0")
	assert_eq(lines[1], "Reached wave 0")
	assert_eq(lines[2], "Seconds per wave: 2 s / 1 s")


func test_a_death_with_no_wave_reads_wave_zero() -> void:
	var lines: PackedStringArray = ResultsPage.describe({"death": {"by": "swat"}})
	assert_eq(lines[2], "Down in wave 0, by the swat")
