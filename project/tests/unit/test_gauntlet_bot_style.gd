extends GutTest
## wk 04 AI-11: one intent per bot play style (BotStyle); brawl leaves the brawler's intent alone.

var view: BotView


func before_each() -> void:
	view = BotView.new()
	view.player().hp = 100.0
	view.player().pos = Vector2.ZERO


func _foe(x: float, shooter: bool = true) -> BotView.Hostile:
	var foe: BotView.Hostile = BotView.Hostile.new()
	foe.id = view.hostiles().size() + 1
	foe.pos = Vector2(x, 0)
	foe.shooter = shooter
	view.hostiles().append(foe)
	return foe


func _intent(move: Vector2) -> GauntletBot.Intent:
	var intent: GauntletBot.Intent = GauntletBot.Intent.new()
	intent.move = move
	return intent


func test_brawl_and_unknown_names_change_nothing() -> void:
	var foe: BotView.Hostile = _foe(6.0)
	for name: String in ["brawl", "nonsense"]:
		var style: BotStyle = BotStyle.named(name)
		assert_eq(style.id, BotStyle.BRAWL)
		var out: GauntletBot.Intent = style.steer(_intent(Vector2.UP), view, foe, 8.0)
		assert_eq(out.move, Vector2.UP)
		assert_false(out.sprint)


func test_kite_backs_off_inside_nine_metres_and_closes_beyond_twelve() -> void:
	var style: BotStyle = BotStyle.named("kite")
	var near: BotView.Hostile = _foe(6.0)
	var out: GauntletBot.Intent = style.steer(_intent(Vector2.RIGHT), view, near, 8.0)
	assert_lt(out.move.x, 0.0, "backs away from a gunman at 6 m")
	assert_true(out.sprint)
	near.pos = Vector2(15.0, 0.0)
	out = style.steer(_intent(Vector2.ZERO), view, near, 8.0)
	assert_gt(out.move.x, 0.0, "closes on a gunman at 15 m")
	near.pos = Vector2(10.0, 0.0)
	out = style.steer(_intent(Vector2.UP), view, near, 8.0)
	assert_eq(out.move, Vector2.UP, "inside the band it strafes as the brawler")


func test_kite_backs_off_a_melee_foe_inside_five_metres() -> void:
	var style: BotStyle = BotStyle.named("kite")
	var target: BotView.Hostile = _foe(10.0)
	var behind: BotView.Hostile = _foe(-4.5, false)
	assert_false(behind.shooter)
	var out: GauntletBot.Intent = style.steer(_intent(Vector2.ZERO), view, target, 8.0)
	assert_gt(out.move.x, 0.0, "away from the melee foe behind")
	assert_eq(style.kite_backoff_ticks, 1)


func test_rush_sprints_in_to_melee_reach() -> void:
	var style: BotStyle = BotStyle.named("rush")
	var foe: BotView.Hostile = _foe(8.0)
	var out: GauntletBot.Intent = style.steer(_intent(Vector2.UP), view, foe, 8.0)
	assert_eq(out.move, Vector2.RIGHT)
	assert_true(out.sprint)
	foe.pos = Vector2(1.0, 0.0)
	out = style.steer(_intent(Vector2.UP), view, foe, 8.0)
	assert_eq(out.move, Vector2.UP, "in reach it fights as the brawler")


func test_camp_holds_the_shadow_of_a_box_and_walks_to_one() -> void:
	var style: BotStyle = BotStyle.named("camp")
	var foe: BotView.Hostile = _foe(10.0)
	view.solid_props().append(Rect2(1.0, -1.0, 1.0, 2.0))
	var row: Dictionary = style.begin_wave()
	var out: GauntletBot.Intent = style.steer(_intent(Vector2.UP), view, foe, 8.0)
	assert_eq(out.move, Vector2.ZERO, "already in the box's shadow: it stands")
	assert_eq(style.camp_hold_ticks, 1)
	var near: int = row.near_cover_ticks
	assert_eq(near, 1, "a tick in the shadow counts as near cover")
	view.player().pos = Vector2(0.0, 4.0)
	out = style.steer(_intent(Vector2.ZERO), view, foe, 8.0)
	assert_ne(out.move, Vector2.ZERO, "out of the shadow: it walks back behind the box")


func test_signature_counts_ticks_distance_and_camp_near_cover() -> void:
	var style: BotStyle = BotStyle.named("kite")
	var foe: BotView.Hostile = _foe(10.4)
	@warning_ignore("return_value_discarded")
	style.steer(_intent(Vector2.UP), view, foe, 8.0)
	assert_true(style.wave_stats.is_empty(), "nothing is counted before a wave opens a row")
	var row: Dictionary = style.begin_wave()
	@warning_ignore("return_value_discarded")
	style.steer(_intent(Vector2.UP), view, foe, 8.0)
	@warning_ignore("return_value_discarded")
	style.steer(_intent(Vector2.UP), view, foe, 8.0)
	var id: String = row.id
	var ticks: int = row.ticks
	var hist: Dictionary = row.dist_m
	assert_eq(id, "kite")
	assert_eq(ticks, 2)
	assert_eq(hist, {"10": 2})
	var next: Dictionary = style.begin_wave()
	var fresh: int = next.ticks
	ticks = row.ticks
	assert_eq(fresh, 0, "a new wave gets a fresh row")
	assert_eq(ticks, 2, "the old row keeps its counts")


func test_brawl_writes_no_signature() -> void:
	var style: BotStyle = BotStyle.named("brawl")
	@warning_ignore("return_value_discarded")
	style.steer(_intent(Vector2.UP), view, _foe(5.0), 8.0)
	assert_true(style.wave_stats.is_empty())
