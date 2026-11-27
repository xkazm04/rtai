extends GutTest


func test_swing_wind_up_draws_a_tell_row() -> void:
	assert_eq(FoeThugCardView.tell_row(48, 48, 999), 0)
	assert_eq(FoeThugCardView.tell_row(10, 48, 999), 1)
	assert_true(FoeThugCardView.tell_row(1, 48, 999) >= 0)


func test_no_swing_and_no_recent_strike_draws_none() -> void:
	assert_eq(FoeThugCardView.tell_row(0, 48, 999), -1)


func test_strike_tick_draws_the_strike_row() -> void:
	assert_eq(FoeThugCardView.tell_row(0, 48, 0), 2)
