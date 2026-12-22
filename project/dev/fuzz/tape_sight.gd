class_name TapeSight
extends Node
## What a view that nobody sees did: how many canvas items it has, how many of them ran their
## _draw, and of which scripts. `fuzz.mjs views` counts script errors, and a view that was never
## built or never drawn has none. The tape's own banner does not count.

var _items: Dictionary[int, bool] = {}
var _drawn: Dictionary[int, bool] = {}
var _kinds: Dictionary[String, bool] = {}


func _enter_tree() -> void:
	@warning_ignore("return_value_discarded")
	get_tree().node_added.connect(_watch)
	_watch_all(get_tree().root)


func line() -> String:
	var kinds: Array[String] = _kinds.keys()
	kinds.sort()
	return "%d of %d canvas items drawn: %s" % [_drawn.size(), _items.size(), " ".join(kinds)]


func _watch_all(node: Node) -> void:
	_watch(node)
	for child: Node in node.get_children(true):
		_watch_all(child)


func _watch(node: Node) -> void:
	var item: CanvasItem = node as CanvasItem
	if item == null or get_parent().is_ancestor_of(item) or _items.has(item.get_instance_id()):
		return
	_items[item.get_instance_id()] = true
	@warning_ignore("return_value_discarded")
	item.draw.connect(_on_draw.bind(item))


func _on_draw(item: CanvasItem) -> void:
	_drawn[item.get_instance_id()] = true
	var script: Script = item.get_script()
	_kinds[String(script.get_global_name()) if script != null else item.get_class()] = true
