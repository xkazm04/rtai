class_name HitAnswers
extends RefCounted
## n45 hit-felt (dev): one row per hit that cost Rivet hp, with the tick and the answers seen
## within ANSWER_TICKS of it: `tone` the red edge (HitTone, CombatOverlays' or HitFelt's), `kick`
## FeelCam.hurt's push, `shake` a shake begun on the feel camera or the view's rig, `sparks` the
## impact layer's rivet rows, `flinch` RivetBeats' HURT, `oil` CombatBlood's splash and leak, `pad`
## a rumble pulse. Reads counters the views keep; writes nothing back.

const ANSWER_TICKS: int = 3
const RIVET_ROWS: Array[StringName] = [&"rivet_hit", &"rivet_hit_hard", &"rivet_down"]
const PADS: Array[StringName] = [&"rivet_hurt", &"player_hit"]

var arena: CombatArena = null
var rows: Array[Dictionary] = []
## The weapon of a hit that landed since the last step (&"": none).
var fresh: StringName = &""
var _new: StringName = &""
var _view: CollectCallView = null
var _world: World = null
var _overlays: CombatOverlays = null
var _beats: RivetBeats = null
var _was: Dictionary[StringName, int] = {}
var _tick: int = -1
var _shakes: Array[int] = []
## Every tick's camera push beyond the focus (screen px of the view), for how unquiet it is.
var _push: Array[float] = []


func found() -> bool:
	return arena != null and _overlays != null and _beats != null


func find(root: Node) -> void:
	for n: Node in root.find_children("*", "", true, false):
		if n is CollectCallView:
			_view = n
		elif n is World:
			_world = n
		elif n is CombatOverlays:
			_overlays = n
		elif n is RivetBeatsView:
			_beats = (n as RivetBeatsView).feel
	if arena != null or _view == null or _view._stage == null:
		return
	arena = _view._stage.arena
	@warning_ignore("return_value_discarded")
	arena.damaged.connect(_on_damaged)


func _on_damaged(v: Fighter, lost: float, weapon: StringName, _at: Vector2, _k: float) -> void:
	if v != arena.rivet:
		return
	_new = weapon
	rows.append(
		{"t": arena.tick, "w": weapon, "hp": lost, "share": lost / v.max_hp, "got": {}, "was": _was}
	)


## Once a frame, after the views: each young hit takes the counters that have risen since it.
func step() -> void:
	fresh = _new
	_new = &""
	if arena == null or arena.tick == _tick:
		return
	_tick = arena.tick
	var now: Dictionary[StringName, int] = _counters()
	if not _was.is_empty() and now[&"shake"] > _was[&"shake"]:
		_shakes.append(_tick)
	_push.append(_camera_px())
	for i: int in range(rows.size() - 1, -1, -1):
		var row: Dictionary = rows[i]
		var at: int = row["t"]
		if _tick - at > ANSWER_TICKS:
			break
		var was: Dictionary = row["was"]
		var got: Dictionary = row["got"]
		for key: StringName in now:
			var before: int = was.get(key, 0)
			if now[key] > before:
				got[key] = true
	_was = now


func _counters() -> Dictionary[StringName, int]:
	var out: Dictionary[StringName, int] = {}
	var cam: FeelCam = _view.feel_cam
	var felt: HitFelt = _view.get_node_or_null(NodePath(HitFelt.NODE_NAME)) as HitFelt
	out[&"tone"] = _overlays.tone.hit_tick if _overlays != null else 0
	out[&"tone"] = maxi(out[&"tone"], felt.tone.hit_tick if felt != null else 0)
	out[&"kick"] = cam._hurt_tick if cam != null else 0
	out[&"shake"] = cam._rig._shake_tick if cam != null else 0
	var rig: CameraRig = _view.city_view.rig if _view.city_view != null else null
	if rig == null and _view.print_stage != null:
		rig = _view.print_stage.rig
	out[&"shake"] = maxi(out[&"shake"], rig._shake_tick if rig != null else 0)
	var fx: ImpactFx = _view.find_child(ImpactFx.NODE, true, false) as ImpactFx
	out[&"sparks"] = 0
	for id: StringName in RIVET_ROWS:
		out[&"sparks"] += fx.answered.get(id, 0) if fx != null else 0
	var hurt: bool = _beats != null and _beats.beat in [RivetBeats.Beat.HURT, RivetBeats.Beat.DEATH]
	out[&"flinch"] = _tick - _beats.age if hurt else 0
	out[&"oil"] = _view.blood.hits if _view.blood != null else 0
	out[&"pad"] = 0
	for id: StringName in PADS:
		out[&"pad"] += HandheldRumble._live.by_kind.get(id, 0)
	return out


func _camera_px() -> float:
	if _view.city_view != null:
		return _view.city_view.kick_px.length() * _view.city_view.zoom
	return _view.print_stage.kick_px.length() * _view.print_stage.zoom


func summary() -> Dictionary:
	for row: Dictionary in rows:
		@warning_ignore("return_value_discarded")
		row.erase("was")
	var worst: int = 0
	for t: int in _shakes:
		worst = maxi(
			worst, _shakes.filter(func(s: int) -> bool: return s >= t and s < t + 60).size()
		)
	return {
		"hits": rows,
		"shakes": _shakes.size(),
		"shakes_worst_second": worst,
		"push_ticks_over_1px": _push.filter(func(p: float) -> bool: return p > 1.0).size(),
		"push_ticks_over_4px": _push.filter(func(p: float) -> bool: return p > 4.0).size(),
		"ticks": _push.size(),
		"mounted": {"overlays": _overlays != null, "beats": _beats != null},
		"hash": _world.loop().state_hash() if is_instance_valid(_world) else "",
	}
