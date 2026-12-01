class_name TypeHintPip
extends Node2D
## n35 types2 Y3: the effectiveness pip (TypeHint) on an ink badge. EFFECTIVE: a cream up-chevron
## pair; NORMAL: a small cream ring; POOR: a vermilion down-chevron (danger is the colour law's
## vermilion; the shape alone already reads). This node puts one on the HUD weapon slot's corner
## for the weapon in hand; WheelReadoutView draws one per row. HUD px; render only.

const R: float = 15.0
const RIM: float = 2.5
## The badge's centre inside the slot's box (HudWeaponSlot.box_of), from its top-right corner.
const SLOT_INSET: Vector2 = Vector2(-4.0, 4.0)

var _hud: HudView
var _arena: CombatArena
var _wheel: RivetWheel
var _read: int = 99


static func attach(hud: HudView, arena: CombatArena, wheel: RivetWheel) -> void:
	var pip: TypeHintPip = TypeHintPip.new()
	pip._hud = hud
	pip._arena = arena
	pip._wheel = wheel
	hud.add_child(pip)  # over the slot corner; the readout stays the HUD's next sibling


func _process(_delta: float) -> void:
	var h: Fighter = TypeHint.target(_arena)
	var read: int = 99
	if h != null and HudWeaponSlot.on():
		read = TypeHint.read(h, _wheel.selected(), _arena.squad_ai)
	if read != _read:
		_read = read
		queue_redraw()


func _draw() -> void:
	if _read == 99:
		return
	var screen: Vector2 = get_viewport_rect().size
	var box: Rect2 = HudWeaponSlot.box_of(screen, _hud.dialogue.showing())
	paint(self, Vector2(box.end.x, box.position.y) + SLOT_INSET, _read, R)


## One pip centred at `at` with badge radius `r` on `ci`.
static func paint(ci: CanvasItem, at: Vector2, read: int, r: float) -> void:
	ci.draw_circle(at, r, Ink.INK)
	if read == TypeHint.NORMAL:
		ci.draw_arc(at, r * 0.38, 0.0, TAU, 20, Ink.CREAM, RIM, true)
		return
	var colour: Color = Ink.CREAM if read == TypeHint.EFFECTIVE else Ink.VERMILION
	for line: PackedVector2Array in chevrons(at, read, r):
		ci.draw_polyline(line, colour, RIM + 1.0, true)


## The chevrons in HUD px: two pointing up for EFFECTIVE, one pointing down for POOR.
static func chevrons(at: Vector2, read: int, r: float) -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = []
	var w: float = r * 0.55
	var h: float = r * 0.3
	if read == TypeHint.EFFECTIVE:
		for dy: float in [-r * 0.22, r * 0.28]:
			var y: float = at.y + dy
			out.append(
				PackedVector2Array(
					[Vector2(at.x - w, y + h), Vector2(at.x, y - h * 0.4), Vector2(at.x + w, y + h)]
				)
			)
	elif read == TypeHint.POOR:
		var y: float = at.y
		out.append(
			PackedVector2Array(
				[Vector2(at.x - w, y - h), Vector2(at.x, y + h * 1.2), Vector2(at.x + w, y - h)]
			)
		)
	return out
