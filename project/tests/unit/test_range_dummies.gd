extends GutTest
## n36 testmenu: the shooting range's dummies (RangeDummies over RangeYard): every kind stands on
## its post, never moves or fires, respawns after a death, turns front/rear, and the readout
## (RangePost / RangeRead) reports the damage, the type, the read and the time to kill.

var yard: RangeYard
var dummies: RangeDummies


func before_all() -> void:
	TranslationServer.add_translation(preload("res://data/loc/en.po"))


func before_each() -> void:
	var run: GauntletRun = GauntletRun.new()
	run.controls = &"wheel"
	run.seed = 1
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	yard = RangeYard.open_range(bus, data, run)
	dummies = RangeDummies.new()
	yard.stage.hooks.append(dummies)
	dummies.setup(yard.stage, yard.world.context())


func after_each() -> void:
	yard.close()


func _post(kind: StringName) -> RangePost:
	for post: RangePost in dummies.posts:
		if post.kind == kind:
			return post
	return null


func _hit(post: RangePost, amount: float, weapon: StringName) -> void:
	var arena: CombatArena = yard.stage.arena
	arena.hit_dir = -post.fighter.facing
	arena.damage(post.fighter, amount, arena.rivet.id, weapon)


func test_humans_stand_north_robots_south_inside_the_rig_bubble() -> void:
	var roster: EnemyRoster = yard.stage.arena.squad_ai.pit.roster
	assert_eq(dummies.posts.size(), roster.archetypes.size())
	assert_eq(dummies.posts[0].kind, &"patrol_cop")
	assert_eq(dummies.posts[-1].kind, &"war_machine")
	for i: int in dummies.posts.size():
		var post: RangePost = dummies.posts[i]
		var robot: bool = roster.archetypes[post.kind].body == &"robot"
		assert_eq(post.at.y, RangeDummies.ROW_Y_M * (1.0 if robot else -1.0), String(post.kind))
		assert_eq(post.fighter.pos, post.at)
		assert_lt(
			post.at.length(), CharacterRigs.RADIUS_M - 1.0, "%s drawn as a full rig" % post.kind
		)
		if i > 0 and dummies.posts[i - 1].at.y == post.at.y:
			assert_gt(post.at.x - dummies.posts[i - 1].at.x, RangeDummies.SPACING_M - 0.001)


func test_dummies_hold_their_posts_and_never_fire() -> void:
	yard.stage.arena.rivet.pos = Vector2(0, -2)
	var hp: float = yard.stage.arena.rivet.hp
	for i: int in 240:
		yard.step()
	for post: RangePost in dummies.posts:
		assert_true(post.fighter.pos.distance_to(post.at) < 0.001, String(post.kind))
	assert_eq(yard.stage.arena.rivet.hp, hp, "no dummy hurt Rivet")
	assert_eq(yard.stage.arena.shots.size(), 0)


func test_dummies_turn_to_face_rivet_and_toggle_to_their_back() -> void:
	var arena: CombatArena = yard.stage.arena
	arena.rivet.pos = Vector2(0, 0)
	arena.rivet.facing = Vector2.UP
	for i: int in 60:
		yard.step()
	arena.rivet.facing = Vector2.UP
	var post: RangePost = dummies.aimed()
	assert_not_null(post)
	var to: Vector2 = post.fighter.pos.direction_to(arena.rivet.pos)
	assert_gt(post.fighter.facing.dot(to), 0.99, "faces Rivet")
	assert_true(dummies.toggle_aimed())
	for i: int in 60:
		yard.step()
	assert_lt(post.fighter.facing.dot(to), -0.99, "back turned")
	dummies.toggle_all()
	assert_true(dummies.posts.all(func(p: RangePost) -> bool: return p.rear))
	dummies.toggle_all()
	assert_false(dummies.posts.any(func(p: RangePost) -> bool: return p.rear))


func test_readout_names_damage_type_read_and_side() -> void:
	DamageResist.mode = &"on"
	var shield: RangePost = _post(&"shield_robot")
	yard.step()
	var hp: float = shield.fighter.hp
	var plasma: StringName = &"plasma_rifle"
	_hit(shield, 1.0, plasma)
	yard.step()
	var k: float = DamageResist.k(&"shield_robot", DamageTypes.of_weapon(plasma))
	assert_almost_eq(shield.last_damage, hp - shield.fighter.hp, 0.0001)
	assert_almost_eq(shield.last_damage, k, 0.0001, "plasma skips the plate: 1 x resist")
	assert_eq(shield.last_type, &"plasma")
	assert_eq(shield.last_rating, TypeHint.EFFECTIVE)
	assert_gt(shield.last_bearing, 0.99, "struck in the face")
	_hit(shield, 1.0, &"pistol")
	yard.step()
	assert_eq(shield.last_rating, TypeHint.POOR, "pierce into the front plate")
	assert_almost_eq(shield.last_damage, 0.2 * 0.6, 0.0001)
	DamageResist.mode = &""


func test_kill_reads_time_to_kill_then_a_fresh_dummy_stands() -> void:
	var cop: RangePost = _post(&"patrol_cop")
	yard.step()
	var first: Fighter = cop.fighter
	_hit(cop, 0.4, &"pistol")
	for i: int in 30:
		yard.step()
	_hit(cop, 5.0, &"pistol")
	yard.step()
	assert_false(first.alive())
	assert_almost_eq(cop.last_ttk_s, 30.0 * SimClock.TICK_DT, 0.0001)
	assert_eq(cop.last_kill_hits, 2)
	assert_true(cop.last_lethal, "the killing hit reads as at least the hp it took")
	assert_eq(RangeRead.lines(cop)[1].get_slice(" ", 0), "%.2f+" % cop.last_damage)
	for i: int in RangeDummies.RESPAWN_TICKS - 1:
		yard.step()
	assert_eq(cop.fighter, first, "still lying there")
	yard.step()
	assert_ne(cop.fighter, first)
	assert_true(cop.fighter.alive())
	assert_eq(cop.fighter.pos, cop.at)
	assert_eq(cop.fighter.archetype, &"patrol_cop")
	assert_almost_eq(cop.last_ttk_s, 0.5, 0.0001, "the readout survives the respawn")
	assert_true(yard.stage.arena.hostiles.has(first))
	for i: int in RangeDummies.CORPSE_TICKS - RangeDummies.RESPAWN_TICKS:
		yard.step()
	assert_false(yard.stage.arena.hostiles.has(first), "the corpse is cleared")


func test_lines_read_the_post() -> void:
	var post: RangePost = RangePost.new(&"robot_thug", Vector2.ZERO)
	assert_eq(Array(RangeRead.lines(post)), ["Robot thug"])
	post.last_damage = 2.4
	post.last_type = &"rend"
	post.last_rating = TypeHint.EFFECTIVE
	post.last_bearing = -1.0
	post.last_ttk_s = 1.25
	post.last_kill_hits = 4
	post.rear = true
	assert_eq(
		Array(RangeRead.lines(post)),
		[
			"Robot thug  (back turned)",
			"2.40 rend, rear",
			"EFFECTIVE",
			"killed in 1.25 s, 4 hits",
		]
	)
	post.last_kill_hits = 1
	post.last_lethal = true
	assert_eq(RangeRead.lines(post)[1], "2.40+ rend, rear")
	assert_eq(RangeRead.lines(post)[3], "killed by one hit")


func test_a_pause_in_the_hits_restarts_the_kill_clock() -> void:
	var post: RangePost = RangePost.new(&"robot_thug", Vector2.ZERO)
	var h: Fighter = Fighter.make(Fighter.Kind.GUARD, 1, Vector2.ZERO, 3.0)
	post.stand(h)
	var read: Callable = func(_f: Fighter, _w: StringName, _d: Vector2) -> int: return 0
	post.note(&"pistol", Vector2.UP)
	h.hp = 2.0
	assert_false(post.settle(10, read))
	post.note(&"pistol", Vector2.UP)
	h.hp = 1.0
	assert_false(post.settle(10 + RangePost.GAP_TICKS + 1, read))
	post.note(&"plasma_sword", Vector2.UP)
	h.hp = 0.0
	assert_true(post.settle(10 + RangePost.GAP_TICKS + 31, read))
	assert_almost_eq(post.last_ttk_s, 30.0 * SimClock.TICK_DT, 0.0001)
	assert_eq(post.last_kill_hits, 2)
	assert_eq(post.last_damage, 1.0)
	assert_eq(post.last_type, &"plasma")
	assert_true(post.last_lethal)
	assert_true(post.due(10 + RangePost.GAP_TICKS + 31 + 150, 150))
