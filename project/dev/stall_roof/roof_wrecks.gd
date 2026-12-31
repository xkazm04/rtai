class_name RoofWrecks
extends RefCounted
## n45 who-nearer (dev): RoofJudge asks the figures of the cast; here every drawn frame the dead who
## are none are asked: the robots' wrecks (RobotDeaths), the signature kills' copies (KillView) and
## the men the fight has let go (CorpseLinger). One lies on a piece when the ink of one of his
## sprites has its middle on the piece's card; which side he is on, his ground point says.

## who, side, over or under -> frames
var seen: Dictionary[String, int] = {}
## The first frames of each: "tick key #id".
var spells: PackedStringArray = PackedStringArray()
## Everyone's last ground point (m).
var _pos: Dictionary[int, Vector2] = {}
## [who, id, node] of each drawn body of this frame.
var _bodies: Array[Array] = []
var _front: PropOcclusion = null
var _again: Dictionary[ArenaStation.Prop, bool] = {}
var _tick: int = 0


func begin(layer: Node, session: ArenaSession) -> void:
	_tick = session.tick()
	for h: Fighter in session.stage.arena.hostiles:
		_pos[h.id] = h.pos
	_front = null
	_again.clear()
	_bodies.clear()
	for c: Node in layer.get_children():
		if c is PropOcclusion:
			_front = c as PropOcclusion
			for h: PropOcclusion.Hit in _front._hits:
				_again[h.prop] = true
		elif c is KillView:
			var kills: KillView = c as KillView
			for serial: int in kills._holders:
				_bodies.append(["copy", kills._victim_of(serial), kills._holders[serial]])
	for n: Node in layer.find_children("*", "Node2D", true, false):
		if n is RobotDeaths:
			for id: int in (n as RobotDeaths)._fx:
				_bodies.append(["wreck", id, (n as RobotDeaths)._fx[id]])
		elif n is CorpseLinger:
			for id: int in (n as CorpseLinger)._kept:
				_bodies.append(["kept", id, (n as CorpseLinger)._kept[id]])


## `card` (floor px) is where the piece is drawn.
func piece(p: ArenaStation.Prop, card: Rect2) -> void:
	var on_m: Rect2 = Rect2(card.position / Ink.PX_PER_M, card.size / Ink.PX_PER_M)
	for b: Array in _bodies:
		var id: int = b[1]
		var node: Node2D = b[2]
		if not _pos.has(id) or _pos[id].distance_to(p.at) > 8.0 or not _lies_on(node, on_m):
			continue
		var side: String = "behind" if _pos[id].y < p.at.y else "before"
		var under: bool = _again.has(p) and RigDepthSort.eff_z(node) < _front.z_index
		var key: String = "%s %s, %s" % [b[0], side, "under" if under else "over"]
		if not seen.has(key) or seen[key] % 120 == 0:
			@warning_ignore("return_value_discarded")
			spells.append("%d %s #%d" % [_tick, key, id])
		seen[key] = seen.get(key, 0) + 1


static func _lies_on(node: Node2D, card: Rect2) -> bool:
	for n: Node in node.find_children("*", "Sprite2D", true, false):
		var body: DrawnBody = DrawnBody.of_sprite(n as Sprite2D, "")
		if body != null and card.has_point(body.at):
			return true
	return false
