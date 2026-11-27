class_name EnemyRoundLook
extends RefCounted
## Hostile ammunition. The pale blue rim sits on the blue side of the green soul ink.
## n32-melee: a patrol cop's pistol and a SWAT rifle each draw a round of their own, warm so
## the colour law holds (never vermilion, teal or the ice blue of the large rounds).

const SMALL_CORE: Color = Color("#ffe6a8")
const SMALL_RIM: Color = Color("#e08a1e")
const LARGE_CORE: Color = Color("#e8f7ff")
const LARGE_RIM: Color = Color("#92c9f5")
const MUZZLE: Color = Color("#ffdc8c")
const RIFLE_CORE: Color = Color("#fff4d6")
const RIFLE_RIM: Color = Color("#d8b45a")
## n32-melee 01g: the gunner bolt ("cannon"): ice blue, the fattest of the three hostile rounds.
const CANNON_LENGTH_M: float = 0.8
const CANNON_RIM_PX: float = 14.0
const CANNON_CORE_PX: float = 8.0
const CANNON_FLASH_M: float = 0.45


## How one hostile weapon's round and muzzle flash draw.
class Look:
	extends RefCounted
	enum Flash { PUFF, STAR3 }
	var length_m: float = 0.0
	var rim_px: float = 0.0
	var core_px: float = 0.0
	var head_dot: bool = false
	var rim: Color = SMALL_RIM
	var core: Color = SMALL_CORE
	var flash: Flash = Flash.PUFF
	var flash_m: float = 0.0


static var _pistol: Look = null
static var _rifle: Look = null
static var _cannon: Look = null


## The look of a hostile weapon's round, or null = the size look.
static func for_weapon(id: StringName) -> Look:
	if id == &"pistol":
		if _pistol == null:
			_pistol = _make(0.45, 9.0, 5.0, true, SMALL_RIM, SMALL_CORE, Look.Flash.PUFF, 0.25)
		return _pistol
	if id == &"rifle":
		if _rifle == null:
			_rifle = _make(1.5, 4.0, 2.0, false, RIFLE_RIM, RIFLE_CORE, Look.Flash.STAR3, 0.55)
		return _rifle
	if id == &"cannon":
		if _cannon == null:
			_cannon = _make(
				CANNON_LENGTH_M,
				CANNON_RIM_PX,
				CANNON_CORE_PX,
				true,
				LARGE_RIM,
				LARGE_CORE,
				Look.Flash.PUFF,
				CANNON_FLASH_M
			)
		return _cannon
	return null


static func _make(
	length_m: float,
	rim_px: float,
	core_px: float,
	head_dot: bool,
	rim: Color,
	core: Color,
	flash: Look.Flash,
	flash_m: float
) -> Look:
	var l: Look = Look.new()
	l.length_m = length_m
	l.rim_px = rim_px
	l.core_px = core_px
	l.head_dot = head_dot
	l.rim = rim
	l.core = core
	l.flash = flash
	l.flash_m = flash_m
	return l


## The streak a round draws: [tail, head], never longer than the way it has come from `origin`,
## so a fresh round does not draw back through the shooter.
static func streak(look: Look, head: Vector2, origin: Vector2, dir: Vector2) -> PackedVector2Array:
	var len_m: float = minf(look.length_m, origin.distance_to(head))
	return PackedVector2Array([head - dir * len_m, head])
