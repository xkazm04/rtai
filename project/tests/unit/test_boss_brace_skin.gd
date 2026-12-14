extends GutTest
## n40 bossart (--bossart-n40): the shared brace shows on the boss's body: dull iron while it is
## up (never over a window Rivet earned), and a hot flash each time a hit glances off it.


func after_each() -> void:
	BossArtN40.forced = -1


func _fight() -> BossFight:
	var spec: BossSpec = BossSpec.shipped(&"torque")
	var f: BossFight = BossFight.new(spec, RngRegistry.new(4).stream(spec.rng), Vector2.ZERO)
	f.start()
	@warning_ignore("return_value_discarded")
	f.step(500, Vector2(30, 0), 0.6)
	f.brain = BossBrain.new(f, RngRegistry.new(5).stream(&"brain"))
	var cfg: BossDefenceTable.Row = BossDefenceTable.shipped().rows.get(f.spec.id)
	f.brain.defence = BossDefence.new(cfg, f.body.id)
	return f


func test_the_brace_shows_except_in_a_window() -> void:
	var f: BossFight = _fight()
	f.state = BossFight.State.IDLE
	assert_false(BossBraceSkin.shown(f), "not braced")
	f.brain.defence.braced = true
	assert_true(BossBraceSkin.shown(f), "braced between blows")
	f.state = BossFight.State.WINDUP
	assert_true(BossBraceSkin.shown(f), "braced through his own tell")
	f.state = BossFight.State.DOWN
	f.down_ticks = f.t + 60
	assert_false(BossBraceSkin.shown(f), "down: a window, never iron")
	assert_false(BossBraceSkin.shown(null))


func test_a_glance_rings_then_settles() -> void:
	var f: BossFight = _fight()
	f.brain.defence.glanced = f.now()
	assert_eq(BossBraceSkin.ring_k(f), 1.0, "the tick it glanced")
	f.brain.defence.glanced = f.now() - BossBraceSkin.RING_HOLD - 1
	var mid: float = BossBraceSkin.ring_k(f)
	assert_true(mid > 0.0 and mid < 1.0, "easing out")
	f.brain.defence.glanced = f.now() - BossBraceSkin.RING_TICKS
	assert_eq(BossBraceSkin.ring_k(f), 0.0, "gone")
	f.brain.defence.raised = f.now()
	assert_eq(BossBraceSkin.ring_k(f), 1.0, "it rings as the brace comes up")


func test_iron_dulls_and_the_ring_brightens() -> void:
	assert_eq(BossBraceSkin.tint(0.0, 0.0), Color.WHITE, "off: his own colours")
	var iron: Color = BossBraceSkin.tint(1.0, 0.0)
	assert_lt(iron.r, 0.8, "dull")
	assert_lt(absf(iron.r - iron.b), 0.1, "iron, not a colour (blue is the police's)")
	assert_gt(BossBraceSkin.tint(1.0, 1.0).r, 1.2, "the ring is brighter than his own colours")


func test_off_nothing_is_mounted() -> void:
	BossArtN40.forced = 0
	var view: BossView = BossView.new()
	view.fight = _fight()
	BossBraceSkin.mount(view)
	assert_eq(view.get_child_count(), 0, "flag off: the n39 body")
	BossArtN40.forced = 1
	BossBraceSkin.mount(view)
	assert_eq(view.get_child_count(), 1)
	view.free()
