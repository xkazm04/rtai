extends GutTest
## --boss-brain: a landed blow throws Rivet (BossKnock, bosses.json `knock_m`), opt-in per row.

const DT: float = SimClock.TICK_DT


func _fight() -> BossFight:
	var spec: BossSpec = BossSpec.shipped(&"king")
	var f: BossFight = BossFight.new(spec, RngRegistry.new(5).stream(spec.rng), Vector2(10, 4))
	f.start(0)
	return f


func _rivet(at: Vector2) -> Fighter:
	return Fighter.make(Fighter.Kind.BOSS, 1, at, 100.0)


func test_a_row_without_the_key_throws_nobody() -> void:
	var f: BossFight = _fight()
	var rivet: Fighter = _rivet(f.body.pos + Vector2(3, 0))
	var k: BossKnock = BossKnock.new()
	f.attack = f.spec.attacks[&"coin_fan"]
	assert_eq(f.attack.knock_m, 0.0, "the old fan has no knock")
	k.step(f, rivet, null)
	f.landed = true
	rivet.hp -= 10.0
	var at: Vector2 = rivet.pos
	k.step(f, rivet, null)
	assert_eq(rivet.pos, at)
	var plain: StreamPeerBuffer = StreamPeerBuffer.new()
	k.write_state(plain)
	assert_eq(plain.get_size(), 0, "and hashes nothing")


func test_a_landed_blow_throws_him_along_the_aim_and_eases_out() -> void:
	var f: BossFight = _fight()
	var rivet: Fighter = _rivet(f.body.pos + Vector2(3, 0))
	var k: BossKnock = BossKnock.new()
	var a: BossAttack = f.spec.attacks[&"press_crush"]
	f.attack = a
	f.aim = Vector2.RIGHT
	k.step(f, rivet, null)
	f.landed = true
	rivet.hp -= a.damage
	var from: Vector2 = rivet.pos
	k.step(f, rivet, null)
	var first: float = rivet.pos.x - from.x
	assert_almost_eq(first, a.knock_m * 0.2, 0.0001, "a fifth of what is left each tick")
	for i: int in 60:
		k.step(f, rivet, null)
	assert_almost_eq(rivet.pos.x - from.x, a.knock_m, 0.02, "the row's metres in all")
	assert_eq(rivet.pos.y, from.y)
	assert_eq(k.thrown, 1, "one blow, one throw")
	var hashed: StreamPeerBuffer = StreamPeerBuffer.new()
	k.write_state(hashed)
	assert_eq(hashed.get_size(), 8, "once it has thrown him it is sim state")


func test_a_ring_throws_him_out_of_it() -> void:
	var f: BossFight = _fight()
	f.attack = f.spec.attacks[&"duel_slam"]
	f.origin = Vector2(20, 4)
	f.aim = Vector2.RIGHT
	var way: Vector2 = BossKnock.way(f, f.attack, Vector2(20, 2))
	assert_almost_eq(way.y, -1.0, 0.0001, "away from the ring's centre, whatever the aim")


func test_a_blocked_blow_throws_less_and_a_parried_one_not_at_all() -> void:
	assert_almost_eq(BossKnock.share(4.0, 20.0), BossKnock.SHARE_MIN, 0.0001, "the guard's chip")
	assert_almost_eq(BossKnock.share(20.0, 20.0), 1.0, 0.0001)
	var f: BossFight = _fight()
	var rivet: Fighter = _rivet(f.body.pos + Vector2(3, 0))
	var k: BossKnock = BossKnock.new()
	f.attack = f.spec.attacks[&"press_crush"]
	k.step(f, rivet, null)
	f.landed = true  # it struck, but the parry took it: no health lost
	var at: Vector2 = rivet.pos
	k.step(f, rivet, null)
	assert_eq(rivet.pos, at)
	assert_eq(k.thrown, 0)


func test_a_wall_stops_the_slide() -> void:
	var f: BossFight = _fight()
	var rivet: Fighter = _rivet(f.body.pos + Vector2(3, 0))
	var walls: ArenaWalls = ArenaWalls.new()
	walls.boxes.append(Rect2(rivet.pos + Vector2(0.3, -2.0), Vector2(1.0, 4.0)))
	var k: BossKnock = BossKnock.new()
	f.attack = f.spec.attacks[&"royal_charge"]
	f.aim = Vector2.RIGHT
	k.step(f, rivet, walls)
	f.landed = true
	rivet.hp -= 22.0
	var at: Vector2 = rivet.pos
	for i: int in 20:
		k.step(f, rivet, walls)
	assert_eq(rivet.pos, at, "he does not go through it")
	assert_eq(k.left, Vector2.ZERO)


func test_the_other_bosses_rows_carry_no_knock() -> void:
	for id: StringName in [&"servo", &"kronk", &"krump", &"torque"]:
		var spec: BossSpec = BossSpec.shipped(id)
		for a: BossAttack in spec.attacks.values():
			assert_eq(
				a.knock_m, 0.0, "%s %s: only a lane that asks for it gets the knock" % [id, a.id]
			)
