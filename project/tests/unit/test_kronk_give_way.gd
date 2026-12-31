extends GutTest
## n45 kronk-scrap: scrap goes under or thins over the men, Kronk's paint goes quiet behind Rivet;
## off, nothing of it is there.

const RIVET: Vector4 = Vector4(0.0, 0.0, 0.4, 2.2)


func after_each() -> void:
	KronkSeen.forced = -1
	KronkGiveWay.forced = -1


func _seen(body: KronkBodyView) -> KronkSeen:
	var ground: Node2D = Node2D.new()
	var air: Node2D = Node2D.new()
	body.add_child(ground)
	body.add_child(air)
	autofree(body)
	return KronkSeen.attach(body, ground, air)


func test_off_adds_no_layer() -> void:
	KronkSeen.forced = 1
	KronkGiveWay.forced = 0
	var seen: KronkSeen = _seen(KronkBodyView.new())
	assert_null(seen.way)
	assert_eq(seen.layers.size(), 7)


func test_on_the_layers_under_the_men_come_first() -> void:
	KronkSeen.forced = 1
	KronkGiveWay.forced = 1
	var body: KronkBodyView = KronkBodyView.new()
	var seen: KronkSeen = _seen(body)
	assert_not_null(seen.way)
	assert_eq(seen.layers.size(), 9)
	assert_eq(seen.layers[7].get_index(), 0, "before the cultists behind Kronk")
	assert_same(seen.layers[8].get_parent(), body)
	assert_eq(seen.layers[8].get_index(), 0, "before the cultists in front of him")


func test_a_chunk_that_touches_nobody_is_whole() -> void:
	var got: Vector2 = KronkGiveWay.shares(Vector2(5.0, 0.0), [RIVET], false, -6.0)
	assert_eq(got, Vector2(1.0, 0.0))


func test_a_chunk_farther_up_the_floor_goes_under_him() -> void:
	var got: Vector2 = KronkGiveWay.shares(Vector2(0.0, -0.6), [RIVET], false, -6.0)
	assert_almost_eq(got.x, 0.0, 0.001)
	assert_eq(got.y, 1.0, "whole under him")


func test_a_chunk_in_front_of_him_thins() -> void:
	var got: Vector2 = KronkGiveWay.shares(Vector2(0.0, 0.8), [RIVET], false, -6.0)
	assert_almost_eq(got.x, KronkGiveWay.THIN, 0.001)


func test_a_chunk_behind_kronk_leaves_the_men_in_front_of_him_alone() -> void:
	var got: Vector2 = KronkGiveWay.shares(Vector2(0.0, -0.6), [RIVET], true, -0.3)
	assert_eq(got, Vector2(1.0, 0.0))
