class_name BossStanceBar
extends Control
## The boss's stance under his health bar (--stance): ink on the paper, shrinking to the middle as
## Rivet wears it down. While he is down it is bright and runs out: the time left to hit him.
## Render only.

const GAP: float = 8.0
const HEIGHT: float = 10.0
const PULSE_TICKS: float = 5.0

var stance: BossStance
var fight: BossFight


static func of(s: BossStance, f: BossFight) -> BossStanceBar:
	var b: BossStanceBar = BossStanceBar.new()
	b.stance = s
	b.fight = f
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return b


func _process(_delta: float) -> void:
	size = get_viewport_rect().size
	queue_redraw()


func _draw() -> void:
	if fight.state == BossFight.State.DEFEATED:
		return
	var full: float = size.x * BossBar.WIDTH_K
	var down: bool = fight.state == BossFight.State.DOWN
	var k: float = 1.0 - stance.share() if down else stance.share()
	var top: float = BossBar.TOP + BossBar.BAR_H + GAP
	var back: Rect2 = Rect2((size.x - full) * 0.5, top, full, HEIGHT)
	draw_rect(back, Color(Ink.INK, 0.22))
	draw_rect(back, Ink.INK, false, 2.0)
	var w: float = full * k
	var bar: Rect2 = Rect2((size.x - w) * 0.5, top, w, HEIGHT)
	if not down:
		draw_rect(bar, Ink.INK)
		return
	var lit: bool = int(float(fight.t) / PULSE_TICKS) % 2 == 0
	draw_rect(back.grow(3.0), Ink.INK)
	draw_rect(bar, Ink.AMBER if lit else Ink.CREAM)
