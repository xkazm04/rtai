extends GutTest
## n45 dead-linger: a body in the picture stays however long it lies, one far outside goes, and past
## the number kept the farthest unseen goes first; the sim's own clock is not touched.

const PICTURE: Rect2 = Rect2(0.0, 0.0, 40.0, 24.0)
const OUT: Vector2 = Vector2(70.0, 10.0)


func _ledger(keep: int = 3) -> LingerLedger:
	var clock: DecayLedger = DecayLedger.make(1.0, 0.5, 16, 4)
	var l: LingerLedger = LingerLedger.keeping(clock, keep, 1.0, 20.0)
	l.picture = PICTURE
	l.near = Vector2(20.0, 12.0)
	return l


func _lay(l: LingerLedger, id: int, at: Vector2) -> void:
	l.add(id, id)
	l.place(id, at)


func test_a_body_in_the_picture_stays() -> void:
	var l: LingerLedger = _ledger()
	_lay(l, 1, Vector2(5.0, 5.0))
	for t: int in range(1, 6000):
		l.step(t)
	assert_true(l.has(1))
	assert_eq(l.alpha(1), 1.0)


func test_a_body_far_outside_goes_once_its_old_time_is_up() -> void:
	var l: LingerLedger = _ledger()
	_lay(l, 0, OUT)
	for t: int in range(1, 90):
		l.step(t)
	assert_true(l.has(0), "not before the old clock's 1.5 s")
	l.step(90)
	assert_false(l.has(0))
	assert_true(l.released.has(0), "the views are told")


func test_too_many_the_farthest_unseen_goes_first() -> void:
	var l: LingerLedger = _ledger()
	_lay(l, 1, Vector2(20.0, 11.0))
	_lay(l, 2, Vector2(1.0, 1.0))
	_lay(l, 3, Vector2(50.0, 12.0))
	_lay(l, 4, Vector2(46.0, 12.0))
	l.step(400)
	assert_false(l.has(3))
	assert_true(l.has(1) and l.has(2) and l.has(4))
	assert_eq(l.early, 0, "nothing fades in the picture")


func test_all_in_the_picture_the_farthest_fades() -> void:
	var l: LingerLedger = _ledger()
	for id: int in range(1, 5):
		_lay(l, id, Vector2(20.0 - 4.0 * id, 12.0))
	l.step(400)
	assert_eq(l.solid(), 3)
	l.step(430)
	assert_between(l.alpha(4), 0.05, 0.95, "it fades, it does not pop")
	assert_eq(l.alpha(1), 1.0)
	l.step(460)
	assert_false(l.has(4))


func test_the_views_read_neither_ink_nor_shrinking() -> void:
	var sim: CorpseDecay = CorpseDecay.shipped()
	var d: LingerDecay = LingerDecay.beside(sim)
	assert_true(d.problems.is_empty(), str(d.problems))
	assert_same(d.stains, sim.stains, "the blood keeps its clock")
	d.add(5, 0)
	sim.add(5, 0)
	sim.step(sim.bodies.linger_ticks + sim.bodies.fade_ticks - 2)
	assert_lt(sim.tint_of(5).r, 0.3, "the old clock turns him to ink")
	assert_eq(d.tint_of(5), Color.WHITE)
	assert_eq(d.sink_of(5), 1.0)
	assert_true(d.stays(5))
	assert_false(sim.stays(5))
