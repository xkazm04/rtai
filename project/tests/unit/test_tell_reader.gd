extends GutTest
## The tell reader's follower on made-up clocks: which tick is worth a still, and whether the blow
## a wind-up promised came.


func _state(doing: TellState.Doing, left: int = 0) -> TellState:
	var s: TellState = TellState.new()
	s.doing = doing
	s.left = left
	return s


## The stills of a wind-up of `total` that is cut when `stop` ticks are left, then `after`.
func _wind_up(track: TellTrack, total: int, stop: int, after: TellState.Doing) -> Array[StringName]:
	var out: Array[StringName] = []
	var tick: int = 100
	for left: int in range(total, stop - 1, -1):
		var part: StringName = track.step(_state(TellState.Doing.TELL, left), tick)
		if part != &"":
			out.append(part)
		tick += 1
	var next: StringName = track.step(_state(after), tick)
	if next != &"":
		out.append(next)
	return out


func test_a_whole_wind_up_gives_early_mid_late_and_the_blow() -> void:
	var track: TellTrack = TellTrack.new()
	var got: Array[StringName] = _wind_up(track, 40, 1, TellState.Doing.BLOW)
	assert_eq(got, [&"early", &"mid", &"late", &"blow"] as Array[StringName])
	assert_true(track.landed[track.blow])
	assert_eq(track.starts, PackedInt32Array([100]))


func test_a_wind_up_broken_off_never_came() -> void:
	var track: TellTrack = TellTrack.new()
	assert_eq(
		_wind_up(track, 40, 20, TellState.Doing.QUIET), [&"early", &"mid"] as Array[StringName]
	)
	assert_false(track.landed[track.blow])


func test_a_twitch_has_no_early_or_late_and_a_one_tick_blow_is_still_a_blow() -> void:
	var track: TellTrack = TellTrack.new()
	var got: Array[StringName] = _wind_up(track, 6, 1, TellState.Doing.QUIET)
	assert_eq(got, [&"blow"] as Array[StringName])


func test_the_recovery_is_twenty_quiet_ticks_after_the_blow() -> void:
	var track: TellTrack = TellTrack.new()
	@warning_ignore("return_value_discarded")
	_wind_up(track, 40, 1, TellState.Doing.BLOW)
	var at: Array[int] = []
	for tick: int in range(200, 240):
		if track.step(_state(TellState.Doing.QUIET), tick) == &"recovery":
			at.append(tick)
	assert_eq(at, [220] as Array[int])


func test_a_second_wind_up_is_a_second_blow() -> void:
	var track: TellTrack = TellTrack.new()
	@warning_ignore("return_value_discarded")
	_wind_up(track, 30, 1, TellState.Doing.BLOW)
	var first: int = track.blow
	@warning_ignore("return_value_discarded")
	_wind_up(track, 30, 1, TellState.Doing.BLOW)
	assert_ne(track.blow, first)
	assert_eq(track.starts.size(), 2)


func test_a_blow_counts_once_it_came_and_its_last_still_is_there() -> void:
	var kept: TellSet = TellSet.new()
	kept.rows = [
		{"part": "late", "blow": 1}, {"part": "mid", "blow": 2}, {"part": "late", "blow": 3}
	]
	assert_eq(kept.blows({1: true, 2: true, 3: false}), 1)


func test_the_hosts_parse() -> void:
	for host: String in ["tell_reader", "flat_census"]:
		assert_true(
			(load("res://dev/tell_reader/%s.gd" % host) as GDScript).can_instantiate(), host
		)
