class_name FoeSupportProfile
extends RefCounted
## Registration is local to the drawn cell. Only the stance clock uses metres.
## Four poses belong to one support, except the carrier (two) and the new pair (one).
const PPM: float = SimConst.PX_PER_M
const WALK: Vector2 = Vector2(0.13, 0.175)
const RUN: Vector2 = Vector2(0.20, 0.27)
const RADIUS: float = 0.5 * PPM
const HALF_BOX: float = RADIUS * sqrt(0.5)
const NEW_STEP: float = 0.40
## The 70-degree thug hangs a claw below both boots on the front diagonals.
## Lower the boot line in source texels, shared across every row of each bearing.
const THUG70_FLOOR: Array[float] = [10.0, 16.0, 2.0, 2.0, 0.0]

var strip: String
var marks: Array[Vector4]
var original: Array[Vector4]
var count: int
var half: int
var running: bool
var first: int = 0
var heavy: bool
var rest_bias_px: float = 3.0
var centred: bool
var hidden: int = -1
var corner_px: float = INF
## Constant across a strip. Recentring individual cells made the shoulders bob.
var ground_offset_y: float = 0.0
var _floor: Array[float] = []
var _shoulders: Array[Vector2] = []


static func cast(path: String, pose: StreetPatrolPose) -> FoeSupportProfile:
	var book := FoeSupportProfile.new()
	book.strip = path
	book.original = pose.marks
	book.count = pose.count
	book.half = pose.half
	book.running = pose.flight
	var low: bool = path.get_base_dir().get_file() == "p55"
	var file: String = path.get_file()
	book.marks = book._measured(file, low)
	book._shoulders = _upper(file, low)
	if file == CastDoorAnchors.FOUR:
		book.ground_offset_y = -9.0
	if file == CastThugAnchors.EIGHT and not low:
		book.ground_offset_y = 6.0
		book._floor = THUG70_FLOOR
	# The long diagonal sweep needs both axes at once. Centre it on the whole
	# support and inscribe its square of possible offsets in the radial limit.
	book.centred = file in [CastGunnerAnchors.EIGHT, CastGunnerAnchors.RUN_EIGHT]
	# On a stationary patrol turn both legs can carry the body.
	# Only a live warning requires row zero.
	if file == StreetCopWalk.EIGHT:
		book.rest_bias_px = 0.0
	book.heavy = (
		file
		in [
			CastDoorAnchors.SHEET,
			CastThugAnchors.EIGHT,
			CastGunnerAnchors.EIGHT,
			CastGunnerAnchors.RUN_EIGHT
		]
	)
	# The active contact also supplies the pivot for a lean over a held boot.
	pose.marks = book.marks
	return book


func _measured(file: String, low: bool) -> Array[Vector4]:
	var table: Array[Vector4] = original
	match file:
		CastContractorAnchors.EIGHT:
			# The trailing shoe disappears behind the front leg. Do not pin a cuff.
			hidden = 8 + (3 if low else 7)
			table = ContractorSoles.WALK55 if low else ContractorSoles.WALK70
		CastContractorAnchors.RUN_EIGHT:
			table = ContractorSoles.RUN55 if low else ContractorSoles.RUN70
		CastGunnerAnchors.EIGHT:
			table = GunnerSoles.WALK55 if low else GunnerSoles.WALK70
		CastGunnerAnchors.RUN_EIGHT:
			table = GunnerSoles.RUN55 if low else GunnerSoles.RUN70
		CastThugAnchors.EIGHT:
			table = FoeWalkSoles.THUG55 if low else FoeWalkSoles.THUG70
		CastLancerAnchors.EIGHT:
			table = FoeWalkSoles.LANCER55 if low else FoeWalkSoles.LANCER70
	return table


static func _upper(file: String, low: bool) -> Array[Vector2]:
	match file:
		StreetCopWalk.EIGHT:
			return FoeCardShoulders.PATROL55 if low else FoeCardShoulders.PATROL70
		StreetCopWalk.RUN:
			return FoeCardShoulders.RUN55 if low else FoeCardShoulders.RUN70
		CastRiotAnchors.EIGHT:
			return FoeCardShoulders.RIOT55 if low else FoeCardShoulders.RIOT70
		CastSwatAnchors.EIGHT:
			return FoeCardShoulders.SWAT55 if low else FoeCardShoulders.SWAT70
		CastSwatAnchors.RUN_EIGHT:
			return FoeCardShoulders.SWAT_RUN55 if low else FoeCardShoulders.SWAT_RUN70
		CastDoorAnchors.FOUR:
			return FoeCardShoulders.CARRIER55 if low else FoeCardShoulders.CARRIER70
	return []


static func pair(kind: StringName) -> FoeSupportProfile:
	var book := FoeSupportProfile.new()
	book.count = 3
	book.first = 1
	book.half = 1
	book.heavy = kind != &"pouncer"
	match kind:
		&"pouncer":
			book.corner_px = 0.20 * PPM
			book.marks = NewFoeSoles.POUNCER
		&"winch":
			book.corner_px = 0.15 * PPM
			book.marks = NewFoeSoles.WINCH
		&"lobber":
			book.ground_offset_y = 7.5
			book.marks = NewFoeSoles.LOBBER
			book.hidden = 3 * book.count + 1
		&"snapper":
			book.marks = NewFoeSoles.SNAPPER
	return book


func boot_line(column: int, scale_y: float) -> Vector2:
	return Vector2.ZERO if _floor.is_empty() else Vector2.DOWN * _floor[column] * scale_y


func grounded(column: int, cell: int) -> bool:
	var air: bool = running and posmod(cell, half) == half - 1
	return not air and column * count + cell != hidden


## Keep the leading shoe down as the motor turns from a strafe to forward travel.
## For a sideways step follow the drawing's actual sweep, skipping flight or occlusion.
func retreats(face: Vector2i, start: int, look: Vector2, bearing: Vector2) -> bool:
	var fore: float = bearing.dot(look)
	if absf(fore) > 0.75:
		return fore < 0.0
	var tail: int = start + half - 1
	if not grounded(face.x, tail):
		tail -= 1
	var delta: Vector4 = ink(face, start) - ink(face, tail)
	var sweep: Vector2 = Vector2(delta.x, delta.y).normalized()
	return bearing.dot(sweep + look * 0.1) < 0.0


func length_px(along: Vector2) -> float:
	if first == 1:
		return NEW_STEP * PPM
	var span: Vector2 = RUN if running else WALK
	var metres: float = lerpf(span.x, span.y, absf(along.x))
	if heavy and half > 2:
		metres *= 1.18
	return metres * PPM


func ink(face: Vector2i, cell: int) -> Vector4:
	var point: Vector4 = marks[face.x * count + cell]
	if not _shoulders.is_empty():
		point.z = _shoulders[face.x].x
		point.w = _shoulders[face.x].y
	if face.y:
		point.x = -point.x
		point.z = -point.z
	return point
