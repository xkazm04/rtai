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


func test_figure_top_reads_the_card_not_the_sim_point() -> void:
	var img: Image = Image.create(16, 40, false, Image.FORMAT_RGBA8)
	var card: Sprite2D = Sprite2D.new()
	card.texture = ImageTexture.create_from_image(img)
	card.centered = false
	card.offset = Vector2(-8.0, -40.0)  # foot row at the origin, as a cast card stands
	card.position = Vector2(100.0, 200.0)
	add_child_autofree(card)
	var top: Vector2 = FigureTop.figure_top(card)
	var up: float = 40.0 * FigureTop.CELL_TOP
	assert_almost_eq(top, Vector2(100.0, 200.0 - up), Vector2(1e-3, 1e-3), "near the cell's top")
	card.scale = Vector2(-2.0, 2.0)  # mirrored and drawn twice as tall
	top = FigureTop.figure_top(card)
	assert_almost_eq(top, Vector2(100.0, 200.0 - 2.0 * up), Vector2(1e-3, 1e-3), "scaled, mirrored")


func test_bar_rect_tail_and_tick_step() -> void:
	var r: Rect2 = EnemyBars.rect_of(Vector4(100.0, 200.0, 100.0, 260.0), 8.0)
	assert_eq(r, Rect2(77.0, 190.0, 46.0, 5.0), "46 px wide, its bottom 5 px over the head")
	r = EnemyBars.rect_of(Vector4(100.4, 200.0, 0.0, 0.0), 1.0)
	assert_eq(r.position, Vector2(89.0, 190.0), "whole px")
	assert_almost_eq(EnemyBars.tail_after(1.0, 0.5, 10), 1.0 - 0.27, 1e-6, "slides down")
	assert_almost_eq(EnemyBars.tail_after(0.6, 0.5, 10), 0.5, 1e-6, "never below the fill")
	assert_almost_eq(EnemyBars.tail_after(0.8, 0.5, 0), 0.8, 1e-6, "a held frame holds it")
	assert_eq(EnemyBars.ticks_since(105, -1), 0, "the first frame steps nothing")
	assert_eq(EnemyBars.ticks_since(105, 100), 5)
	assert_eq(EnemyBars.ticks_since(105, 105), 0, "hit-stop")
	assert_eq(EnemyBars.ticks_since(300, 100), 10, "a long pause catches up at most 10")
	assert_eq(EnemyBars.ticks_since(90, 100), 0, "never backwards")
	assert_almost_eq(EnemyBars.width_px(1.0e6), EnemyBars.MAX_W, 1e-4, "capped")
	assert_almost_eq(EnemyBars.width_px(0.2), EnemyBars.MIN_W, 1e-4)
