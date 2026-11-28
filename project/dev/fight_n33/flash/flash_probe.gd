extends "res://dev/fight_n33/matrix/react_matrix.gd"
## Measure the real flash against the same crop with the victim hidden.

const KNOWN_FLAGS: PackedStringArray = ["--weapon", "--kinds", "--out", "--ppm", "--tint", "--feel"]
@export var take_scene: PackedScene
var _tint: String
var _shown: Array[Image] = []


func _ready() -> void:
	var args: ArenaArgs = ArenaArgs.parse()
	_tint = args.text("--tint", "print")
	if _tint not in ["print", "raw", "card"]:
		_fail("bad --tint")
		return
	FlashStats.dress_tint(_tint)
	_setup(args, KNOWN_FLAGS, "pistol", 32)


func _new_take(second: bool) -> MatrixTake:
	var take: FlashTake = take_scene.instantiate() as FlashTake if take_scene else FlashTake.new()
	take.hidden = second
	return take


func _record(fields: Dictionary) -> void:
	var take: FlashTake = _take as FlashTake
	if not take.hidden:
		_shown = take.crops.duplicate()
		return
	var frames: Array[Dictionary] = []
	for i: int in _shown.size():
		var r: Dictionary = FlashStats.read(_shown[i], take.crops[i])
		r["offset"] = FlashTake.OFFSETS[i]
		frames.append(r)
	fields["frames"] = frames
	_rows.append(fields)
	_save_strip(str(fields["kind"]))
	Log.info("flash", "%s %s" % [fields["kind"], JSON.stringify(frames)])


func _finish() -> void:
	var doc: Dictionary = {
		"schema": "gtai.flash-probe/1",
		"weapon": String(_weapon),
		"ppm": _ppm,
		"tint": _tint,
		"feel": HitFeel.feel_flag(),
		"offsets": FlashTake.OFFSETS,
		"rows": _rows
	}
	_save("flash.json", doc)


func _save_strip(kind: String) -> void:
	var side: int = _ppm * 3
	var strip: Image = Image.create_empty(side * _shown.size(), side, false, Image.FORMAT_RGB8)
	var tile: Rect2i = Rect2i(0, 0, side, side)
	for i: int in _shown.size():
		strip.blit_rect(_shown[i], tile, Vector2i(side * i, 0))
	if strip.save_png(_out.path_join(kind + ".png")) != OK:
		_fail("could not save the %s strip" % kind)
