extends GutTest
## Krump's n37 row changes act only under --boss-brain (KrumpDuelRows, krump.json duel_rows):
## with the brain off his fight is the shipped bosses.json row.


func _fight(brain: bool) -> BossFight:
	var spec: BossSpec = BossSpec.shipped(&"krump")
	var rng: RngRegistry = RngRegistry.new(3)
	var f: BossFight = BossFight.new(spec, rng.stream(spec.rng), Vector2.ZERO)
	f.moves.bind(f, rng)
	if brain:
		f.brain = BossBrain.new(f, rng.stream(spec.rng))
	f.start(0)
	return f


func _last_stand(f: BossFight) -> float:
	for p: BossSpec.Phase in f.spec.phases:
		if p.id == KrumpMoves.LAST_STAND:
			return p.hp_below
	return -1.0


func test_brain_off_is_the_shipped_row() -> void:
	var f: BossFight = _fight(false)
	var lunge: BossAttack = f.spec.attacks[&"sabre_lunge"]
	assert_almost_eq(lunge.range_m, 8.0, 0.0001)
	assert_almost_eq(lunge.move_mps, 20.0, 0.0001)
	assert_eq(f.spec.attacks[&"stomp"].active, BossAttack.ticks(0.2))
	assert_almost_eq(_last_stand(f), 0.2, 0.0001)


func test_brain_on_is_the_duel_row() -> void:
	var f: BossFight = _fight(true)
	var lunge: BossAttack = f.spec.attacks[&"sabre_lunge"]
	assert_almost_eq(lunge.range_m, 5.0, 0.0001)
	assert_almost_eq(lunge.max_m, 5.0, 0.0001)
	assert_almost_eq(lunge.move_mps, 30.0, 0.0001)
	assert_almost_eq(lunge.weight, 0.6, 0.0001)
	assert_eq(lunge.active, BossAttack.ticks(0.2))
	assert_eq(lunge.cooldown, BossAttack.ticks(5.0))
	assert_eq(lunge.windup, BossAttack.ticks(0.9), "fields not named keep the shipped row")
	assert_eq(f.spec.attacks[&"stomp"].active, BossAttack.ticks(0.05))
	assert_almost_eq(_last_stand(f), 0.27, 0.0001)


func test_applying_again_changes_nothing() -> void:
	var f: BossFight = _fight(true)
	KrumpDuelRows.apply(f, KrumpTable.shipped().duel_rows)
	assert_almost_eq(f.spec.attacks[&"sabre_lunge"].range_m, 5.0, 0.0001)
	assert_eq(f.spec.attacks[&"stomp"].active, BossAttack.ticks(0.05))
	assert_almost_eq(_last_stand(f), 0.27, 0.0001)
