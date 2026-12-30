extends GutTest
## n45 crowd-upright: a dead body keeps the drawing it fell in, whoever walks up to it or away.

var _rigs: Dictionary[int, Node] = {}
var _dead: Dictionary[int, bool] = {}


func _rest() -> StreetDeadRest:
	var rest: StreetDeadRest = StreetDeadRest.new()
	add_child_autofree(rest)
	return rest


func _feed(dead: Array[int]) -> RigFeed:
	var feed: RigFeed = RigFeed.new()
	feed.count = 0
	for id: int in dead:
		var i: int = feed.put(feed.count, id, BodyPlan.Kind.PED, Vector2.ZERO, Vector2.ZERO)
		feed.flags[i] = RigFeed.Flag.DEAD
	return feed


func _follow(rest: StreetDeadRest) -> void:
	rest.follow(
		func(id: int) -> Node: return _rigs.get(id), func() -> Dictionary[int, bool]: return _dead
	)


func _keep(rest: StreetDeadRest, id: int) -> void:
	var card: Sprite2D = Sprite2D.new()
	add_child_autofree(card)
	var body: Sprite2D = Sprite2D.new()
	body.name = StreetDeadPlan.NODE
	card.add_child(body)
	rest.keep(id, card)


func test_a_far_dead_body_takes_no_rig() -> void:
	var rest: StreetDeadRest = _rest()
	var feed: RigFeed = _feed([4, 5])
	assert_eq(rest.free_of(PackedInt32Array([0, 1]), feed).size(), 2, "switch off")
	_follow(rest)
	_rigs[5] = self
	assert_eq(rest.free_of(PackedInt32Array([0, 1]), feed), PackedInt32Array([1]))


func test_a_kept_body_stays_while_the_sim_has_it_dead() -> void:
	var rest: StreetDeadRest = _rest()
	_follow(rest)
	_keep(rest, 7)
	_dead[7] = true
	rest.sync(_feed([]))
	assert_eq(rest.ids(), PackedInt32Array([7]), "Rivet is far off")
	_dead.clear()
	rest.sync(_feed([]))
	assert_eq(rest.ids().size(), 0, "the sim dropped it")


func test_with_the_switch_off_it_goes_when_it_leaves_the_feed() -> void:
	var rest: StreetDeadRest = _rest()
	_keep(rest, 7)
	rest.sync(_feed([]))
	assert_eq(rest.ids().size(), 0)
