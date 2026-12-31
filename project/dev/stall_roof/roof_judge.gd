class_name RoofJudge
extends RefCounted
## n45 stall-roof / survival-roof (dev): asks of every drawn body whose box meets a drawn piece of
## cover: is the right one on top? "behind over" is a man painted on a roof, "before under" a man in
## front of a piece who is painted away. `beside` counts those before a piece that is laid over
## somebody else in that same frame: the only frames in which he could be.

## The least part of a body's box that has to lie on the card to count.
const PART: float = 0.2

var seen: Dictionary[String, int] = {}
var _told: Dictionary[String, int] = {}
var _at: Node2D
var _front: PropOcclusion = null
var _again: Array[ArenaStation.Prop] = []
var _tick: int = 0


## This frame's bodies and what has been laid over them; null while there are none.
func begin(layer: Node, floor_view: Node2D, tick: int) -> RigDepthSort:
	_at = floor_view
	_tick = tick
	_front = null
	_again.clear()
	for c: Node in layer.get_children():
		if c is PropOcclusion:
			_front = c as PropOcclusion
			for h: PropOcclusion.Hit in _front._hits:
				_again.append(h.prop)
	return RigDepthSort.on(layer)


## `card` (floor px) is where the piece is drawn, `far_m` its box's far edge.
func piece(p: ArenaStation.Prop, card: Rect2, far_m: float, rigs: Array[CutRig]) -> void:
	for rig: CutRig in rigs:
		var feet: Vector2 = _at.to_local(rig.global_position)
		var head: Vector2 = _head(rig)
		var meets: Rect2 = PropLying.patch(_at, rig, feet, head, card)
		var whole: Rect2 = PropLying.patch(_at, rig, feet, head, card.grow(1e5))
		if meets.get_area() < PART * whole.get_area():
			continue
		var behind: bool = feet.y < far_m * Ink.PX_PER_M
		var laid: bool = _again.has(p)
		var over: bool = not laid or RigDepthSort.eff_z(rig) > _front.z_index
		var where: String = "behind" if behind else ("beside" if laid else "before")
		var key: String = "%s %s %s" % [_who(rig), where, "over" if over else "under"]
		_count("%s, %s" % [key, "wall" if p.kind.begins_with("wall") else "cover"], rig, behind)


## The dead whose drawing has its middle outside the yard (`inside`, m), on a wall or past it: the
## fallen rigs, and the body copies of the signature kills.
func out_of(layer: Node, inside: Rect2, rigs: Array[CutRig]) -> void:
	for rig: CutRig in rigs:
		if rig.dead and rig.head_card != null:
			var card: Sprite2D = rig.head_card.get_node_or_null(StreetDeadPlan.NODE) as Sprite2D
			_out(DrawnBody.of_sprite(card, "rig"), inside, rig)
	for c: Node in layer.get_children():
		if c is KillView:
			for holder: Node2D in (c as KillView)._holders.values():
				for s: Node in holder.find_children("*", "Sprite2D", true, false):
					var copy: Sprite2D = s as Sprite2D
					if copy.hframes == RigHeadCard.FRAMES and copy.name != RigBuild.HALO:
						_out(DrawnBody.of_sprite(copy, "copy"), inside, holder)


func _out(body: DrawnBody, inside: Rect2, who: Node) -> void:
	if body != null and not inside.has_point(body.at):
		_count("dead %s with his middle on a wall" % body.by, who, true)


func _head(rig: CutRig) -> Vector2:
	var up: Vector2 = ViewMode.shared().lift_px(1.0) * RigCastShadows.BODY_IN_HIPS
	return _at.to_local(rig.global_position + up * RigCastShadows.hip_px(rig) / SimConst.PX_PER_M)


static func _who(rig: CutRig) -> String:
	if rig.dead:
		return "dead"
	return "Rivet" if rig.plan.art_dir == "rivet" else "foe"


func _count(key: String, who: Node, tell: bool) -> void:
	seen[key] = seen.get(key, 0) + 1
	var spell: String = "%s #%d" % [key, who.get_instance_id() % 10007]
	_told[spell] = _told.get(spell, 0) + 1
	if _told[spell] == 20 and tell:
		Log.info("roof", "tick %d: %s for 20 frames" % [_tick, spell])
