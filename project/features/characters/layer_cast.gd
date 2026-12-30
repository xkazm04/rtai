class_name LayerCast
extends RefCounted
## n45: who stands on an actor layer, for RigDepthSort: the rigs up to three levels down (layer >
## CharacterRigs > rig; layer > KingBodyView > KingRigs > rig), the ghosts' cards, and Rivet's
## held weapon and magazine views, in tree order. The layer holds hundreds of nodes and more with
## every body, so it is walked again only when one of these joins, leaves or changes places; who of
## them is visible is asked every frame.

const CARD: StringName = &"ghost_card"

var rigs: Array[CutRig] = []
var cards: Array[Sprite2D] = []
var follow: Array[CanvasItem] = []
## How often the layer was walked.
var walks: int = 0
var _layer: Node = null
var _stale: bool = true
## The nodes whose children's order is watched.
var _watched: Dictionary[int, bool] = {}


func _init(layer: Node, tree: SceneTree) -> void:
	_layer = layer
	@warning_ignore_start("return_value_discarded")
	tree.node_added.connect(_on_node)
	tree.node_removed.connect(_on_node)
	tree.node_renamed.connect(_on_node)
	@warning_ignore_restore("return_value_discarded")


## Walks the layer if its cast changed since the last call.
func refresh() -> void:
	if not _stale:
		return
	_stale = false
	walks += 1
	rigs.clear()
	cards.clear()
	follow.clear()
	for c: Node in _layer.get_children():
		_collect(c, 0)


## The rigs seen this frame.
func seen() -> Array[CutRig]:
	var out: Array[CutRig] = []
	for r: CutRig in rigs:
		if r.is_visible_in_tree():
			out.append(r)
	return out


func seen_cards() -> Array[Sprite2D]:
	var out: Array[Sprite2D] = []
	for c: Sprite2D in cards:
		if c.is_visible_in_tree():
			out.append(c)
	return out


func _on_node(n: Node) -> void:
	if n is CutRig or n is Sprite2D or n is RivetHeldView or n is WeaponMagView:
		if n is Sprite2D and n.name != CARD and not cards.has(n):
			return
		_stale = true


func _collect(n: Node, depth: int) -> void:
	if n is CutRig:
		rigs.append(n as CutRig)
	elif n is Sprite2D and n.name == CARD:
		cards.append(n as Sprite2D)
	elif n is RivetHeldView or n is WeaponMagView:
		follow.append(n as CanvasItem)
	elif depth < 2:
		for c: Node in n.get_children():
			_collect(c, depth + 1)
		return
	else:
		return
	_watch(n.get_parent())


func _watch(holder: Node) -> void:
	if _watched.has(holder.get_instance_id()):
		return
	_watched[holder.get_instance_id()] = true
	@warning_ignore("return_value_discarded")
	holder.child_order_changed.connect(_on_order)


func _on_order() -> void:
	_stale = true
