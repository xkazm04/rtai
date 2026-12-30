extends Node
## n45 torque-walk: what each state of Torque shows. The production card (TorqueCard) is posed by a
## real fight set by hand, and its drawing is laid out on the processor, so it needs no window:
## rows = states, columns = five facings, one picture an arm of --torque-walk-n45. The bend of
## --weight-n43 between two drawings is not in it. near.txt lists the wind-ups that look
## alike (share of the pixels only one of the two outlines has; test_torque_silhouette).
## Environment: GTAI_SHEET_OUT=<abs dir>. Writes off.png, on.png, near.txt.

const CELL: Vector2i = Vector2i(270, 190)
const SOLE: Vector2 = Vector2(135.0, 158.0)
const ZOOM: float = 1.15
const GROUND: Color = Color("#6f6872")
const LINE: Color = Color("#5d5761")
## Down, down and aside, aside, up and aside, up: the sheets' five columns.
const FACINGS: Array[float] = [PI * 0.5, PI * 0.25, 0.0, -PI * 0.25, -PI * 0.5]
const TELLS: Array[StringName] = [
	&"jab", &"cross", &"hook", &"rivet_punch", &"lunge", &"rivet_burst", &"spin_kick", &"wall_kick"
]
const AT_TICK: int = 9
const NEAR: float = 0.25

var _f: BossFight
var _m: TorqueMoves
var _card: TorqueCard
var _near: PackedStringArray = []
var _images: Dictionary[String, Image] = {}


func _ready() -> void:
	var out: String = OS.get_environment("GTAI_SHEET_OUT")
	if out.is_empty():
		Log.error("torque-sheet", "GTAI_SHEET_OUT=<dir> is missing")
		get_tree().quit(2)
		return
	BossPoseFlag.forced = 1
	for arm: int in 2:
		TorqueLowFists.forced = arm
		var err: Error = _sheet().save_png(out.path_join("%s.png" % ["off", "on"][arm]))
		if err != OK:
			Log.error("torque-sheet", "%s: %s" % [out, error_string(err)])
	var file: FileAccess = FileAccess.open(out.path_join("near.txt"), FileAccess.WRITE)
	if file == null or not file.store_string("\n".join(_near)):
		Log.error("torque-sheet", "near.txt was not written")
	get_tree().quit(0)


func _sheet() -> Image:
	var states: Array[Callable] = [_wait, _circle, _beat, _ward]
	for id: StringName in TELLS:
		states.append(_tell.bind(id))
	states.append_array([_over.bind(&"jab"), _over.bind(&"rivet_punch"), _vent])
	var sheet: Image = Image.create_empty(
		CELL.x * FACINGS.size(), CELL.y * states.size(), false, Image.FORMAT_RGBA8
	)
	sheet.fill(GROUND)
	for col: int in FACINGS.size():
		var masks: Dictionary[StringName, PackedByteArray] = {}
		for row: int in states.size():
			_fresh(Vector2.from_angle(FACINGS[col]))
			states[row].call()
			var mask: PackedByteArray = _print(sheet, Vector2i(col, row) * CELL)
			if row >= 4 and row < 4 + TELLS.size():
				masks[TELLS[row - 4]] = mask
		_compare(masks, col)
	return sheet


func _fresh(face: Vector2) -> void:
	var spec: BossSpec = BossSpec.shipped(&"torque")
	var rng: RngRegistry = RngRegistry.new(5)
	_f = BossFight.new(spec, rng.stream(spec.rng), Vector2.ZERO)
	_f.brain = BossBrain.new(_f, rng.stream(&"pose"))
	_f.start()
	_m = _f.moves as TorqueMoves
	_m.phrase = TorquePhrase.new(_m.tuning, rng.stream(&"beat"))
	_f._tick = 1000
	_f.body.facing = face
	if _card != null:
		_card.free()
	_card = TorqueCard.new()
	_card.pose.sheets = TorqueWardrobe.dressed(CastCards.shipped().lookup(TorqueCard.ID, "p55"))
	_card.size_k = _m.tuning.card_k * TorqueWardrobe.OWN_K


func _wait() -> void:
	_card.update_boss(_f, _m)


func _circle() -> void:
	for i: int in 9:
		_f._tick += 1
		_f.body.pos += _f.body.facing.orthogonal() * 0.05
		_card.update_boss(_f, _m)


func _beat() -> void:
	_m.phrase.hold = 18
	_f.t = 9
	_card.update_boss(_f, _m)


func _ward() -> void:
	_m.ward.turn_tick = _f.now()
	_card.update_boss(_f, _m)


func _tell(id: StringName) -> void:
	_f.begin(_f.spec.attacks[id], _f.body.facing * 2.0)
	_f.t = AT_TICK
	_card.update_boss(_f, _m)


func _over(id: StringName) -> void:
	_tell(id)
	_f.state = BossFight.State.RECOVER
	_f.t = roundi(float(_f.attack.recovery) * 0.5)
	_card.update_boss(_f, _m)


func _vent() -> void:
	_m.heat.state = TorqueHeat.State.VENT
	_card.update_boss(_f, _m)


## Lays the card's drawing into the cell at `at`; returns its outline.
func _print(sheet: Image, at: Vector2i) -> PackedByteArray:
	var path: String = _card.texture.resource_path
	if not _images.has(path):
		_images[path] = Image.load_from_file(ProjectSettings.globalize_path(path))
	var ink: Image = _images[path]
	var back: Transform2D = _card.transform.affine_inverse()
	var size: Vector2 = _card.get_rect().size
	var from: Vector2 = Vector2(_card.frame_coords) * size
	var ground: Vector2 = _f.body.pos * SimConst.PX_PER_M
	var bits: PackedByteArray = PackedByteArray()
	for y: int in CELL.y:
		for x: int in CELL.x:
			var uv: Vector2 = (
				back * (ground + (Vector2(x + 0.5, y + 0.5) - SOLE) / ZOOM) - _card.offset
			)
			uv.x = size.x - uv.x if _card.flip_h else uv.x
			var ok: bool = uv.x >= 0.0 and uv.y >= 0.0 and uv.x < size.x and uv.y < size.y
			var c: Color = ink.get_pixelv(Vector2i(from + uv)) if ok else Color.TRANSPARENT
			@warning_ignore("return_value_discarded")
			bits.append(int(c.a >= 0.5))
			var under: Color = LINE if y == CELL.y - 1 or y == int(SOLE.y) else GROUND
			sheet.set_pixel(at.x + x, at.y + y, under.blend(c))
	return bits


func _compare(masks: Dictionary[StringName, PackedByteArray], col: int) -> void:
	for i: int in TELLS.size():
		for j: int in i:
			var d: float = _difference(masks[TELLS[i]], masks[TELLS[j]])
			if d < NEAR:
				_near += PackedStringArray(
					["%s %d %s/%s %.2f" % [_arm(), col, TELLS[j], TELLS[i], d]]
				)


static func _arm() -> String:
	return "on" if TorqueLowFists.on() else "off"


func _difference(a: PackedByteArray, b: PackedByteArray) -> float:
	var either: int = 0
	var changed: int = 0
	for i: int in a.size():
		either += a[i] | b[i]
		changed += a[i] ^ b[i]
	return float(changed) / float(maxi(either, 1))
