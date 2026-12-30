class_name BossBar
extends Control
## The boss health bar on the HUD: the boss's name over a wide bar at the top of the screen, a
## tick at each phase threshold (from bosses.json), the lost hp trailing in pale ink for a moment
## (the read of a big hit), the bar flashing cream while the boss cannot be hurt (a transition).
## Render only: reads the fight each frame. n8-hud: the boss's crest (its bust from
## PortraitBook) on an inked paper disc left of the bar; no row = no crest.

const WIDTH_K: float = 0.56
const BAR_H: float = 14.0
const TOP: float = 34.0
## The trail's fall per drawn frame (a render-only ease; about 0.35 of the bar a second at 60 fps).
const TRAIL_PER_FRAME: float = 0.006
## n8-hud: the crest disc's radius and its gap to the bar's left end (screen px at 1080p).
const CREST_R: float = 40.0
const CREST_GAP: float = 14.0
## n8-hud: the name, the bar and the phase count on the HUD's torn memo paper (HudPaper), grown
## PAPER_GROW (left, right, bottom) round the bar, its top at PAPER_TOP: above the screen, so it
## hangs from the top edge like a pinned banner (the bar band stays BossCam.HUD_PX); the words in
## ink on it. false = the bare bar, cream on ink.
const PAPER: bool = true
const PAPER_GROW: Vector3 = Vector3(26.0, 44.0, 30.0)
const PAPER_TOP: float = -40.0
## n9-handheld: the phase count's font px: the desktop's 16, and COUNT_PX_COMPACT on the compact-HUD
## (handheld) rows, where 16 px put its x-height at Valve's 9 px floor at 1280x800 and below it at
## 720p (LEDGER section 6). The count's right end stays put as it grows.
const COUNT_PX: int = 16
const COUNT_PX_COMPACT: int = 18
## n45 bar-clear: the strip he shrinks to on the top edge while somebody stands where the paper
## hangs: the bar's top and height, the paper under it, its torn edge's size against the whole
## paper's, how far the crest goes up with it. 20 px in all: a boss is 200 px high, a tenth of him.
const STRIP_TOP: float = 2.0
const STRIP_H: float = 7.0
const STRIP_PAPER: float = 7.0
const STRIP_TORN: float = 0.4
const CREST_UP: float = 110.0

var fight: BossFight = null
## n8-hud: the boss's face for the crest (BossView.attach fills it from PortraitBook); null = none.
var crest: Texture2D = null
## More paper under the bar (the stance bar's line).
var deeper: float = 0.0
## n45 bar-clear: who stands under the paper; null (off, the prologue) = the bar never moves.
var clear: BossBarClear = null
## The world's sim metres to screen px (BossView fills it with `clear`).
var world: Callable = Callable()
## The pale trail (lost hp); below 0 until the first frame sets it to the fight's hp (a
## --phase=N start never falls from a full bar).
var _trail: float = -1.0
var _count_px: int = count_px(DeviceProfile.shared())


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(_delta: float) -> void:
	if fight == null:
		return
	HandheldRumble.feel_landed(fight.body.hurt_tick)  # d9-handheld: no-op without a rumble row
	var hp: float = fight.hp_frac()
	_trail = hp if _trail < 0.0 else maxf(hp, _trail - TRAIL_PER_FRAME)
	size = get_viewport_rect().size
	if clear != null and world.is_valid():
		var xf: Transform2D = world.call()
		clear.watch(whole_of(bar_rect(size, 0.0), deeper, crest != null), xf)
	queue_redraw()


## 0 = the whole paper, 1 = the thin strip (n45 bar-clear).
func thin() -> float:
	return clear.eased() if clear != null else 0.0


## The health bar on a screen `screen` px large, `k` of the way to the strip.
static func bar_rect(screen: Vector2, k: float) -> Rect2:
	var w: float = screen.x * WIDTH_K
	var at: Vector2 = Vector2((screen.x - w) * 0.5, lerpf(TOP, STRIP_TOP, k))
	return Rect2(at, Vector2(w, lerpf(BAR_H, STRIP_H, k)))


## Everything the whole bar covers: the paper round `r`, `more` px deeper, and the crest beside it.
static func whole_of(r: Rect2, more: float, crested: bool) -> Rect2:
	var out: Rect2 = paper_of(r).grow_side(SIDE_BOTTOM, more)
	if crested:
		out = out.expand(Vector2(r.position.x - CREST_GAP - CREST_R * 2.0 - 4.0, 0.0))
	return out


## The paper round bar `r`, `more` px deeper, `k` of the way to the strip.
static func paper_at(r: Rect2, more: float, k: float) -> Rect2:
	var whole: Rect2 = paper_of(r).grow_side(SIDE_BOTTOM, more)
	if k <= 0.0:
		return whole
	whole.position.y -= PAPER_GROW.z * k
	whole.end.y = lerpf(whole.end.y, r.end.y + STRIP_PAPER + BossStanceBar.strip_h(more), k)
	return whole


func _draw() -> void:
	if fight == null:
		return
	var k: float = thin()
	var r: Rect2 = bar_rect(size, k)
	var w: float = r.size.x
	if PAPER:
		HudPaper.draw(self, paper_at(r, deeper, k), lerpf(1.0, STRIP_TORN, k))
	draw_rect(r.grow(lerpf(3.0, 1.0, k)), Ink.INK)
	draw_rect(r, Color(Ink.CREAM, 0.25))
	draw_rect(Rect2(r.position, Vector2(w * _trail, r.size.y)), Color(Ink.CREAM, 0.7))
	var fill: Color = Ink.CREAM if fight.state == BossFight.State.TRANSITION else Ink.VERMILION
	draw_rect(Rect2(r.position, Vector2(w * fight.hp_frac(), r.size.y)), fill)
	for p: BossSpec.Phase in fight.spec.phases:
		if p.hp_below < 1.0:
			var x: float = r.position.x + w * p.hp_below
			var over: float = lerpf(5.0, 2.0, k)
			draw_line(Vector2(x, r.position.y - over), Vector2(x, r.end.y + over), Ink.INK, 3.0)
	if crest != null and k < 1.0:
		var mid: float = TOP + BAR_H * 0.5 + 6.0 - CREST_UP * k
		_crest(Vector2(r.position.x - CREST_GAP - CREST_R, mid))
	if k >= 1.0:
		return
	var title: String = tr(String(fight.spec.id).to_upper())
	_word(r.position + Vector2(0, -8 - PAPER_GROW.z * k), title, 20, 6)
	var mark: String = "%d / %d" % [fight.phase + 1, fight.spec.phases.size()]
	var shift: float = 2.0 * float(_count_px - COUNT_PX)
	_word(r.position + Vector2(w - 40.0 - shift, -8 - PAPER_GROW.z * k), mark, _count_px, 5)


## The phase count's font px under `profile` (the compact HUD = the handheld rows).
static func count_px(profile: DeviceProfile) -> int:
	return COUNT_PX_COMPACT if profile.hud == &"compact" else COUNT_PX


## n8-hud: the paper round bar `r` (the name's line above it, the count at its right end).
static func paper_of(r: Rect2) -> Rect2:
	var g: Vector3 = PAPER_GROW
	return Rect2(r.position.x - g.x, PAPER_TOP, r.size.x + g.x + g.y, r.end.y + g.z - PAPER_TOP)


## A word in ink on the paper, or (no paper) cream with an ink outline over the scene.
func _word(at: Vector2, words: String, px: int, outline: int) -> void:
	var font: Font = ThemeDB.fallback_font
	if PAPER:
		draw_string(font, at, words, 0, -1, px, Ink.INK)
		return
	draw_string_outline(font, at, words, 0, -1, px, outline, Ink.INK)
	draw_string(font, at, words, 0, -1, px, Ink.CREAM)


## n8-hud: the crest on an ink-ringed cream disc at `c`; the bust fills the disc's lower part and
## its crown may rise past the ring (a print sticker, not a clipped coin). Vermilion ring while
## the boss cannot be hurt (danger read: the transition).
func _crest(c: Vector2) -> void:
	var ring: Color = Ink.VERMILION if fight.state == BossFight.State.TRANSITION else Ink.INK
	draw_circle(c, CREST_R + 4.0, ring)
	draw_circle(c, CREST_R, Ink.CREAM)
	var ts: Vector2 = Vector2(crest.get_size())
	var k: float = minf(CREST_R * 2.0 / ts.x, CREST_R * 2.3 / ts.y)
	var sz: Vector2 = ts * k
	draw_texture_rect(crest, Rect2(Vector2(c.x - sz.x * 0.5, c.y + CREST_R - sz.y), sz), false)
