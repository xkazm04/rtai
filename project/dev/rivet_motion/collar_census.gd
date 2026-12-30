extends Node
## n45 collar-rest: any fight, played as a child of this node, and which of Rivet's sheets is on
## screen in each frame of it, so that the share of moments with the old collar is a number.
## Environment (the fight's own flags pass through):
##   GTAI_CENSUS_SCENE  res:// path of the fight (default the claw yard)
##   GTAI_CENSUS_OUT    absolute path of the .json: sheet -> frames, the armed sheets apart
##   GTAI_CENSUS_FRAMES frames counted before it quits (0: the caller ends the run)
## A sheet of a collar twin counts under its own file name (`..._plate.png`).

const FIGHT: String = "res://dev/claw_yard/claw_yard.tscn"
const PLATE: String = "_plate.png"

var _out: String = ""
var _limit: int = 0
var _frames: int = 0
var _bare: Dictionary[String, int] = {}
var _armed: Dictionary[String, int] = {}
var _card: Sprite2D = null


func _ready() -> void:
	_out = OS.get_environment("GTAI_CENSUS_OUT")
	_limit = OS.get_environment("GTAI_CENSUS_FRAMES").to_int()
	var scene: String = OS.get_environment("GTAI_CENSUS_SCENE")
	process_priority = 2000  # after the guard pose has placed itself
	add_child((load(scene if scene != "" else FIGHT) as PackedScene).instantiate())


func _process(_delta: float) -> void:
	if not is_instance_valid(_card):
		_card = _find(get_tree().root)
	if _card == null or not _card.is_visible_in_tree():
		return
	var drawn: Sprite2D = _card
	var pose: Sprite2D = _card.get_node_or_null(PlayerGuardPose.CHILD) as Sprite2D
	if pose != null and pose.visible:
		drawn = pose
	if drawn.texture == null:
		return
	var path: String = drawn.texture.resource_path.trim_prefix(RivetStrips.DIR)
	var armed: bool = path.contains("_eq_") or path.contains("_reload_")
	var into: Dictionary[String, int] = _armed if armed else _bare
	into[path] = into.get(path, 0) + 1
	_frames += 1
	if _limit > 0 and _frames >= _limit:
		_write()
		get_tree().quit()


func _exit_tree() -> void:
	_write()


func _find(node: Node) -> Sprite2D:
	var card: Sprite2D = node as Sprite2D
	if card != null and str(card.get_meta(RivetFrames.ON, "")).contains("/rivet_"):
		return card
	for child: Node in node.get_children():
		var found: Sprite2D = _find(child)
		if found != null:
			return found
	return null


func _write() -> void:
	var file: FileAccess = FileAccess.open(_out, FileAccess.WRITE) if _out != "" else null
	if file == null or _frames == 0:
		return
	var old: int = 0
	var all: int = 0
	for path: String in _bare:
		all += _bare[path]
		old += 0 if path.ends_with(PLATE) else _bare[path]
	var share: float = float(old) / maxi(all, 1)
	var doc: Dictionary = {"frames": _frames, "bare": _bare, "armed": _armed, "old_share": share}
	@warning_ignore("return_value_discarded")
	file.store_string(JSON.stringify(doc, "  ") + "\n")
