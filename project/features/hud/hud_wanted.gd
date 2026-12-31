class_name HudWanted
extends Node2D
## n45 wanted-sign (--wanted-sign-n45): the free-roam city says that Rivet is wanted. Quest 1 has
## its wanted signs under the headline; the city has no headline, so they hang on a small paper of
## their own in that corner (mounted by boot/roam_world.gd only). It comes down when he is wanted,
## nods once when the level changes and leaves when it is over. Two looks that must not be mixed up:
## getting away (the level has been cooling for a while: CityHeat.held) turns the blue of the signs
## to grey ink on a whole sheet; somebody under the paper makes the sheet alone see-through, word
## and signs stay whole. It steps on the stage's tick. View only.

const FLAG: String = "--wanted-sign-n45"
const LABEL_KEY: StringName = &"HUD__WANTED"
const LABEL_PX: int = 24
const PIP_PX: float = 38.0
const PIP_STEP: float = 46.0
const PAD: float = 18.0
## The label's baseline and the signs' top, from the top of the words' box.
const LABEL_Y: float = 22.0
const PIPS_Y: float = 32.0
const BOX_H: float = 78.0
## The way in and out (ticks), and how long the empty signs stay up when it is over.
const IN_TICKS: float = 10.0
const OUT_TICKS: float = 18.0
const OVER_TICKS: int = 50
const NOD_TICKS: int = 28
const NOD_PX: float = 18.0
const NOD_TILT: float = 0.05
const POP_K: float = 0.4
## Hunted by nobody for this long the signs go grey; one look at him makes them blue again. A level
## falls in 10 to 25 s: in a chase by car the police lose him for up to 4.5 s and still come.
const UNSEEN_TICKS: int = 300
const GREY_WAY_TICKS: float = 12.0
## The empty sign's cream times this is the grey one.
const GREY_INK: Color = Color(0.5, 0.5, 0.52)
## The edge of paper that the word and the signs keep when the sheet under them goes see-through.
const EDGE_PX: int = 8
const EDGE_SIGN_PX: float = 2.0

## The level now, whether they hunt him, the stage's tick; who is under a rect (HudSeeCalm).
var level_of: Callable = func() -> int: return 0
var hunted_of: Callable = func() -> bool: return false
var tick_of: Callable = func() -> int: return 0
var under_of: Callable = func(_paper: Rect2) -> Vector2: return Vector2(INF, 0.0)
## A headline is up: the signs hang under it, as in quest 1.
var headline_of: Callable = func() -> bool: return false
var level_max: int = 3
var still: bool = false
var level: int = 0
## The sign that came or went with the last change (its index), -1 = none.
var changed: int = -1
## 0 = gone, 1 = hanging.
var presence: float = 0.0
## 0 = they hunt him (blue signs), 1 = he is getting away (grey ones).
var grey: float = 0.0
var see: HudSeeCalm = HudSeeCalm.new()
var _nod: int = 0
var _over: int = 0
var _unseen: int = 0
var _tick: int = -1


static func on() -> bool:
	return LaunchArgs.on(FLAG)


## The paper over `hud`'s corner, or null with the switch off.
static func mount(hud: HudView, max_level: int, p_still: bool) -> HudWanted:
	if not on():
		return null
	var w: HudWanted = HudWanted.new()
	w.name = &"HudWanted"
	w.level_max = max_level
	w.still = p_still
	w.headline_of = func() -> bool: return hud.state.head != ""
	hud.add_child(w)
	return w


## The words' box at rest, in screen px (the paper is HudView.paper_of it).
static func box(max_level: int) -> Rect2:
	var label: float = _label_w()
	var pips: float = maxf(max_level - 1, 0) * PIP_STEP + PIP_PX
	var at: Vector2 = Vector2(HudView.MARGIN, HudView.MARGIN)
	return Rect2(at, Vector2(maxf(label, pips) + PAD * 2.0, BOX_H))


func shown() -> bool:
	return presence > 0.0


func nodding() -> bool:
	return _nod > 0


## `ticks` of the stage on: the level `now`, and whether they hunt him.
func step(now: int, hunted: bool, ticks: int) -> void:
	_nod = maxi(_nod - ticks, 0)
	_over = maxi(_over - ticks, 0)
	if now != level:
		changed = maxi(now, level) - 1
		_nod = NOD_TICKS
		_over = OVER_TICKS if now == 0 else 0
		_unseen = 0 if now > level else _unseen
		level = now
	_unseen = 0 if hunted else _unseen + ticks
	var hang: bool = level > 0 or _over > 0
	var way: float = float(ticks) / (IN_TICKS if hang else OUT_TICKS)
	presence = move_toward(presence, 1.0 if hang else 0.0, way)
	var away: float = 1.0 if _unseen >= UNSEEN_TICKS else 0.0
	grey = move_toward(grey, away, float(ticks) / GREY_WAY_TICKS)
	if not shown():
		grey = 0.0
		changed = -1


## Where the paper is against its rest: x, y in px and the tilt. It drops in from above.
func sway() -> Vector3:
	var gone: float = 1.0 - presence
	var out: Vector3 = Vector3(0.0, -gone * gone * (BOX_H + HudView.MARGIN * 2.0), 0.0)
	if still or _nod == 0:
		return out
	var t: float = 1.0 - float(_nod) / float(NOD_TICKS)
	var swing: float = sin(t * TAU) * (1.0 - t)
	return out + Vector3(0.0, swing * NOD_PX, swing * NOD_TILT)


## How big sign `i` is drawn: the one that came or went swells for the nod.
func pip_k(i: int) -> float:
	if still or i != changed or _nod == 0:
		return 1.0
	return 1.0 + POP_K * float(_nod) / float(NOD_TICKS)


func _process(_delta: float) -> void:
	var now: int = tick_of.call()
	var ticks: int = maxi(now - _tick, 0) if _tick >= 0 else 0
	_tick = now
	var level_now: int = level_of.call()
	var hunted: bool = hunted_of.call()
	var headline: bool = headline_of.call()
	step(level_now, hunted, ticks)
	visible = shown() and not headline
	if not visible:
		see.reset()
		return
	var rest: Rect2 = box(level_max)
	var under: Vector2 = under_of.call(HudView.paper_of(rest))
	see.step(under.x, under.y > 0.0, ticks)
	var off: Vector3 = sway()
	position = rest.get_center() + Vector2(off.x, off.y)
	rotation = off.z
	modulate = Color(1.0, 1.0, 1.0, minf(presence * 3.0, 1.0))
	queue_redraw()


func _draw() -> void:
	var words: Rect2 = box(level_max)
	words.position = -words.size * 0.5
	var art: HudArt = HudPaper.art()
	var sheet: Texture2D = art.texture(art.memo_art)
	var paper: Rect2 = HudView.paper_of(words)
	HudView.nine(
		self, sheet, paper, art.memo_margin_px, art.memo_scale, Color(Color.WHITE, see.alpha)
	)
	# The edge is there only as far as the sheet is not: on a whole sheet it is not seen.
	var edge: Color = Color(UiTheme.PAPER, (1.0 - see.alpha) / (1.0 - HudSee.SEE_A))
	_word(Vector2(-_label_w() * 0.5, words.position.y + LABEL_Y), edge)
	var first: float = -(level_max - 1) * PIP_STEP * 0.5
	for i: int in level_max:
		_pip(i, Vector2(first + i * PIP_STEP, words.position.y + PIPS_Y + PIP_PX * 0.5), edge)


func _word(at: Vector2, edge: Color) -> void:
	var font: Font = ThemeDB.fallback_font
	var left: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT
	var word: String = Loc.t(LABEL_KEY)
	if edge.a > 0.0:
		draw_string_outline(font, at, word, left, -1, LABEL_PX, EDGE_PX, edge)
	draw_string_outline(font, at, word, left, -1, LABEL_PX, 2, UiTheme.INK)  # bold
	draw_string(font, at, word, left, -1, LABEL_PX, UiTheme.INK)


func _pip(i: int, c: Vector2, edge: Color) -> void:
	var art: HudArt = HudPaper.art()
	var size: Vector2 = Vector2.ONE * PIP_PX * pip_k(i)
	var r: Rect2 = Rect2(c - size * 0.5, size)
	if edge.a > 0.0:
		draw_circle(c, size.x * 0.5 + EDGE_SIGN_PX, edge, true, -1.0, true)
	if i >= level:
		draw_texture_rect(art.texture(&"wanted_pip_empty"), r, false)
		return
	draw_texture_rect(art.texture(&"wanted_pip_police"), r, false)
	if grey > 0.0:
		draw_texture_rect(art.texture(&"wanted_pip_empty"), r, false, Color(GREY_INK, grey))


static func _label_w() -> float:
	var font: Font = ThemeDB.fallback_font
	return font.get_string_size(Loc.t(LABEL_KEY), HORIZONTAL_ALIGNMENT_LEFT, -1, LABEL_PX).x
