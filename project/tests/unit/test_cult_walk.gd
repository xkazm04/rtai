extends GutTest
## KronkCult (n45 --cult-walk-n45): a cultist's standing boot does not slide, he turns with his way,
## his tell is his longest outline, beaten he lies; and with the switch off none of it is there.

const AROUND: int = 8


func before_each() -> void:
	ViewMode.select("tilt")


func after_each() -> void:
	ViewMode.select("top")
	KronkCult.forced = -1


func _way(i: int) -> Vector2:
	return Vector2.from_angle(TAU * i / AROUND)


func _fight(state: BossFight.State, t: int, facing: Vector2) -> BossFight:
	var spec: BossSpec = BossSpec.shipped(&"kronk_cultist")
	var f: BossFight = BossFight.new(spec, RngRegistry.new(3).stream(spec.rng), Vector2.ZERO)
	f.body.id = BossAdds.FIRST_ID
	f.body.facing = facing
	f.attack = spec.attacks[&"swipe"]
	f.state = state
	f.t = t
	return f


func _man(f: BossFight, ticks: int) -> KronkCultFigure:
	var man: KronkCultFigure = KronkCultFigure.new()
	for beat: int in ticks:
		man.step(f, beat, 1)
	return man


## The drawing's box on the screen (px), the chain and the shadow left out; an arm is the line from
## its shoulder to its tip (the box of a slanting picture has empty corners).
func _outline(man: KronkCultFigure) -> Rect2:
	var k: float = KronkCultFigure.TALL / KronkCultMarks.TALL
	var box: Rect2 = Rect2()
	for p: KronkCultFigure.Part in man.parts(Vector2.ZERO):
		if p.piece == &"chain":
			continue
		var own: Rect2 = Rect2(-KronkCultMarks.PIVOT[p.piece], KronkCultMarks.BOX[p.piece].size)
		if p.piece in [&"hook", &"fist", &"leg"]:
			own = Rect2(0.0, 0.0, own.end.x, 0.01)
		var on: Rect2 = p.xf.scaled_local(Vector2(k, k)) * own
		box = on if box.size == Vector2.ZERO else box.merge(on)
	return Rect2(box.position, KronkCultFigure.screen(box.size))


func test_the_switch_makes_them() -> void:
	var view: KronkBodyView = autofree(KronkBodyView.new())
	var ground: Node2D = autofree(Node2D.new())
	KronkCult.forced = 0
	assert_null(KronkCult.attach(view, ground))
	assert_eq(ground.get_child_count() + view.get_child_count(), 0, "off: nothing is touched")
	KronkCult.forced = 1
	assert_not_null(KronkCult.attach(view, ground))


func test_a_standing_boot_does_not_slide_at_any_pace_or_side() -> void:
	for i: int in AROUND:
		for mps: float in [0.8, 2.0, 3.4, 4.4]:
			var f: BossFight = _fight(BossFight.State.IDLE, 0, _way(i))
			var man: KronkCultFigure = KronkCultFigure.new()
			var was: Array[Vector2] = []
			var stood: Array[bool] = [false, false]
			var slid: float = 0.0
			for beat: int in 150:
				f.body.pos += _way(i) * mps * SimClock.TICK_DT
				man.step(f, beat, 1)
				var now: Array[Vector2] = man.soles(f.body.pos)
				for s: int in 2:
					var stands: bool = man.feet.swing != s
					if stands and stood[s]:
						slid += now[s].distance_to(was[s])
					stood[s] = stands
				was = now
			assert_lt(slid, 0.01, "side %d at %.1f m/s" % [i, mps])
			assert_gt(man.feet.steps, 3, "and he steps")


func test_he_stays_over_his_boots() -> void:
	var f: BossFight = _fight(BossFight.State.IDLE, 0, Vector2.RIGHT)
	var man: KronkCultFigure = KronkCultFigure.new()
	var most: float = KronkCultFigure.TALL * 0.45 / BossView.INK_PX_PER_M  # under half his height
	for beat: int in 400:
		f.body.pos += Vector2.from_angle(float(beat) * 0.02) * 3.4 * SimClock.TICK_DT
		f.body.facing = Vector2.from_angle(float(beat) * 0.02)
		man.step(f, beat, 1)
		for at: Vector2 in man.feet.at:
			assert_lt(at.distance_to(f.body.pos), most)


func test_he_shows_the_side_he_goes_to() -> void:
	var seen: Array[int] = []
	for way: Vector2 in [Vector2.DOWN, Vector2.RIGHT, Vector2.UP]:
		seen.append(_man(_fight(BossFight.State.IDLE, 0, way), 2).column())
	assert_eq(seen, [0, 2, 4] as Array[int])
	assert_true(_man(_fight(BossFight.State.IDLE, 0, Vector2.LEFT), 2).mirrored())


func test_the_tell_is_the_tallest_and_the_spent_the_smallest() -> void:
	var windup: int = BossSpec.shipped(&"kronk_cultist").attacks[&"swipe"].windup
	for i: int in AROUND:
		var tell: Rect2 = _outline(_man(_fight(BossFight.State.WINDUP, windup - 6, _way(i)), 30))
		var cue: int = windup - ConductorRules.shipped().boss_cue  # BossBeat holds him here
		var waits: Rect2 = _outline(_man(_fight(BossFight.State.WINDUP, cue, _way(i)), 30))
		var walks: Rect2 = _outline(_man(_fight(BossFight.State.IDLE, 0, _way(i)), 30))
		var spent: Rect2 = _outline(_man(_fight(BossFight.State.RECOVER, 25, _way(i)), 30))
		var down: Rect2 = _outline(_man(_fight(BossFight.State.DEFEATED, 0, _way(i)), 60))
		assert_gt(tell.size.y, waits.size.y * 1.1, "side %d: who waits is smaller" % i)
		assert_gt(tell.size.y, walks.size.y * 1.2, "side %d" % i)
		assert_lt(spent.size.y, walks.size.y * 0.85, "side %d: spent he is low" % i)
		assert_lt(down.size.y, walks.size.y * 0.6, "side %d: beaten he lies" % i)


func test_the_blow_goes_at_rivet() -> void:
	for i: int in AROUND:
		var man: KronkCultFigure = _man(_fight(BossFight.State.ACTIVE, 5, _way(i)), 20)
		var hook: Vector2 = man.pose.hand(KronkCultPose.HOOK_X)
		assert_almost_eq(hook.angle_to(KronkCultFigure.screen(_way(i))), 0.0, 0.05, "side %d" % i)


func test_he_falls_the_way_he_was_hit_and_is_gone_in_the_end() -> void:
	var f: BossFight = _fight(BossFight.State.DEFEATED, 0, Vector2.RIGHT)
	f.body.hurt_dir = Vector2.LEFT
	assert_eq(_man(f, 40)._over, -1.0)
	assert_eq(_man(f, 40).alpha(), 1.0)
	assert_eq(_man(f, KronkCultFigure.LIES + KronkCultFigure.FADE + 2).alpha(), 0.0)
