extends GutTest
## LayerCast walks the actor layer again exactly when its cast changes, and then sees what a fresh
## walk would.

var layer: Node2D
var host: Node2D
var cast: LayerCast


func before_each() -> void:
	layer = Node2D.new()
	add_child_autofree(layer)
	host = Node2D.new()
	layer.add_child(host)
	cast = LayerCast.new(layer, get_tree())


func _rig(parent: Node) -> CutRig:
	var rig: CutRig = CutRig.new()
	parent.add_child(rig)
	return rig


func test_a_still_layer_is_walked_once() -> void:
	var a: CutRig = _rig(host)
	for i: int in 3:
		cast.refresh()
	assert_eq(cast.seen(), [a] as Array[CutRig])
	assert_eq(cast.walks, 1)
	host.add_child(Node2D.new())
	layer.add_child(Sprite2D.new())
	cast.refresh()
	assert_lte(cast.walks, 2, "a spark or a stain is no new cast (its holder's order may be)")


func test_a_rig_that_joins_leaves_hides_or_moves_is_noticed() -> void:
	var a: CutRig = _rig(host)
	cast.refresh()
	var b: CutRig = _rig(host)
	cast.refresh()
	assert_eq(cast.seen(), [a, b] as Array[CutRig])
	host.move_child(b, 0)
	cast.refresh()
	assert_eq(cast.seen(), [b, a] as Array[CutRig], "tree order, as a walk gives it")
	a.visible = false
	cast.refresh()
	assert_eq(cast.seen(), [b] as Array[CutRig])
	b.free()
	cast.refresh()
	assert_true(cast.seen().is_empty())


func test_a_ghosts_card_counts_by_its_name_and_deep_rigs_do_not() -> void:
	var card: Sprite2D = Sprite2D.new()
	host.add_child(card)
	cast.refresh()
	assert_true(cast.seen_cards().is_empty())
	card.name = LayerCast.CARD
	cast.refresh()
	assert_eq(cast.seen_cards(), [card] as Array[Sprite2D])
	var mid: Node2D = Node2D.new()
	host.add_child(mid)
	var deep: Node2D = Node2D.new()
	mid.add_child(deep)
	var lost: CutRig = _rig(deep)
	cast.refresh()
	assert_false(cast.rigs.has(lost), "four levels down is nobody's cast")
