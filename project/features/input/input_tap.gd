class_name InputTap
extends Node
## The observe-only input tap (UX-07): every event reaches InputDevice and then goes on to the
## game untouched. It never calls set_input_as_handled and runs while the tree is paused. It keeps
## itself the root's last child, so it sees an event before any scene node can handle it (_input
## runs from the last child to the first).


func _ready() -> void:
	name = &"InputTap"
	process_mode = Node.PROCESS_MODE_ALWAYS
	var root: Node = get_parent()
	if root != null and not root.child_entered_tree.is_connected(_on_sibling):
		@warning_ignore("return_value_discarded")
		root.child_entered_tree.connect(_on_sibling)


func _input(event: InputEvent) -> void:
	@warning_ignore("return_value_discarded")
	InputDevice.shared().observe(event, Time.get_ticks_msec())


func _on_sibling(node: Node) -> void:
	if node != self and is_inside_tree():
		get_parent().move_child.call_deferred(self, -1)


## Mounts one tap as the root's last child (deferred: the root is busy while autoloads load).
static func mount(tree: SceneTree) -> void:
	if tree.root.has_node(^"InputTap"):
		return
	tree.root.add_child.call_deferred(InputTap.new())
