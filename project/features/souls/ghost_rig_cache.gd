class_name GhostRigCache
extends RefCounted
## n40 souls (--souls-n40): the deploy body's rigs, built once and kept. GhostDeployBody built a
## soul's rig on that soul's first deploy (and again after another soul's), inside the deploy
## view's _process: one frame of 52-62 ms on the first press in every street fight (the
## play-pass spans). With the cache each rig lives in its own holder under the body's mount,
## the shown one visible and processing, the others hidden and paused; GhostDeployWarm shows
## each soul's strike once while the fight opens.

## The soul whose rig is shown now.
var current: StringName = &""
var _holders: Dictionary[StringName, Node2D] = {}
var _bodies: Dictionary[StringName, Node2D] = {}


func has(form: StringName) -> bool:
	return _bodies.has(form)


## A new holder for `form`'s rig under `mount` (the rig is mounted into it).
func holder(mount: Node2D, form: StringName) -> Node2D:
	var h: Node2D = Node2D.new()
	h.name = StringName("rig_%s" % form)
	mount.add_child(h)
	_holders[form] = h
	return h


## Keeps `body` as `form`'s rig and shows it.
func keep(form: StringName, body: Node2D) -> void:
	_bodies[form] = body
	@warning_ignore("return_value_discarded")
	show(form)


## Shows `form`'s rig, hides and pauses the others; returns the rig.
func show(form: StringName) -> Node2D:
	current = form
	for id: StringName in _holders:
		var on: bool = id == form
		_holders[id].visible = on
		_holders[id].process_mode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED
	return _bodies[form]
