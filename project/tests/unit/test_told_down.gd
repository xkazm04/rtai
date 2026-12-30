extends GutTest
## n45 told-down: in a boss fight Rivet's health card, the ink that waits until he is seen to
## fall, and the line once he is back. Off by default, never on a wave's boss.

const SCREEN: Vector2 = Vector2(1422, 800)  # what 1280x720 and 1920x1080 both draw on

var _args: PackedStringArray


func before_each() -> void:
	_args = TestStateGuard.launch_args()


func after_each() -> void:
	LaunchArgs.parse(_args)


func _hook(embedded: bool) -> BossHook:
	var hook: BossHook = BossHook.new()
	var spec: BossSpec = BossSpec.shipped(&"torque")
	hook.fight = BossFight.new(spec, RngRegistry.new(1).stream(spec.rng), Vector2.ZERO)
	hook.embedded = embedded
	return hook


func _mounted(switch: String, embedded: bool) -> int:
	LaunchArgs.parse(PackedStringArray([HudVitals.TOLD + "=" + switch]))
	var host: Node = autofree(Node.new())
	var stage: ArenaStage = ArenaStage.new(ArenaPlan.shipped(), ArenaStations.shipped())
	ToldDown.mount(host, stage, _hook(embedded), func() -> Transform2D: return Transform2D())
	var fade: float = ToldDown.FADE_IN_S if host.get_child_count() > 0 else DeathBeat.FADE_IN_S
	assert_eq(stage.death_beat.fade_in_s, fade)
	return host.get_child_count()


func test_only_a_boss_s_own_fight_has_it_and_only_with_the_switch() -> void:
	assert_eq(_mounted("off", false), 0)
	assert_eq(_mounted("on", true), 0, "a wave's boss")
	assert_eq(_mounted("on", false), 1)


func test_the_ink_comes_later_and_he_lies_as_long() -> void:
	var was: DeathBeat = DeathBeat.of(CombatTuning.shipped())
	var told: DeathBeat = DeathBeat.of(CombatTuning.shipped())
	told.fade_in_s = ToldDown.FADE_IN_S
	var clear: Vector2i = Vector2i.ZERO
	for i: int in was.beat_ticks:
		assert_eq(was.holding(false), told.holding(false), "tick %d" % i)
		if was.dead_ticks > 0:
			clear += Vector2i(int(was.veil() == 0.0), int(told.veil() == 0.0))
	assert_eq(clear.y - clear.x, CombatTuning.ticks(DeathBeat.FADE_IN_S - ToldDown.FADE_IN_S))
	assert_eq(told.since_respawn, 0)


func test_the_line_says_what_became_of_the_boss() -> void:
	assert_eq(ToldLine.key(0.4, 1.0), ToldLine.WHOLE_KEY)
	assert_eq(ToldLine.key(0.4, 0.66), ToldLine.MARK_KEY)
	assert_eq(ToldLine.key(0.4, 0.4), ToldLine.FELL_KEY)
	for id: StringName in [ToldLine.WHOLE_KEY, ToldLine.MARK_KEY, ToldLine.FELL_KEY]:
		assert_ne(Loc.t(id), String(id), "it has words")


func test_a_fall_starts_the_line_once_and_it_goes() -> void:
	var line: ToldLine = autofree(ToldLine.new())
	var deaths: Array[int] = [2]
	line.deaths_of = func() -> int: return deaths[0]
	line.step(1)
	assert_eq(line.alpha(), 0.0, "deaths before it came are not its own")
	deaths[0] = 3
	line.step(1)
	line.step(CombatTuning.ticks(ToldLine.IN_S) + 1)
	assert_almost_eq(line.alpha(), 1.0, 0.001)
	line.step(0)
	assert_almost_eq(line.alpha(), 1.0, 0.001, "a paused fight holds it")
	line.step(CombatTuning.ticks(ToldLine.SHOW_S))
	assert_eq(line.alpha(), 0.0)


func test_line_card_and_boss_bar_keep_apart() -> void:
	var font: Font = ThemeDB.fallback_font
	var card: Rect2 = VitalsCard.rect(SCREEN.y)
	var bar: Rect2 = BossBar.whole_of(BossBar.bar_rect(SCREEN, 0.0), 60.0, true)
	var strip: GhostFormLayout = GhostFormLayout.new()
	var souls: Rect2 = Rect2(0.0, SCREEN.y - 160.0, strip.margin + strip.card_w(4) + 12.0, 160.0)
	assert_false(card.intersects(bar))
	for id: StringName in [ToldLine.WHOLE_KEY, ToldLine.MARK_KEY, ToldLine.FELL_KEY]:
		var w: float = font.get_string_size(Loc.t(id), 0, -1, ToldLine.FONT_PX).x
		var box: Rect2 = ToldLine.box(SCREEN, w)
		assert_gte(box.size.x, w + ToldLine.TEXT_AT.x, "the words fit: %s" % id)
		var paper: Rect2 = HudView.paper_of(box)
		assert_true(Rect2(Vector2.ZERO, SCREEN).encloses(paper), "on the screen")
		for other: Rect2 in [card, bar, souls]:
			assert_false(paper.intersects(other), "%s clear of %s" % [id, other])


func test_the_bar_reads_right_way_round_only_with_the_switch() -> void:
	var hurt: Fighter = Fighter.new()
	hurt.max_hp = 100.0
	hurt.hp = 20.0
	for on: bool in [false, true]:
		LaunchArgs.parse(PackedStringArray(["%s=%s" % [HudVitals.TOLD, "on" if on else "off"]]))
		var v: HudVitals = autofree(HudVitals.new())
		v.enter_city(v.tick_of, v.under_of, false)
		v.rivet_of = func() -> Fighter: return hurt
		assert_eq(v.strong, on)
		assert_eq(v.least_alpha(), HudVitals.LOW_A if on else 0.0, "badly hurt")
