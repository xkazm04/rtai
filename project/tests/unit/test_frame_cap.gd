extends GutTest

const PLAIN: DisplayServer.VSyncMode = DisplayServer.VSYNC_ENABLED
const MAILBOX: DisplayServer.VSyncMode = DisplayServer.VSYNC_MAILBOX
const NONE: DisplayServer.VSyncMode = DisplayServer.VSYNC_DISABLED


func test_a_fast_display_with_vsync_is_capped_at_the_tick_rate() -> void:
	for vsync: DisplayServer.VSyncMode in [PLAIN, MAILBOX]:
		for hz: float in [61.5, 120.0, 144.0]:
			assert_eq(FrameCap.cap_for(hz, vsync, 0, "", false), SimClock.TICK_RATE)
			assert_eq(FrameCap.cap_for(hz, vsync, 0, "", true), SimClock.TICK_RATE)


func test_a_tick_rate_display_keeps_plain_vsync() -> void:
	for hz: float in [59.94, 60.0, 61.0]:
		assert_eq(FrameCap.cap_for(hz, PLAIN, 0, "", false), 0)
		assert_eq(FrameCap.cap_for(hz, PLAIN, 0, "", true), 0, "exported: plain vsync holds it")


## n45 cap-true: the exported build under mailbox drew ~180 pictures a second on a 59.94 Hz screen.
func test_mailbox_limits_an_exported_build_at_every_refresh_rate() -> void:
	for hz: float in [59.94, 60.0, 144.0, -1.0]:  # -1 = the display server does not know
		var cap: int = FrameCap.cap_for(hz, MAILBOX, 0, "", true)
		assert_eq(cap, SimClock.TICK_RATE, "%.2f Hz" % hz)


## The screen holds the editor's build under mailbox: a limiter at 60 lets it slide against 59.94.
func test_mailbox_leaves_the_editor_build_and_a_fixed_step_run_alone() -> void:
	assert_true(FrameCap.mailbox_is_loose(true, false), "exported")
	assert_false(FrameCap.mailbox_is_loose(false, false), "the editor's build")
	assert_false(FrameCap.mailbox_is_loose(true, true), "--fixed-fps")
	assert_eq(FrameCap.cap_for(59.94, MAILBOX, 0, "", false), 0)
	assert_eq(FrameCap.cap_for(60.0, MAILBOX, 0, "", false), 0)


func test_vsync_off_the_flag_and_an_explicit_cap_are_kept() -> void:
	assert_eq(FrameCap.cap_for(144.0, NONE, 0, "", true), 0)
	for vsync: DisplayServer.VSyncMode in [PLAIN, MAILBOX]:
		for hz: float in [59.94, 60.0, 144.0]:
			assert_eq(FrameCap.cap_for(hz, vsync, 0, "off", true), 0)
			assert_eq(FrameCap.cap_for(hz, vsync, 90, "", true), 90)
			assert_eq(FrameCap.cap_for(hz, vsync, 30, "off", true), 30)


func test_headless_apply_leaves_the_limiter_alone() -> void:
	var before: int = Engine.max_fps
	FrameCap.apply("")
	assert_eq(Engine.max_fps, before)


func test_the_pacing_option_caps_a_tick_rate_display_only_when_steady() -> void:
	assert_eq(FrameCap.pacing_cap(0, false), 0, "efficient: no limiter at 60 Hz")
	assert_eq(FrameCap.pacing_cap(0, true), SimClock.TICK_RATE, "steady: the limiter on top")
	assert_eq(FrameCap.pacing_cap(60, false), 60, "a cap from the start is kept")
	assert_eq(FrameCap.pacing_cap(90, true), 90, "an explicit cap wins")


func test_headless_pacing_leaves_the_limiter_alone() -> void:
	var before: int = Engine.max_fps
	FrameCap.apply("")
	FrameCap.apply_pacing(true)
	assert_eq(Engine.max_fps, before)


## F-19 (n9): with D3D12 vsync Enabled quest 1 froze ~2 in 5 windowed starts (the main thread in
## RenderingDevice::_begin_frame's fence wait); mailbox (still synced, no tearing) froze 0 / 107.
func test_windows_boots_in_mailbox_vsync() -> void:
	var key: String = "display/window/vsync/vsync_mode.windows"
	var raw: Variant = ProjectSettings.get_setting(key, -1)
	var mode: int = raw if raw is int else -1
	assert_eq(mode, DisplayServer.VSYNC_MAILBOX, "Windows (D3D12) boots in mailbox")
