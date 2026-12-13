extends GutTest
## n39 rivet round 4 (--rivet-feel): one size for Rivet in the boss pitch (RivetFit).

var _view: ViewMode


func before_each() -> void:
	_view = ViewMode.shared()
	ViewMode.select("combo")


func after_each() -> void:
	ViewMode._shared = _view
	LaunchArgs.parse()


func test_the_base_draws_every_sheet_at_its_own_size() -> void:
	LaunchArgs.parse([])
	assert_eq(RivetFit.of("p55"), 1.0)
	assert_eq(RivetFit.of("p70"), 1.0)


func test_the_boss_pitch_strips_take_the_grids_size_under_the_flag() -> void:
	LaunchArgs.parse(["--rivet-feel=on"])
	assert_almost_eq(RivetFit.of("p55"), 1.15, 0.0001)
	assert_eq(RivetFit.of("p70"), 1.0, "the street's sheets already agree")
	LaunchArgs.parse(["--n39=on"])
	assert_almost_eq(RivetFit.of("p55"), 1.15, 0.0001, "the umbrella carries it")
	LaunchArgs.parse(["--n39=on", "--rivet-feel=off"])
	assert_eq(RivetFit.of("p55"), 1.0, "an explicit off wins")


func test_a_grid_keeps_its_size_and_a_strip_grows_about_its_texel_density() -> void:
	LaunchArgs.parse(["--rivet-feel=on"])
	ViewMode.shared().art = "p55"
	var grid: Sprite2D = autofree(Sprite2D.new())
	grid.vframes = RivetWalk.ROWS
	assert_eq(RivetFit.of_card(grid), 1.0)
	var strip: Sprite2D = autofree(Sprite2D.new())
	var on: String = RivetStrips.DIR + "p55/rivet_frames.png"
	strip.set_meta(RivetFrames.ON, on)
	assert_almost_eq(RivetFit.of_card(strip), 1.15, 0.0001)
	assert_almost_eq(RivetFit.texel(strip), 1.15 / RivetRes.of(on), 0.0001)
	ViewMode.shared().art = "p70"
	assert_eq(RivetFit.of_card(strip), 1.0)
