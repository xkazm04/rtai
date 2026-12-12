extends GutTest

var _f: BossFight


func before_each() -> void:
	var spec: BossSpec = BossSpec.shipped(&"torque")
	var rng: RngRegistry = RngRegistry.new(11)
	_f = BossFight.new(spec, rng.stream(spec.rng), Vector2(3.0, 4.5))
	_f.brain = BossBrain.new(_f, rng.stream(&"pose"))
	_f.start()


func test_one_eight_tick_flash_starts_at_a_real_commit_never_a_feint() -> void:
	for id: StringName in _f.spec.attacks:
		var a: BossAttack = _f.spec.attacks[id]
		_f.begin(a, Vector2(5, 4.5))
		_f.t = a.windup - a.lock
		assert_eq(TorqueGlint.pulse(_f), 0.0, "still tracking")
		_f.locked = true
		var strength: float = 0.0 if id == &"feint" else 1.0
		assert_eq(TorqueGlint.pulse(_f), strength, String(id))
		_f.t += 4
		assert_eq(TorqueGlint.pulse(_f), 0.5 * strength)
		_f.t += 4
		assert_eq(TorqueGlint.pulse(_f), 0.0)
		_f.state = BossFight.State.ACTIVE
		_f.t = 0
		assert_eq(TorqueGlint.pulse(_f), 0.0)


func test_all_twenty_sockets_land_on_opaque_metal() -> void:
	var art: Image = Image.load_from_file(ProjectSettings.globalize_path(TorqueGlint.SHEET))
	assert_eq(art.get_size(), Vector2i(1900, 1024))
	assert_eq(TorqueGlint.TIPS.size(), 20)
	for i: int in TorqueGlint.TIPS.size():
		var offset: Vector2i = Vector2i((i % 5) * 380, floori(float(i) / 5.0) * 256)
		var pos: Vector2i = offset + Vector2i(TorqueGlint.TIPS[i])
		assert_gte(art.get_pixelv(pos).a, 0.95, "metal tip %d" % i)


func test_flash_stays_on_the_mirrored_rear_arm_after_a_lean_and_turn() -> void:
	var card: TorqueCard = autofree(TorqueCard.new())
	var missing: Vector2 = Vector2.INF
	assert_eq(TorqueGlint.tip(card, missing), missing)
	card.pose.sheets = TorqueWardrobe.dressed(CastCards.shipped().lookup(TorqueCard.ID, "p55"))
	for face: Vector2 in [Vector2.LEFT, Vector2.RIGHT]:
		_f.body.facing = face
		_f.begin(_f.spec.attacks[&"cross"], _f.body.pos + face * 2.0)
		_f.t = 10
		_f.locked = true
		card.update_boss(_f, _f.moves as TorqueMoves)
		assert_eq(card.frame_coords, Vector2i(2, 0))
		assert_eq(card.flip_h, face == Vector2.LEFT)
		var tip_x: float = 307.0 if face == Vector2.LEFT else 73.0
		var expected: Vector2 = card.transform * (card.offset + Vector2(tip_x, 58))
		assert_eq(TorqueGlint.tip(card, missing), expected)
	card.visible = false
	assert_eq(TorqueGlint.tip(card, missing), missing)


func test_legacy_has_no_plant_flash() -> void:
	_f.begin(_f.spec.attacks[&"hook"], Vector2.ZERO)
	_f.t = _f.attack.windup - _f.attack.lock
	_f.locked = true
	assert_eq(TorqueGlint.pulse(_f), 1.0)
	_f.brain = null
	assert_eq(TorqueGlint.pulse(_f), 0.0)
