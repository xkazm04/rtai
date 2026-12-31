class_name SoundEars
extends RefCounted
## n45 sound-gaps (dev): every cue every AudioService in the tree was asked for, and what a player
## gets of it: the file, how far it is from the ear that is current in the window, and the level
## that is left there (the cue's gain, the fall with distance as AudioStreamPlayer2D takes it, and
## the buses). Rows: f frame, id, why ("" = it started), file, db, m (metres to the current ear),
## rivet_m (metres to Rivet), cut (the cue whose voice was taken), s (which service asked).

const SILENT_DB: float = -80.0

## Every bed (loops, radios) by file: the most players of it at once, and the frames heard.
var beds: Dictionary[String, Array] = {}
var frame: int = 0
var rows: Array[Dictionary] = []
var _names: Dictionary[int, String] = {}
var _tree: SceneTree = null
var _rivet_m: Vector2 = Vector2.INF


func listen(tree: SceneTree) -> void:
	_tree = tree
	@warning_ignore("return_value_discarded")
	tree.node_added.connect(_on_added)


## Where Rivet stands (m), read after each frame.
func hear_from(rivet_m: Vector2) -> void:
	_rivet_m = rivet_m


## Once a second: the plain players that sound now (the beds; a cue has a place, a bed has none).
func hear_beds(root: Node) -> void:
	var now: Dictionary[String, int] = {}
	for n: Node in root.find_children("*", "AudioStreamPlayer", true, false):
		var p: AudioStreamPlayer = n
		if p.playing and not p.stream_paused and p.volume_db > -50.0 and p.stream != null:
			var file: String = p.stream.resource_path.get_file().get_basename()
			now[file] = now.get(file, 0) + 1
	for file: String in now:
		var was: Array = beds.get(file, [0, 0])
		beds[file] = [maxi(int(str(was[0])), now[file]), int(str(was[1])) + 1]


func services() -> Array[String]:
	return _names.values()


func _on_added(n: Node) -> void:
	var s: AudioService = n as AudioService
	if s == null or _names.has(s.get_instance_id()):
		return
	_names[s.get_instance_id()] = "%s/%d" % [_owner_name(s), _names.size()]
	@warning_ignore("return_value_discarded")
	s.asked.connect(_on_asked.bind(s))


static func _owner_name(s: AudioService) -> String:
	var up: Node = s.get_parent()
	var script: Script = up.get_script() if up != null else null
	return String(script.get_global_name()) if script != null else "none"


func _on_asked(
	id: StringName, why: StringName, voice: AudioStreamPlayer2D, cut: StringName, s: AudioService
) -> void:
	var row: Dictionary = {
		"f": frame + 1, "id": id, "why": why, "s": _names.get(s.get_instance_id(), "?")
	}
	if voice != null:
		var px_per_m: float = s.tables.mix_float("m_to_px", 32.0)
		var ear: Vector2 = _ear(s)
		var d: float = voice.global_position.distance_to(ear)
		row["file"] = voice.stream.resource_path.get_file().get_basename()
		row["db"] = snappedf(_level(voice, d), 0.1)
		row["m"] = snappedf(d / px_per_m, 0.1)
		row["bus"] = voice.bus
		if _rivet_m != Vector2.INF:
			row["ear_off_m"] = snappedf(ear.distance_to(_rivet_m * px_per_m) / px_per_m, 0.1)
	if cut != &"":
		row["cut"] = cut
	rows.append(row)


## The ear the window hears with (px): the last AudioListener2D that made itself current.
static func _ear(s: AudioService) -> Vector2:
	var ear: AudioListener2D = s.get_viewport().get_audio_listener_2d()
	return ear.global_position if ear != null else Vector2.ZERO


static func _level(voice: AudioStreamPlayer2D, d: float) -> float:
	if d >= voice.max_distance:
		return SILENT_DB
	var fall: float = pow(1.0 - d / voice.max_distance, voice.attenuation)
	var db: float = voice.volume_db + linear_to_db(maxf(fall, 0.0001))
	var bus: int = AudioServer.get_bus_index(voice.bus)
	while bus > 0:
		db += AudioServer.get_bus_volume_db(bus)
		bus = AudioServer.get_bus_index(AudioServer.get_bus_send(bus))
	return maxf(db, SILENT_DB)
