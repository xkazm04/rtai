extends GutTest
## n45 torque-walk (--torque-walk-n45): off a blow only drawings with both guns low, in a wind-up
## only drawings with an arm back; with the switch off every drawing is what it was.

var _f: BossFight
var _m: TorqueMoves
var _card: TorqueCard


func before_each() -> void:
	var spec: BossSpec = BossSpec.shipped(&"torque")
	var rng: RngRegistry = RngRegistry.new(11)
	_f = BossFight.new(spec, rng.stream(spec.rng), Vector2.ZERO)
	_f.brain = BossBrain.new(_f, rng.stream(&"pose"))
	_f.start()
	_m = _f.moves as TorqueMoves
	_m.phrase = TorquePhrase.new(_m.tuning, rng.stream(&"beat"))
	_m.squared_at = -1
	BossPoseFlag.forced = 1
	TorqueLowFists.forced = 1
	_card = autofree(TorqueCard.new())
	_card.pose.sheets = TorqueWardrobe.dressed(CastCards.shipped().lookup(TorqueCard.ID, "p55"))
	_card.size_k = _m.tuning.card_k * TorqueWardrobe.OWN_K


func after_each() -> void:
	BossPoseFlag.forced = -1
	TorqueLowFists.forced = -1


func _show() -> void:
	_card.update_boss(_f, _m)


func _sheet() -> String:
	return _card.texture.resource_path.get_file()


func _walks() -> bool:
	return _card.texture.resource_path == _card.pose.sheets.walk


## His body goes `by` metres a tick for `n` ticks; true when each frame showed the walk sheet.
func _travel(by: Vector2, n: int) -> bool:
	var ok: bool = true
	for i: int in n:
		_f._tick += 1
		_f.body.pos += by
		_show()
		ok = ok and _walks()
	return ok


func test_circling_backing_off_and_waiting_keep_the_guns_low() -> void:
	_f.body.facing = Vector2.UP
	_show()
	assert_true(_walks(), "he waits")
	assert_true(_travel(Vector2(0.05, 0), 40), "he circles")
	assert_true(_travel(Vector2(0, 0.05), 40), "he backs off")
	_m.phrase.hold = 18
	_f.t = 6
	_show()
	assert_true(_walks(), "the delayed beat")
	assert_gt(_card.tell.height, 1.05, "chest up, so it is not a plain walk")
	TorqueLowFists.forced = 0
	_show()
	assert_eq(_card.frame_coords.y, TorqueCard.TUCK, "off: the high guard")


func test_a_skip_keeps_his_boots_on_his_own_ground_point() -> void:
	_f.body.facing = Vector2.UP
	assert_true(_travel(Vector2(0, -0.03), 30), "a walk first")
	for i: int in 60:
		assert_true(_travel(Vector2(0.06, 0), 1))
		var x: float = _card.transform.origin.x - _f.body.pos.x * SimConst.PX_PER_M
		assert_lt(absf(x), 8.0, "the drawing goes where he goes")


## The cell a wind-up stands in from its first tick to its last, from the side and from behind.
func test_every_wind_up_draws_an_arm_back_until_the_blow() -> void:
	var own: Dictionary[StringName, int] = {
		&"jab": TorqueTells.Row.JAB,
		&"rivet_punch": TorqueTells.Row.PUNCH,
		&"lunge": TorqueTells.Row.LUNGE,
	}
	for id: StringName in [&"jab", &"cross", &"hook", &"lunge", &"rivet_punch"]:
		for face: Vector2 in [Vector2.RIGHT, Vector2.UP]:
			_f.body.facing = face
			_f.begin(_f.spec.attacks[id], face * 2.0)
			var drawn: bool = own.has(id) and not (id == &"lunge" and face == Vector2.UP)
			for t: int in [0, 9, _f.attack.windup - 4, _f.attack.windup - 1]:
				_f.t = t
				_f.locked = _f.tell_left() <= _f.attack.lock
				_show()
				var at: String = "%s at %d" % [id, t]
				assert_eq(_sheet(), "torque_tells.png" if drawn else "robot_thug_attack.png", at)
				assert_eq(_card.frame_coords.y, own[id] if drawn else TorqueCard.REAR, at)
				if drawn and t <= 9 and face == Vector2.RIGHT:
					var tip: Vector2 = TorqueGlint.tip(_card, Vector2.INF)
					assert_lt(tip.x, _f.body.pos.x * SimConst.PX_PER_M + 12.0, "%s behind" % at)


func test_off_nothing_of_the_new_sheet_shows() -> void:
	TorqueLowFists.forced = 0
	for id: StringName in [&"jab", &"lunge", &"rivet_punch"]:
		_f.begin(_f.spec.attacks[id], Vector2(2, 0))
		_f.t = 9
		_show()
		assert_eq(_sheet(), "robot_thug_attack.png")
		assert_ne(_card.frame_coords.y, TorqueCard.REAR)


func test_after_a_blow_he_is_spent_and_then_stands() -> void:
	_f.begin(_f.spec.attacks[&"rivet_punch"], Vector2(2, 0))
	_f.state = BossFight.State.RECOVER
	_f.t = 10
	_show()
	assert_eq(_sheet(), "torque_acts.png")
	assert_eq(_card.frame_coords.y, int(TorqueActs.Act.STRUCK))
	_f.t = _f.attack.recovery - 1
	_show()
	assert_true(_walks())


func test_a_hit_he_turns_on_his_forearms_still_shows_the_guard() -> void:
	_m.ward.turn_tick = _f.now()
	_show()
	assert_eq(_sheet(), "torque_tells.png")
	assert_eq(_card.frame_coords.y, int(TorqueTells.Row.GUARD))
	TorqueLowFists.forced = 0
	_show()
	assert_eq(_card.frame_coords.y, TorqueCard.TUCK, "off: the tuck")


func test_a_hit_between_blows_throws_him_without_lifting_a_fist() -> void:
	_f.body.hurt_tick = _f.now()
	_f.body.hurt_dir = Vector2.RIGHT
	_show()
	assert_true(_walks(), "no flinch drawing: it holds an arm up")
	assert_gt(_card.tell.lean, 0.1, "his weight goes with the hit")
	TorqueLowFists.forced = 0
	_show()
	assert_eq(_sheet(), "robot_thug_hit.png", "off: the flinch as shipped")


func test_no_beat_of_the_reel_lifts_an_arm() -> void:
	assert_eq(TorqueLowFists.act(_f, _m, TorqueActs.Act.REEL_A), TorqueActs.Act.STUMBLE, "arm down")
	assert_eq(TorqueLowFists.act(_f, _m, TorqueActs.Act.REEL_B), TorqueActs.Act.REEL_B)
	assert_eq(TorqueLowFists.act(_f, _m, TorqueActs.Act.RECOIL), TorqueActs.Act.RECOIL)
