class_name GhostSheetsAhead
extends RefCounted
## n45: the souls' sheets at the boss pitch, decoded before a soul needs them. The combined view
## swaps its art about half a second after a boss engages; Dent's driver then loaded his sheet in
## place on the first car in reach (11 ms), and each soul his own on the first press (GhostSheet).
## From the first eased frame on, the twin of every soul sheet now in use is asked of the loader's
## threads, one is collected a frame, and they are kept. Nothing is asked in a fight without a boss.

## Kept for the run: load() finds them in the resource cache.
static var _held: Dictionary[String, Resource] = {}

var _pending: PackedStringArray = PackedStringArray()
var _asked: bool = false
var _play_pitch: float = ViewMode.shared().pitch_deg
var _play_art: String = ViewMode.shared().art


## Once a frame; true when there is nothing left to do.
func step(view: ViewMode) -> bool:
	var boss: String = WarmArts.boss_art()
	if boss.is_empty() or not TextureThreads.allowed():
		return true
	if not _asked:
		if view.pitch_deg >= _play_pitch:
			return false
		_asked = true
		for path: String in twins(_play_art, boss):
			if ResourceLoader.load_threaded_request(path, "Texture2D") == OK:
				@warning_ignore("return_value_discarded")
				_pending.append(path)
	for path: String in _pending:
		if ResourceLoader.load_threaded_get_status(path) != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			_held[path] = ResourceLoader.load_threaded_get(path)
			@warning_ignore("return_value_discarded")
			_pending.remove_at(_pending.find(path))
			break
	return _pending.is_empty()


## The sheets in the `boss` folder whose namesakes in `play` are loaded now and that are not.
static func twins(play: String, boss: String) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	var from: String = GhostDrawn.ART_DIR.path_join(play)
	var to: String = GhostDrawn.ART_DIR.path_join(boss)
	for file: String in ResourceLoader.list_directory(to):
		if not file.ends_with(".png") or _held.has(to.path_join(file)):
			continue
		var here: bool = ResourceLoader.has_cached(to.path_join(file))
		if ResourceLoader.has_cached(from.path_join(file)) and not here:
			@warning_ignore("return_value_discarded")
			out.append(to.path_join(file))
	return out
