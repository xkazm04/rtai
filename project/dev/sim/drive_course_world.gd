class_name DriveCourseWorld
extends VehicleWorld
## The drive course's ground (w07 VC-10, dev only): four 64 m street periods and a fifth street of
## the generated city's cross-section (a 24 m street: 6 m walk, 2 m kerb asphalt, 8 m lane, 2, 6)
## around solid 40 m blocks, void outside 0..SIZE_M. No traffic, no people. Counts contact ticks (a
## tick in which any hull point met a solid cell) so a run can report wall contacts.

const PERIOD_M: int = 64
const STREET_M: int = 24
const SIZE_M: int = 280

var contact_ticks: int = 0
var contacts: int = 0  ## contact episodes (a run of contact ticks counts once)
var _hit: bool = false
var _was_hit: bool = false
var _focus: Vector2 = Vector2.ZERO


static func cell(x: float, y: float) -> int:
	if x < 0.0 or y < 0.0 or x >= SIZE_M or y >= SIZE_M:
		return SimConst.C_VOID
	var mx: int = posmod(floori(x), PERIOD_M)
	var my: int = posmod(floori(y), PERIOD_M)
	if mx >= STREET_M and my >= STREET_M:
		return SimConst.C_BUILD
	var b: int = mx if mx < STREET_M and my >= STREET_M else my
	if mx < STREET_M and my < STREET_M:
		return SimConst.C_LANE
	if b < 6 or b >= 18:
		return SimConst.C_WALK
	if b < 8 or b >= 16:
		return SimConst.C_PARK
	return SimConst.C_LANE


func refresh() -> void:
	if _hit:
		contact_ticks += 1
		if not _was_hit:
			contacts += 1
	_was_hit = _hit
	_hit = false


func solid(x: float, y: float) -> bool:
	var c: int = cell(x, y)
	var s: bool = c == SimConst.C_VOID or c >= SimConst.C_BUILD
	_hit = _hit or s
	return s


func surface(x: float, y: float) -> int:
	return cell(x, y)


func set_focus(at: Vector2, _in_car: bool) -> void:
	_focus = at


func player_pos() -> Vector2:
	return _focus
