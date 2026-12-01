extends GutTest
## n36 hudfx: CombatArena.damaged carries the hp a hit took; the damage numbers merge a stream and
## pop a kill; the enemy bar rule; Rivet's red tone and hurt kick; the settings gate.

var arena: CombatArena
var squad: ArenaSquad
var victims: Array[Fighter] = []
var amounts: Array[float] = []
var weapons: Array[StringName] = []
var ats: Array[Vector2] = []
var ks: Array[float] = []


func before_each() -> void:
	DamageResist.mode = &"on"
	var rng: RandomNumberGenerator = RngRegistry.new(7).stream(&"combat")
	arena = CombatArena.new(CombatTuning.shipped(), Events, rng)
	arena.guard_map = GuardRouteMap.new(Rect2(-30, -30, 60, 60), [], null, 0.45)
	squad = ArenaSquad.new(arena.guard_map)
	arena.squad_ai = squad
	for list: Array in [victims, amounts, weapons, ats, ks]:
		list.clear()
	@warning_ignore("return_value_discarded")
	arena.damaged.connect(_record)


func after_each() -> void:
	DamageResist.mode = &""


func _record(v: Fighter, amount: float, weapon: StringName, at: Vector2, k: float) -> void:
	victims.append(v)
	amounts.append(amount)
	weapons.append(weapon)
	ats.append(at)
	ks.append(k)


func _foe(kind: StringName) -> Fighter:
	var f: Fighter = squad.spawn_member(arena, Vector2.ZERO, kind)
	f.pos = Vector2(1.0, 0.0)
	f.brain_owned = true
	f.facing = Vector2.RIGHT  # hit from the left: its back, no front plate
	arena.hit_dir = Vector2.RIGHT
	arena.hit_at = f.pos
	return f


func test_damaged_carries_the_hp_actually_lost() -> void:
	var thug: Fighter = _foe(&"robot_thug")
	var before: float = thug.hp
	arena.damage(thug, 1.0, arena.rivet.id, &"pistol")
	assert_eq(amounts.size(), 1)
	assert_almost_eq(amounts[0], before - thug.hp, 1e-6, "amount = hp lost")
	assert_almost_eq(amounts[0], 0.85, 1e-5, "after the pierce resist")
	assert_almost_eq(ks[0], 0.85, 1e-5, "k = the scale the hit took")
	assert_eq(weapons[0], &"pistol")
	assert_eq(ats[0], Vector2(1.0, 0.0), "where it landed")
	var left: float = thug.hp
	arena.damage(thug, 100.0, arena.rivet.id, &"katana")
	assert_false(thug.alive())
	assert_almost_eq(amounts[1], left, 1e-6, "a kill takes what was left, not the overkill")
	arena.damage(thug, 1.0, arena.rivet.id, &"pistol")
	assert_eq(amounts.size(), 2, "a dead body takes nothing and emits nothing")


func test_rivet_hit_emits_with_his_loss() -> void:
	var before: float = arena.rivet.hp
	arena.damage(arena.rivet, 7.5, 99, &"rifle")
	assert_eq(amounts.size(), 1)
	assert_same(victims[0], arena.rivet)
	assert_almost_eq(amounts[0], before - arena.rivet.hp, 1e-6)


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


func test_bar_rule_and_width() -> void:
	var cop: Fighter = Fighter.make(Fighter.Kind.GUARD, 3, Vector2.ZERO, 1.0)
	assert_false(EnemyBars.shows(cop), "a 1 hp human at full: no bar (always full: noise)")
	cop.hp = 0.4
	assert_true(EnemyBars.shows(cop), "a hurt one shows")
	cop.hp = 0.0
	assert_false(EnemyBars.shows(cop), "the dead show none")
	var riot: Fighter = Fighter.make(Fighter.Kind.GUARD, 4, Vector2.ZERO, 2.0)
	assert_true(EnemyBars.shows(riot), "a 2 hp kind shows at full")
	riot.brain_owned = true
	assert_false(EnemyBars.shows(riot), "an outside brain (a boss fight) keeps its own bar")
	var boss: Fighter = Fighter.make(Fighter.Kind.BOSS, 5, Vector2.ZERO, 30.0)
	assert_false(EnemyBars.shows(boss), "bosses keep their top bar")
	assert_almost_eq(EnemyBars.width_px(1.0), 22.0, 1e-4)
	assert_almost_eq(EnemyBars.width_px(2.0), 30.0, 1e-4)
	assert_almost_eq(EnemyBars.width_px(8.0), 46.0, 1e-4)
	assert_almost_eq(EnemyBars.width_px(26.0), 59.6034, 1e-3)
	assert_eq(EnemyBars.fill_of(0.29), Ink.VERMILION, "danger under 30 %")
	assert_eq(EnemyBars.fill_of(0.3), EnemyBars.FILL)


func test_red_tone_peaks_by_share_and_fades() -> void:
	assert_almost_eq(HitTone.peak_of(1.0, 100.0), 0.235, 1e-5)
	assert_almost_eq(HitTone.peak_of(10.0, 100.0), 0.37, 1e-5)
	assert_almost_eq(HitTone.peak_of(80.0, 100.0), HitTone.MAX_PEAK, 1e-5, "capped")
	assert_almost_eq(HitTone.alpha_at(0.3, 0), 0.1, 1e-5, "rises")
	assert_almost_eq(HitTone.alpha_at(0.3, HitTone.RISE_TICKS), 0.3, 1e-5, "peak")
	assert_eq(HitTone.alpha_at(0.3, HitTone.RISE_TICKS + HitTone.FADE_TICKS), 0.0, "gone")
	assert_eq(HitTone.alpha_at(0.3, -1), 0.0)
	var span_s: float = (HitTone.RISE_TICKS + HitTone.FADE_TICKS) * SimClock.TICK_DT
	assert_almost_eq(span_s, 0.383, 0.01, "about 0.35 s")
	var tone: HitTone = HitTone.new()
	var now: Array[int] = [100]
	tone.tick_of = func() -> int: return now[0]
	tone.hit(30.0, 100.0)
	now[0] = 110
	var fading: float = HitTone.alpha_at(tone.peak, 10)
	tone.hit(1.0, 100.0)
	assert_almost_eq(tone.peak, maxf(fading, 0.235), 1e-5, "a small hit never dims a big one")
	tone.free()


func test_hurt_kicks_by_share_once_a_tick_and_never_under_reduced_motion() -> void:
	var cam: FeelCam = FeelCam.attach(null, SimClock.new(), HitFeel.shipped())
	assert_eq(cam.offset_px(500, 1.0), Vector2.ZERO, "before: Rivet hurt moved nothing")
	assert_true(cam.hurt(5.0, 100.0, Vector2.RIGHT, 500))
	assert_false(cam.hurt(5.0, 100.0, Vector2.RIGHT, 500), "a shotgun's pellets kick once")
	assert_almost_eq(cam.offset_px(500, 1.0).x, FeelCam.hurt_px(0.05), 1e-4, "along the blow")
	assert_almost_eq(FeelCam.hurt_px(0.05), 4.5, 1e-5)
	assert_almost_eq(FeelCam.hurt_px(0.0), FeelCam.HURT_PX_MIN, 1e-5)
	assert_almost_eq(FeelCam.hurt_px(0.5), FeelCam.HURT_PX_MAX, 1e-5)
	assert_eq(cam.offset_px(500 + FeelCam.HURT_TICKS, 1.0), Vector2.ZERO, "eased back")
	cam.reduced_motion = true
	assert_false(cam.hurt(50.0, 100.0, Vector2.RIGHT, 600), "reduced motion: no kick")
	assert_eq(cam.offset_px(600, 1.0), Vector2.ZERO)


func test_the_settings_gate_numbers_and_the_tone() -> void:
	var o: CombatOverlays = CombatOverlays.new()
	o.settings = PlayerSettings.new()
	o.wire(arena, func() -> int: return 40, FigureTop.new(null))
	add_child_autofree(o)
	var thug: Fighter = _foe(&"robot_thug")
	arena.damage(thug, 1.0, arena.rivet.id, &"pistol")
	assert_eq(o.numbers.feed.live.size(), 1, "on: a number")
	arena.damage(arena.rivet, 10.0, 99, &"rifle")
	assert_gt(o.tone.peak, 0.0, "on: the tone")
	o.settings.damage_numbers = false
	o.settings.hit_reaction = false
	o.tone.peak = 0.0
	arena.damage(thug, 1.0, arena.rivet.id, &"katana")
	arena.damage(arena.rivet, 10.0, 99, &"rifle")
	assert_eq(o.numbers.feed.live[0].hits, 1, "off: no number fed")
	assert_eq(o.tone.peak, 0.0, "off: no tone")
	o.settings.enemy_bars = false
	o._process(0.0)
	assert_false(o.bars.visible or o.numbers.visible or o.tone.visible, "all three hidden")
