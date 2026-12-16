extends GutTest
## ArenaRigs (dev flag --rigs) turns the arena's fighters into the cast rig feed: an armed fighter
## holds its gun out and aimed, a shot plays the SHOOT recoil, the dead lie down. Render only.


func _rigs(with_setup: bool = false) -> ArenaRigs:
	var r: ArenaRigs = ArenaRigs.new()
	autofree(r)
	autofree(r.rigs)
	# Only setup parents these two nodes. Feed-only tests own them directly.
	if not with_setup:
		autofree(r.rigs.pool())
		autofree(r.rigs.rest)
	return r


func _armed(id: int) -> Fighter:
	var f: Fighter = Fighter.make(Fighter.Kind.GUARD, id, Vector2(3.0, 4.0), 10.0)
	f.weapon = &"rifle"
	return f


func test_a_burst_round_is_a_shot() -> void:
	assert_true(ArenaRigs.fired(Vector2i(20, 3), Vector2i(20, 2)))


func test_a_burst_starting_is_not_yet_a_shot() -> void:
	assert_false(ArenaRigs.fired(Vector2i(0, 0), Vector2i(30, 3)))


func test_rivet_rearming_the_trigger_is_a_shot() -> void:
	assert_true(ArenaRigs.fired(Vector2i(0, 0), Vector2i(12, 0)))
	assert_false(ArenaRigs.fired(Vector2i(12, 0), Vector2i(11, 0)))


func test_armed_fighter_holds_the_gun_out_and_aimed() -> void:
	var r: ArenaRigs = _rigs()
	r._put(0, _armed(7), BodyPlan.Kind.COP)
	var f: RigFeed = r.rigs.feed
	assert_true(f.has_flag(0, RigFeed.Flag.GUN_OUT))
	assert_true(f.has_flag(0, RigFeed.Flag.AIMING))
	assert_eq(f.pos[0], Vector2(3.0, 4.0) * SimConst.PX_PER_M)


func test_a_shot_plays_the_recoil_once() -> void:
	var r: ArenaRigs = _rigs()
	var g: Fighter = _armed(7)
	r._put(0, g, BodyPlan.Kind.COP)
	g.burst_left = 2
	g.cooldown = 30  # the burst starts: no round yet
	r._put(0, g, BodyPlan.Kind.COP)
	assert_eq(r.rigs.feed.clip[0], RigClips.Clip.NONE)
	g.burst_left = 1
	r._put(0, g, BodyPlan.Kind.COP)
	assert_eq(r.rigs.feed.clip[0], RigClips.Clip.SHOOT)
	r._put(0, g, BodyPlan.Kind.COP)
	assert_eq(r.rigs.feed.clip[0], RigClips.Clip.NONE)


func test_the_dead_lie_down_and_do_not_shoot() -> void:
	var r: ArenaRigs = _rigs()
	var g: Fighter = _armed(7)
	r._put(0, g, BodyPlan.Kind.COP)
	g.hp = 0.0
	g.burst_left = 0
	g.cooldown = 40
	r._put(0, g, BodyPlan.Kind.COP)
	var f: RigFeed = r.rigs.feed
	assert_true(f.has_flag(0, RigFeed.Flag.DEAD))
	assert_true(f.has_flag(0, RigFeed.Flag.DOWN))
	assert_eq(f.clip[0], RigClips.Clip.NONE)


func test_wave_member_outside_rig_radius_keeps_one_drawn_body() -> void:
	var host: ArenaRigs = _rigs(true)
	var pit: ArenaPit = ArenaPit.new()
	var guard: Fighter = _armed(17)
	pit.standing.append(guard)
	var rigs: CharacterRigs = host.rigs
	add_child(rigs)
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	rigs.setup(World.build_context(bus, data, 7))
	host._put(0, guard, BodyPlan.Kind.COP)
	rigs.feed.looks[0] = ArenaSquadLooks.PATROL_LOOK
	rigs.feed.count = 1
	var cards: ArenaWaveCards = ArenaWaveCards.attach(rigs, pit.standing)
	assert_gt(cards.process_priority, rigs.process_priority, "read the current rig selection")
	for distance: float in [20.0, 0.0, 20.0]:
		rigs.focus = rigs.feed.pos[0] + Vector2.RIGHT * distance * SimConst.PX_PER_M
		for _tick: int in CharacterRigs.SELECT_EVERY:
			rigs.step_ticks(1)
			cards._process(0.0)
		var card: Sprite2D = cards.card_for(guard.id)
		assert_not_null(card.texture)
		assert_eq(card.is_visible_in_tree(), distance > CharacterRigs.RADIUS_M)
		assert_eq(rigs.rig_for(guard.id) != null, distance <= CharacterRigs.RADIUS_M)
		assert_eq(card.position, rigs.feed.pos[0])
	guard.hp = 0
	cards._process(0.0)
	assert_null(cards.card_for(guard.id))


func test_patrol_card_follows_the_first_stride_and_draws_at_body_height() -> void:
	var host: ArenaRigs = _rigs()
	host._put(0, _armed(17), BodyPlan.Kind.COP)
	var feed: RigFeed = host.rigs.feed
	feed.looks[0] = ArenaSquadLooks.PATROL_LOOK
	feed.vel[0] = Vector2.RIGHT * SimConst.PX_PER_M
	var card: ArenaWaveCards.Card = autofree(ArenaWaveCards.Card.new())
	var previous: ViewMode = ViewMode.shared()
	ViewMode.select("tilt")
	card.hide()
	card.pose(feed, 0)
	feed.pos[0].x += 0.375 * StreetQuestCards.STRIDE_M * SimConst.PX_PER_M
	card.pose(feed, 0)
	ViewMode._shared = previous
	assert_eq(card.frame_coords.y, 1)
	var cell: Vector2 = card.texture.get_size() / Vector2(card.hframes, card.vframes)
	assert_almost_eq(card.offset.y, -cell.y * StreetWalkerCards.FOOT_Y, 0.001)
	var height_m: float = cell.y * card.scale.y / SimConst.PX_PER_M
	assert_between(height_m, 1.75, 2.55, "two-metre patrol sheet with per-actor variation")


func test_a_rifle_kicks_harder_than_the_pistol() -> void:
	var r: ArenaRigs = _rigs()
	r.plan = ArenaPlan.shipped()
	assert_gt(r.plan.kick(&"assault-rifle"), r.plan.kick(&"gloria"))
	assert_eq(r.plan.kick(&"no-such-gun"), 1.0)
	var g: Fighter = _armed(7)
	g.weapon = &"assault-rifle"
	r._put(0, g, BodyPlan.Kind.COP)
	g.burst_left = 2
	g.cooldown = 30
	r._put(0, g, BodyPlan.Kind.COP)
	g.burst_left = 1
	r._put(0, g, BodyPlan.Kind.COP)
	assert_eq(r.rigs.feed.clip[0], RigClips.Clip.SHOOT)
	assert_almost_eq(r.rigs.feed.clip_arg[0], r.plan.kick(&"assault-rifle"), 0.001)
