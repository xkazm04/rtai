class_name BossStanceBar
extends Control
## The boss's stance under his health bar (--stance): ink on the paper, shrinking to the middle as
## Rivet wears it down. While he is down it is bright and runs out: the time left to hit him.
## Render only.

const GAP: float = 8.0
const HEIGHT: float = 10.0
const PULSE_TICKS: float = 5.0
## n45 bar-clear: its gap and height while the boss bar is a strip on the top edge.
const STRIP_GAP: float = 3.0
const STRIP_H: float = 4.0

var stance: BossStance
var fight: BossFight


static func of(s: BossStance, f: BossFight) -> BossStanceBar:
	var b: BossStanceBar = BossStanceBar.new()
	b.stance = s
	b.fight = f
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return b


## What the stance adds to the strip's paper; nothing without a stance (`deeper` 0).
static func strip_h(deeper: float) -> float:
	return STRIP_GAP + STRIP_H if deeper > 0.0 else 0.0


## Its frame under the boss bar on a screen `screen` px large, `k` of the way to the strip.
static func frame(screen: Vector2, k: float) -> Rect2:
	var over: Rect2 = BossBar.bar_rect(screen, k)
	var top: float = over.end.y + lerpf(GAP, STRIP_GAP, k)
	return Rect2(over.position.x, top, over.size.x, lerpf(HEIGHT, STRIP_H, k))


func _process(_delta: float) -> void:
	size = get_viewport_rect().size
	queue_redraw()


func _draw() -> void:
	if fight.state == BossFight.State.DEFEATED:
		return
	var bar_over: BossBar = get_parent() as BossBar
	var thin: float = bar_over.thin() if bar_over != null else 0.0
	var back: Rect2 = frame(size, thin)
	var full: float = back.size.x
	var line: float = lerpf(2.0, 1.0, thin)
	var down: bool = fight.state == BossFight.State.DOWN
	var k: float = 1.0 - stance.share() if down else stance.share()
	draw_rect(back, Color(Ink.INK, 0.22))
	draw_rect(back, Ink.INK, false, line)
	var w: float = full * k
	var bar: Rect2 = Rect2((size.x - w) * 0.5, back.position.y, w, back.size.y)
	if not down:
		draw_rect(bar, Ink.INK)
		return
	var lit: bool = int(float(fight.t) / PULSE_TICKS) % 2 == 0
	draw_rect(back.grow(line + 1.0), Ink.INK)
	draw_rect(bar, Ink.AMBER if lit else Ink.CREAM)
