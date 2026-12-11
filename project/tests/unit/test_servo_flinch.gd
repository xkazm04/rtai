extends GutTest
## n37: a hit rocks Servo's drawn body away from Rivet on the lean spring and it settles back
## (ServoHover.kick, render only): harder for a bigger bite, never past KICK_MAX of spring speed.


func _servo() -> BossFight:
	var spec: BossSpec = BossSpec.shipped(&"servo")
	var reg: RngRegistry = RngRegistry.new(3)
	var f: BossFight = BossFight.new(spec, reg.stream(spec.rng), Vector2.ZERO)
	f.body.facing = Vector2.LEFT  # Rivet is to his left
	return f


## The furthest the drawn body rocks along `dir` over `ticks` after a hit of `bite` hp.
func _rock(bite: float, ticks: int = 12) -> Array[float]:
	var f: BossFight = _servo()
	var hover: ServoHover = ServoHover.new()
	for i: int in 5:
		hover.step(f, i)
	f.body.hp -= bite
	hover.kick(f)
	var most: float = 0.0
	for i: int in ticks:
		hover.step(f, 5 + i)
		most = maxf(most, hover.lean.dot(Vector2.RIGHT))
	return [most, hover.lean.length()]


func test_a_hit_rocks_him_away_from_rivet() -> void:
	var r: Array[float] = _rock(5.0)
	assert_gt(r[0], 0.1, "back, away from a Rivet at his front")


func test_a_bigger_bite_rocks_him_further_to_a_cap() -> void:
	var small: float = _rock(2.0)[0]
	var big: float = _rock(18.0)[0]
	var huge: float = _rock(200.0)[0]
	assert_gt(big, small)
	assert_almost_eq(huge, _rock(40.0)[0], 0.0001, "KICK_MAX caps it")


func test_he_settles_back() -> void:
	assert_lt(_rock(18.0, 60)[1], 0.01, "a second later he stands where he stood")


func test_with_a_brain_he_rocks_away_from_where_rivet_is() -> void:
	var f: BossFight = _servo()
	f.brain = BossBrain.new(f, RngRegistry.new(3).stream(&"t"))
	f.brain.seen.rel = Vector2(0.0, 3.0)
	f.brain.seen.dist = 3.0
	var hover: ServoHover = ServoHover.new()
	hover.step(f, 0)
	f.body.hp -= 5.0
	hover.kick(f)
	hover.step(f, 1)
	hover.step(f, 2)
	assert_lt(hover.lean.y, -0.05, "Rivet below him: he rocks up-screen")
