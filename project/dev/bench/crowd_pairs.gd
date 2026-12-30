class_name CrowdPairs
extends RefCounted
## Which of two overlapping living figures is drawn on top (n45 crowd-upright; CrowdSwap counts
## with it): the one further up the picture belongs behind.

## A figure's box over its feet (world px), and the share of it that counts as an overlap.
const BODY: Vector2 = Vector2(16.0, 50.0)
const SHARE: float = 0.1

## Pair-ticks by kind; and "kind front back[ wrong]" -> its ticks.
var count: Dictionary[String, int] = {}
var pairs: Dictionary[String, int] = {}


## slot -> its place in the crowd layer's drawing order.
static func order_of(view: CityView) -> Dictionary[int, int]:
	var rid: RID = view.crowd.multimeshes[SimConst.RL_PEDS].get_rid()
	var buf: PackedFloat32Array = RenderingServer.multimesh_get_buffer(rid)
	var out: Dictionary[int, int] = {}
	for i: int in view._city.sim.get_render_counts()[SimConst.RL_PEDS]:
		if i * SimConst.RL_STRIDE + 13 < buf.size():
			out[roundi(buf[i * SimConst.RL_STRIDE + 13]) - 1] = i
	return out


## `feet`: slot -> its feet (world px); `far`: slot -> its place in the crowd layer's order;
## `rigged`: is the slot drawn by a rig.
func tick(feet: Dictionary[int, Vector2], far: Dictionary[int, int], rigged: Callable) -> void:
	var slots: Array[int] = feet.keys()
	for i: int in slots.size():
		for j: int in range(i + 1, slots.size()):
			var a: Vector2 = feet[slots[i]]
			var b: Vector2 = feet[slots[j]]
			var gap: Vector2 = (a - b).abs()
			if gap.x >= BODY.x or gap.y >= BODY.y or gap.y < 1.0:
				continue
			if (1.0 - gap.x / BODY.x) * (1.0 - gap.y / BODY.y) < SHARE:
				continue
			var front: int = slots[i] if a.y > b.y else slots[j]
			_pair(front, slots[j] if a.y > b.y else slots[i], far, rigged)


func _pair(front: int, back: int, far: Dictionary[int, int], rigged: Callable) -> void:
	var kind: String = "near"
	var wrong: bool = false
	if far.has(front) and far.has(back):
		kind = "far"
		wrong = far[back] > far[front]
	elif far.has(front) and rigged.call(back) != null:
		kind = "far_before_near"  # the rigs are drawn over the crowd layer
		wrong = true
	elif far.has(back):
		kind = "near_before_far"
	_add(count, "overlap_" + kind)
	if wrong:
		_add(count, "overlap_wrong_" + kind)
	_add(pairs, "%s %d %d%s" % [kind, front, back, " wrong" if wrong else ""])


static func _add(to: Dictionary[String, int], key: String) -> void:
	to[key] = to.get(key, 0) + 1
