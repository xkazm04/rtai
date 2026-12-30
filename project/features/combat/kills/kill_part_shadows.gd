class_name KillPartShadows
extends RefCounted
## The ink shadow under each part of KillView's kills, and its kill flash (render only). n45: the
## view is drawn again only when a shadow moved, grew or went, or while a flash burns, so a street
## of parts at rest costs no drawing.

var _view: KillView = null
## The shadows on screen: where (x, y) and how big (z), and whether a flash is among them.
var _drawn: PackedVector3Array = PackedVector3Array()
var _flashed: bool = false


func _init(view: KillView) -> void:
	_view = view


## Called once every node has had its say on the frame: where queue_redraw's own draw would come.
func look() -> void:
	var now: PackedVector3Array = shadows()
	var flash: bool = not _view.reduced_motion and _view.kills.marks.marks.any(_flashing)
	if now != _drawn or flash or _flashed:
		_drawn = now
		_flashed = flash  # once more after the last flash, to wipe it
		_view.queue_redraw()


func shadows() -> PackedVector3Array:
	var out: PackedVector3Array = PackedVector3Array()
	var g: GibSim = _view.kills.gibs
	for i: int in GibSim.CAPACITY:
		var serial: int = g.kill_of[i]
		if serial < 0:
			continue
		var n: Node2D = _view.part_at(i)  # n16: an empty group (a card victim's cap) casts none
		if n == null or n.get_child_count() == 0 or not _view._holders.has(serial):
			continue
		var r: float = 0.22 * _view.ppm / (1.0 + g.z[i] * 0.6) * _view.body_sink(serial)
		r *= _view.styles.dissolve_fx.left(serial, g.piece[i])
		var at: Vector2 = KillSplitHalves.shadow_at(n)  # n16: under a blade half, not its root
		@warning_ignore("return_value_discarded")
		out.append(Vector3(at.x, at.y, r))
	return out


func draw() -> void:
	var inks: PackedColorArray = PackedColorArray()
	@warning_ignore("return_value_discarded")
	inks.resize(_drawn.size())
	inks.fill(KillView.SOOT)
	FlatDiscs.draw(_view, _drawn, inks)
	if _view.reduced_motion:
		return
	for m: KillMarks.Mark in _view.kills.marks.marks:
		if _flashing(m):
			KillGround.flash(_view, m, _view.kills.tick - m.tick)


func _flashing(m: KillMarks.Mark) -> bool:
	var age: int = _view.kills.tick - m.tick
	return age >= 0 and age < m.flash_ticks + (2 if m.flash_scale >= 1.0 else 0)
