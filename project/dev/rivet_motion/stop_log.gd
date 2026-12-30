class_name StopLog
extends Node
## n45 stop-turn (dev): what is drawn of Rivet on every tick, one tab-separated line: how he slows
## down, and into which drawing. Read by tools/art/rivet_stops.py. It only reads.

const HEADER: String = "tick\tmps\tgun\tstrip\tcol\trow\tface\toct\taim\tbusy\tx\ty\tcols\tflip"
## The octant a base cell and a grid row show (RivetFrames.BASE_OCT read backwards).
const ROW_OCT: PackedInt32Array = [2, 1, 0, 7, 6, 3, 4, 5]
const LEFT_OCT: PackedInt32Array = [3, 4, 5]
const EQ_FACE: PackedInt32Array = [2, 1, 0, 7, 6, 0, 2, 2]

var _stage: CollectCallStage
var _cast: ArenaRigs
var _file: FileAccess
var _last: int = -1


static func attach(host: Node, stage: CollectCallStage, cast: ArenaRigs, path: String) -> void:
	if path.is_empty():
		return
	var log_node: StopLog = StopLog.new()
	log_node._stage = stage
	log_node._cast = cast
	log_node._file = FileAccess.open(path, FileAccess.WRITE)
	log_node.process_priority = 100
	if log_node._file == null or not log_node._file.store_line(HEADER):
		Log.error("stop_log", "cannot write %s" % path)
		return
	host.add_child(log_node)


func _process(_delta: float) -> void:
	var arena: CombatArena = _stage.arena
	if arena == null or arena.rivet == null or arena.tick == _last:
		return
	var rig: CutRig = _cast.rigs.rig_for(arena.rivet.id)
	if rig == null or rig.head_card == null:
		return
	_last = arena.tick
	var card: Sprite2D = rig.head_card
	var strip: String = str(card.get_meta(RivetFrames.ON, "")).get_file().get_basename()
	var row: Array = [
		arena.tick,
		"%.3f" % (rig.speed_now / CharacterRigs.PX_PER_M),
		RivetFrames.weapon_of(rig),
		strip,
		card.frame_coords.x,
		card.frame_coords.y,
		_facing(card, strip),
		RivetFrames.oct_of(rig),
		"%.0f" % rad_to_deg(rig.face_to),
		_busy(rig),
		"%.3f" % arena.rivet.pos.x,
		"%.3f" % arena.rivet.pos.y,
		card.hframes,
		int(card.flip_h),
	]
	@warning_ignore("return_value_discarded")
	_file.store_line("\t".join(row.map(func(v: Variant) -> String: return str(v))))


## The octant the drawing faces, -1 for one that is no stand, walk or run.
static func _facing(card: Sprite2D, strip: String) -> int:
	var cell: Vector2i = card.frame_coords
	if card.vframes == RivetWalk.ROWS:
		return ROW_OCT[cell.y]
	if strip.ends_with("_left"):
		return LEFT_OCT[cell.x % 3]
	var out: int = -1
	if card.hframes == RivetFrames.BASE_CELLS and cell.x < 8:
		out = ROW_OCT[cell.x]
	elif card.hframes == RivetFrames.EQ_CELLS and strip.begins_with("rivet_eq_"):
		out = EQ_FACE[cell.x]
	return posmod(4 - out, 8) if card.flip_h and out >= 0 else out


## Why he is not simply walking or standing: a letter a reason, "-" when he is.
static func _busy(rig: CutRig) -> String:
	var out: String = ""
	if rig.dead or (rig.react != null and rig.react.dying):
		out += "d"
	if rig.clips.rolling() or RivetDodge.shows(rig):
		out += "r"
	if rig.clips.strike_t >= 0.0 or rig.clips.active() == RigClips.Clip.PUNCH:
		out += "s"
	if rig.clips.hit_t > 0.0:
		out += "h"
	if RivetStrips.fire_latched(rig):
		out += "f"
	if RivetReload.on(rig):
		out += "l"
	var pose: Sprite2D = rig.head_card.get_node_or_null(RivetHalves.POSE) as Sprite2D
	if (pose != null and pose.visible) or RivetHalves.split(rig):
		out += "g"
	return out if out != "" else "-"
