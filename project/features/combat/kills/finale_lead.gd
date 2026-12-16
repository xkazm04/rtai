class_name FinaleLead
extends RefCounted
## Once the contact drawing has read for two ticks, borrow the cast's existing recoil
## or a standing frame from the resolved signature. Leave the rig and its cache alone.


class Plate:
	extends RefCounted

	var kick: Vector2
	var stamp: float

	static func capture(card: Sprite2D, copy: Sprite2D) -> Plate:
		var mat: ShaderMaterial = card.material as ShaderMaterial
		if mat == null or mat.shader != RobotHitAnswer.METAL:
			return null
		# This partial recoil belongs to the individual card. Sharing the material
		# alone loses it and straightens a struck machine on its first dead frame.
		var plate: Plate = Plate.new()
		plate.kick = card.get_instance_shader_parameter(&"kick")
		plate.stamp = card.get_instance_shader_parameter(&"stamp")
		for key: StringName in [&"grid", &"mount", &"kick", &"stamp"]:
			copy.set_instance_shader_parameter(key, card.get_instance_shader_parameter(key))
		return plate

	func unwind(copy: Sprite2D, age: int) -> bool:
		var weight: float = 1.0 - smoothstep(0.0, 6.0, float(age))
		copy.set_instance_shader_parameter(&"kick", kick * weight)
		copy.set_instance_shader_parameter(&"stamp", stamp * weight)
		return age < 6


var continues: bool
var _grid: Texture2D
var _rows: int = 1
var _first: int = 2
var _second: int = FinaleMotion.SPAN
var _posed: int = -1
var _new: bool
var _scale: Vector2
var _angle: float


static func select_pose(cue: FinaleCue, fall: Sprite2D, table: SignatureKillTable) -> FinaleLead:
	if cue.fixed:
		return null
	var lead: FinaleLead = FinaleLead.new()
	lead._scale = fall.scale
	lead._angle = cue.facing.angle()
	if cue.family == &"blade" and cue.weapon != &"chainsaw":
		lead._first = 16 if cue.weapon == &"plasma_sword" else 8
	elif cue.family == &"energy":
		lead._first = 9
	if not cue.machine:
		var row: SignatureKill = table.for_human(cue.weapon, cue.actor)
		if row != null and lead._signature(cue, row):
			return lead
	var cast: CastCards.Sheets = CastCards.current(cue.actor)
	if cast != null and not cast.hit.is_empty():
		lead._grid = StreetStrips.get_tex(cast.hit)
	elif cue.machine:
		lead._new = true
		return lead
	else:
		var cap: String = FinaleBody.COPS.get(cue.actor, "")
		var path: String = StreetWalkerHit.GRIDS.get(cap, "")
		if not path.is_empty():
			lead._grid = StreetStrips.get_tex(StreetWalkerCards.DIR + path)
	return lead if lead._grid != null else null


func _signature(cue: FinaleCue, row: SignatureKill) -> bool:
	var extra: KillTrackRows.Extra = KillTrackRows.of(row.id)
	var face: String = FinaleBody.COPS.get(cue.actor, "*")
	var path: String = KillDeathCells.path_of(extra, ViewMode.shared().art, face)
	if path.is_empty() or path.ends_with("_fall.png"):
		return false
	_grid = StreetStrips.get_tex(StreetWalkerCards.DIR + path)
	if _grid == null:
		return false
	_rows = extra.cells_at.size()
	if (
		_rows > 2
		and cue.weapon in [&"machine_pistol", &"assault_rifle", &"assault-rifle", &"molotov"]
	):
		_second = maxi(5, extra.cells_at[1])
	return true


func show_pose(card: Sprite2D, age: int, reg: FinaleRegistration) -> void:
	if age < _first or reg == null:
		return
	var row: int = 1 if age >= _second else 0
	if _posed == row:
		return
	_posed = row
	if _new:
		if card.vframes != NewFoeCard.ROWS or card.frame_coords.y == NewFoeCard.ROW_HIT:
			return
		card.frame_coords = Vector2i(card.frame_coords.x, NewFoeCard.ROW_HIT)
	else:
		card.region_enabled = false
		card.frame = 0
		card.texture = _grid
		card.hframes = RigHeadCard.FRAMES
		card.vframes = _rows
		card.rotation = 0.0
		card.skew = 0.0
		card.centered = _rows > 1
		card.offset = Vector2.ZERO
		card.scale = _scale
		KillFallCells.face(card, _angle)
		card.frame_coords = Vector2i(card.frame_coords.x, row)
		if _rows > 1:
			KillDeathCells.fit(card, row)
		else:
			_fit_recoil(card)
	reg.register_lead(card)


# Match the living card. Its taller cells have room above the shoulders and below
# the boots. Treating all of that margin as body height halves the gunner's mass.
static func _fit_recoil(card: Sprite2D) -> void:
	var size: Vector2 = card.get_rect().size
	var path: String = card.texture.resource_path
	var foot: float = StreetWalkerCards.FOOT_Y
	card.scale *= StreetWalkerFall.STILL_PX / size.y
	# At the low angle the whole plate already fills the unpadded cell.
	if CastCards.padded(path) and not path.ends_with("p55/shield_robot_hit.png"):
		card.scale *= CastCardKinds.cell_ratio(path, StreetCopWalk.CELL_RATIO)
		foot = CastCardKinds.foot_y(path, StreetCopWalk.FOOT_Y)
	card.offset = -size * Vector2(0.5, foot)


# Continue the same drawing to rest. A generic fall can put a discarded helmet
# back on the actor. Only use measured grids so the pavement test stays valid.
func dress(card: Sprite2D) -> void:
	if _rows < 3 or FinaleRegistration.signature(_grid, _rows) == null:
		return
	continues = true
	card.texture = _grid
	card.vframes = _rows


func show_fall(card: Sprite2D, fold: float) -> void:
	var row: int = 1 + roundi(fold * (_rows - 2))
	card.frame_coords = Vector2i(card.frame_coords.x, row)
	KillDeathCells.fit(card, row)
