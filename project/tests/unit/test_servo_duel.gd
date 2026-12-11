extends GutTest
## Servo's duel (--boss-brain; ServoDuel, servo.json `duel`): with the flag off the row is today's;
## under the flag his phases are the rotor blows, every row keeps the owner's tell tiers, he closes
## in instead of backing off, a blade chain is answered with the spin, and the swarm call leads.

const RIVET_R: float = 0.6

var _rivet_hp: float = CombatTuning.shipped().rivet["hp"]
var _duel: ServoDuel = ServoDuel.shipped()


## Servo with the duel applied and a brain, as BossHook builds him under --boss-brain.
func _servo(seed_v: int, phase: int = 0) -> BossFight:
	var spec: BossSpec = BossSpec.shipped(&"servo")
	var reg: RngRegistry = RngRegistry.new(seed_v)
	var f: BossFight = BossFight.new(spec, reg.stream(spec.rng), spec.arena.boss_at)
	f.moves.bind(f, reg)
	var m: ServoMoves = f.moves as ServoMoves
	m.duel = ServoDuel.shipped()
	m.duel.apply(f)
	f.brain = BossBrain.new(f, reg.stream(spec.rng))
	f.start(phase)
	return f


func _steps(f: BossFight, from: int, ticks: int, at: Vector2) -> float:
	var taken: float = 0.0
	for i: int in ticks:
		taken += f.step(from + i, at, RIVET_R)
	return taken


func test_the_table_loads() -> void:
	assert_eq(_duel.errors, [] as Array[String])
	assert_eq(_duel.phases.size(), BossSpec.shipped(&"servo").phases.size())


func test_flag_off_the_row_is_todays() -> void:
	var shipped: BossSpec = BossSpec.shipped(&"servo")
	var reg: RngRegistry = RngRegistry.new(3)
	var f: BossFight = BossFight.new(
		BossSpec.shipped(&"servo"), reg.stream(shipped.rng), Vector2.ZERO
	)
	f.moves.bind(f, reg)
	assert_null((f.moves as ServoMoves).duel, "no duel without --boss-brain")
	assert_eq(f.spec.hp, shipped.hp)
	assert_eq(f.spec.stance, shipped.stance)
	for i: int in shipped.phases.size():
		assert_eq(f.spec.phases[i].attacks, shipped.phases[i].attacks)
		for id: StringName in shipped.phases[i].attacks:
			assert_false(_duel.phases[i].has(id), "%s is not a duel row" % id)


func test_the_duel_swaps_phases_hp_and_stance() -> void:
	var f: BossFight = _servo(3)
	assert_eq(f.spec.hp, _duel.hp)
	assert_eq(f.body.hp, _duel.hp)
	assert_eq(f.spec.stance, _duel.stance)
	for i: int in _duel.phases.size():
		assert_eq(f.spec.phases[i].attacks.size(), _duel.phases[i].size())
		for id: StringName in f.spec.phases[i].attacks:
			assert_true(f.spec.attacks.has(id), "duel row %s is in bosses.json" % id)


func test_every_duel_row_keeps_its_tier() -> void:
	var spec: BossSpec = _servo(3).spec
	var worst: float = maxf(ServoTuning.shipped().bomb_damage, ServoTuning.shipped().dive_damage)
	assert_lte(worst, 0.3 * _rivet_hp, "no parcel or dive over 30 %")
	for p: BossSpec.Phase in spec.phases:
		for id: StringName in p.attacks:
			var a: BossAttack = spec.attacks[id]
			var tell_s: float = a.windup * SimClock.TICK_DT
			assert_lte(a.damage, 0.3 * _rivet_hp, "%s: no hit over 30 %%" % id)
			assert_eq(a.lock, a.windup, "%s: the tell is fixed as it starts" % id)
			if a.tier == &"quick":
				assert_between(tell_s, 0.45, 0.6, "%s: a quick tell" % id)
				assert_lte(a.damage, 0.15 * _rivet_hp, "%s: a quick blow" % id)
				# n37: a quick row with no blow of its own (the break-off, the rack spit) has
				# nothing to block: what follows it carries its own tell
				var blow: bool = a.shape != BossAttack.Shape.NONE or a.damage > 0.0
				assert_true(
					a.blockable or a.parryable or not blow, "%s: blockable or parryable" % id
				)
			else:
				assert_eq(a.tier, &"heavy", "%s has a tier" % id)
				assert_gte(tell_s, 0.9, "%s: a heavy tell" % id)
			for next: StringName in a.follows:
				assert_true(spec.attacks.has(next), "%s chains into a real row" % id)


func test_every_exploit_has_an_answer_in_every_phase() -> void:
	var spec: BossSpec = _servo(3).spec
	var habits: Array[StringName] = [
		BossHabits.KITE,
		BossHabits.ORBIT,
		BossHabits.TURTLE,
		BossHabits.HIDE,
		BossHabits.HUG,
		BossHabits.ROLL_SPAM,
	]
	for p: BossSpec.Phase in spec.phases:
		for habit: StringName in habits:
			var answered: bool = false
			for id: StringName in p.attacks:
				answered = answered or spec.attacks[id].answers.get(habit, 0.0) > 0.0
			assert_true(answered, "phase %s answers %s" % [p.id, habit])


func test_same_seed_same_duel() -> void:
	assert_eq(_hash(6), _hash(6))


func _hash(seed_v: int) -> PackedByteArray:
	var f: BossFight = _servo(seed_v, 1)
	var taken: float = _steps(f, 0, 900, f.body.pos + Vector2(-6.0, 1.0))
	var out: StreamPeerBuffer = StreamPeerBuffer.new()
	f.write_state(out)
	f.brain.write_state(out)
	out.put_float(taken)
	return out.data_array
