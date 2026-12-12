extends GutTest
## n38 gap 1: with the floor zones hidden the pads tell what a parry can do. A blow no parry takes
## glows violet on both rims through its tell (ServoPad.hot); a parryable one glints cream on the
## pad that leads it from its lock (ServoPad.glint), both pads for the dash.

const RIVET_R: float = 0.6


func _servo() -> BossFight:
	var spec: BossSpec = BossSpec.shipped(&"servo")
	var reg: RngRegistry = RngRegistry.new(4)
	var f: BossFight = BossFight.new(spec, reg.stream(spec.rng), spec.arena.boss_at)
	f.moves.bind(f, reg)
	var m: ServoMoves = f.moves as ServoMoves
	m.duel = ServoDuel.shipped()
	m.duel.apply(f)
	f.brain = BossBrain.new(f, reg.stream(spec.rng))
	f.start(0)
	f.body.facing = Vector2.LEFT
	return f


## Runs `id`'s tell to `share` of its windup on a Rivet 3 m ahead; returns [right, left] pads.
func _pads(id: StringName, share: float) -> Array[ServoPad]:
	var f: BossFight = _servo()
	var a: BossAttack = f.spec.attacks[id]
	var at: Vector2 = f.body.pos + Vector2(-3.0, 0.0)
	f.begin(a, at)
	f.locked = a.lead > 0
	for i: int in roundi(a.windup * share):
		@warning_ignore("return_value_discarded")
		f.step(1 + i, at, RIVET_R)
	var out: Array[ServoPad] = []
	for s: float in [1.0, -1.0]:
		var p: ServoPad = ServoPad.new()
		p.read(f, s)
		out.append(p)
	return out


func test_a_blow_no_parry_takes_glows_violet_on_both_pads() -> void:
	var pads: Array[ServoPad] = _pads(&"pad_slam", 0.5)
	assert_gt(pads[0].hot, 0.3)
	assert_gt(pads[1].hot, 0.3)
	assert_eq(pads[0].glint, 0.0)


func test_a_parryable_swipe_glints_on_its_pad_only_from_the_lock() -> void:
	var early: Array[ServoPad] = _pads(&"rotor_swipe", 0.2)
	assert_eq(early[0].glint, 0.0, "tracking: no glint yet")
	var late: Array[ServoPad] = _pads(&"rotor_swipe", 0.8)
	assert_gt(late[0].glint, 0.5, "the right pad leads the swipe")
	assert_eq(late[1].glint, 0.0)
	assert_eq(late[0].hot, 0.0)
