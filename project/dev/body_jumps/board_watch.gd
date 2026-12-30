class_name BoardWatch
extends RefCounted
## n45 no-boards, the count: every dead man of a fight, which drawing he ends in and how it is laid.
## One row a man: his kind, the weapon that hurt him last, the kill's row, the drawings he went
## through, and the last one's sheet, cell, turn and size. The sheet's ink is measured
## afterwards by the reader of the JSON.

var rows: Array[Dictionary] = []
var _by_id: Dictionary[String, Dictionary] = {}
var _style: Dictionary[int, String] = {}
var _view: KillView


func bind(view: KillView) -> void:
	_view = view
	if view != null and view.kills != null:
		@warning_ignore("return_value_discarded")
		view.kills.killed.connect(_on_killed)


func _on_killed(victim: int, _s: int, row: SignatureKill, _at: Vector2, _dir: Vector2) -> void:
	_style[victim] = String(row.id)


## A dead man this tick: `rigs` draws him, or the kill's own copy does.
func see(h: Fighter, cast: ArenaRigs, tick: int) -> void:
	var id: String = "%d" % h.id
	if not _by_id.has(id):
		var fresh: Dictionary = {"id": h.id, "died": tick, "way": []}
		fresh["kind"] = String(h.archetype)
		fresh["weapon"] = str(h.get_meta(&"jump_hurt", "?")).get_slice(" ", 0)
		_by_id[id] = fresh
		rows.append(fresh)
	var r: Dictionary = _by_id[id]
	r["style"] = _style.get(h.id, "")
	var s: Sprite2D = _copy_of(h.id)
	r["copy"] = s != null
	if s == null and _style.has(h.id):
		r["pieces"] = not r.has("sheet")  # cut, torn or burnt: no whole drawing of him
		return
	if s == null:
		s = _card_of(cast, h)
	if s != null:
		_note(r, s, tick)


func _note(r: Dictionary, s: Sprite2D, tick: int) -> void:
	var sheet: String = s.texture.resource_path.get_file().get_basename()
	var now: String = "%s %d" % [sheet, s.frame_coords.y]
	var way: Array = r["way"]
	var died: int = r["died"]
	if way.is_empty() or str(way[-1]).get_slice("@", 0) != now:
		way.append("%s@%d" % [now, tick - died])
	var to: Transform2D = s.global_transform
	var big: float = to.x.length()
	var cell: Array = [s.frame_coords.x, s.frame_coords.y, s.hframes, s.vframes]
	if r.get("cell", []) == cell and big < r["big"]:  # he sinks away: his size was before that
		return
	r["big"] = big
	r["sheet"] = s.texture.resource_path.trim_prefix("res://")
	r["cell"] = cell
	r["flip"] = s.flip_h
	r["axes"] = [to.x.x, to.x.y, to.y.x, to.y.y]
	r["at"] = [snappedf(to.origin.x / 32.0, 0.01), snappedf(to.origin.y / 32.0, 0.01)]
	r["tick"] = tick


## The largest whole drawing the kill's copy of him shows.
func _copy_of(victim: int) -> Sprite2D:
	if _view == null:
		return null
	var best: Sprite2D = null
	for serial: int in _view._holders:
		if _view._victim_of(serial) != victim:
			continue
		for n: Node in _view._holders[serial].find_children("*", "Sprite2D", true, false):
			var s: Sprite2D = n as Sprite2D
			var whole: bool = s.texture != null and s.hframes == RigHeadCard.FRAMES
			if whole and s.is_visible_in_tree() and s.name != RigBuild.HALO:
				best = s
	return best


static func _card_of(cast: ArenaRigs, h: Fighter) -> Sprite2D:
	var far: Sprite2D = cast.wave_cards.card_for(h.id) if cast.wave_cards != null else null
	if far != null and far.is_visible_in_tree():
		return far
	var kept: Sprite2D = cast.rigs.rest.top_sprite(h.id)
	if kept != null:
		return kept
	var rig: CutRig = cast.rigs.rig_for(h.id)
	if rig == null or rig.head_card == null or not rig.head_card.is_visible_in_tree():
		return null
	var lying: Sprite2D = rig.head_card.get_node_or_null(StreetDeadPlan.NODE) as Sprite2D
	return lying if lying != null else rig.head_card
