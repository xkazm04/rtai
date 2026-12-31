class_name VitalsCard
extends RefCounted
## n45 roam-health: Rivet's health as the city HUD draws it, on the torn memo paper of the money
## ticket: his face, his name, the health in the inked numerals and an inked bar. The hp just
## lost stays in vermilion until it drains; a low bar turns vermilion whole; while he repairs
## the name says so. Drawing only (HudVitals decides when and how far in).

const SIZE: Vector2 = Vector2(324, 100)
## The card's left edge, and its bottom above the screen's bottom (the ghost strip's plate tops
## out about 150 px up).
const LEFT: float = 14.0
const BOTTOM: float = 160.0
const SLIDE_PX: float = 56.0
const SHAKE_PX: float = 6.0
const SHAKE_S: float = 0.25
## At or under this fraction the bar is vermilion.
const LOW: float = 0.3
## n45 told-down: a black bar on paper read as an empty one. What he has left is the brown of his
## own body under a light edge, what the last hit cost fades in the same brown, and the rest is
## bare paper; vermilion only when he is badly hurt.
const METAL: Color = Color("#8A5A40")
const METAL_LIT: Color = Color("#B98A66")
const LIT_PX: float = 5.0
const FACE: Vector2 = Vector2(58, 70)
const FACE_AT: Vector2 = Vector2(12, 15)
const TEXT_X: float = 80.0
## The baselines sit under the memo paper's tape strip.
const NAME_Y: float = 50.0
const NUMBER_Y: float = 54.0
const BAR: Rect2 = Rect2(80, 61, 224, 22)
const EDGE_PX: float = 3.0
const NAME_PX: int = 20
const NUMBER_PX: float = 28.0
const PORTRAIT: String = "res://features/hud/art/portraits/rivet.png"
const NAME_KEY: StringName = &"HUD__VITALS_NAME"
const REPAIR_KEY: StringName = &"HUD__VITALS_REPAIR"
const LOW_KEY: StringName = &"HUD__VITALS_LOW"
const DOWN_KEY: StringName = &"HUD__VITALS_DOWN"

static var _face: Texture2D = null


## The card at rest on a screen `screen_h` high.
static func rect(screen_h: float) -> Rect2:
	return Rect2(Vector2(LEFT, screen_h - BOTTOM - SIZE.y), SIZE)


## The word over the bar.
static func title(frac: float, repairing: bool) -> String:
	if repairing:
		return Loc.t(REPAIR_KEY)
	return Loc.t(LOW_KEY if frac <= LOW else NAME_KEY)


## Where the card is this frame: slid out left while not fully in, shaking just after a hit.
static func offset(presence: float, hit_age_s: float, still: bool) -> Vector2:
	var slide: float = (1.0 - presence) * (1.0 - presence) * -SLIDE_PX
	if still or hit_age_s >= SHAKE_S:
		return Vector2(slide, 0.0)
	var k: float = 1.0 - hit_age_s / SHAKE_S
	return Vector2(slide + sin(hit_age_s * 80.0) * SHAKE_PX * k, 0.0)


static func draw(ci: CanvasItem, at: Vector2, vitals: HudVitals) -> void:
	var f: float = vitals.fraction()
	HudPaper.draw(ci, Rect2(at, SIZE))
	_portrait(ci, at + FACE_AT)
	var font: Font = ThemeDB.fallback_font
	var down: bool = vitals.strong and f <= 0.0
	var word: String = Loc.t(DOWN_KEY) if down else title(f, vitals.repairing)
	var word_at: Vector2 = at + Vector2(TEXT_X, NAME_Y)
	var left: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT
	ci.draw_string_outline(font, word_at, word, left, -1, NAME_PX, 2, UiTheme.INK)  # bold
	ci.draw_string(font, word_at, word, left, -1, NAME_PX, UiTheme.INK)
	var art: HudArt = HudPaper.art()
	var sum: String = "%d/%d" % [vitals.health(), vitals.health_max()]
	var right: float = BAR.end.x - HudCash.digits_w(art, sum, NUMBER_PX)
	HudCash.ink_digits(ci, art, at + Vector2(right, NUMBER_Y), sum, NUMBER_PX)
	if vitals.strong:
		_strong_bar(ci, Rect2(at + BAR.position, BAR.size), f, vitals.tail)
	else:
		_bar(ci, Rect2(at + BAR.position, BAR.size), f, vitals.tail)


static func _bar(ci: CanvasItem, box: Rect2, f: float, tail: float) -> void:
	ci.draw_rect(box.grow(EDGE_PX), UiTheme.INK)
	ci.draw_rect(box, UiTheme.PAPER)
	var low: bool = f <= LOW
	var lost: Color = Color(UiTheme.DANGER, 0.45) if low else UiTheme.DANGER
	# Only the lost part, never under the fill: in the card's fade the red would show through.
	var gone: Rect2 = Rect2(box.position.x + box.size.x * f, box.position.y, 0.0, box.size.y)
	gone.size.x = box.size.x * maxf(tail - f, 0.0)
	ci.draw_rect(gone, lost)
	var fill: Color = UiTheme.DANGER if low else UiTheme.INK
	ci.draw_rect(Rect2(box.position, Vector2(box.size.x * f, box.size.y)), fill)
	# Quarters, so "about half" reads without the number.
	for i: int in range(1, 4):
		var x: float = box.position.x + box.size.x * 0.25 * i
		var tick: Color = Color(UiTheme.PAPER, 0.7)
		ci.draw_line(Vector2(x, box.position.y), Vector2(x, box.position.y + 7.0), tick, 2.0)


static func _strong_bar(ci: CanvasItem, box: Rect2, f: float, tail: float) -> void:
	ci.draw_rect(box.grow(EDGE_PX), UiTheme.INK)
	ci.draw_rect(box, UiTheme.PAPER)
	var low: bool = f <= LOW
	var body: Color = UiTheme.DANGER if low else METAL
	var x: float = box.position.x + box.size.x * f
	var gone: Vector2 = Vector2(box.size.x * maxf(tail - f, 0.0), box.size.y)
	ci.draw_rect(Rect2(Vector2(x, box.position.y), gone), Color(body, 0.4))
	ci.draw_rect(Rect2(box.position, Vector2(box.size.x * f, box.size.y)), body)
	if not low:
		ci.draw_rect(Rect2(box.position, Vector2(box.size.x * f, LIT_PX)), METAL_LIT)
	if f > 0.0 and f < 1.0:  # the ink edge where he stands now
		ci.draw_line(Vector2(x, box.position.y), Vector2(x, box.end.y), UiTheme.INK, EDGE_PX)
	for i: int in range(1, 4):
		var at: float = box.position.x + box.size.x * 0.25 * i
		var foot: Vector2 = Vector2(at, box.end.y)
		ci.draw_line(foot - Vector2(0.0, 7.0), foot, UiTheme.INK, 2.0)


static func _portrait(ci: CanvasItem, at: Vector2) -> void:
	if _face == null and ResourceLoader.exists(PORTRAIT):
		_face = load(PORTRAIT) as Texture2D
	if _face == null:
		return
	var src: Vector2 = Vector2(_face.get_size())
	var k: float = minf(FACE.x / src.x, FACE.y / src.y)
	var size: Vector2 = src * k
	ci.draw_texture_rect(_face, Rect2(at + (FACE - size) * 0.5, size), false)
