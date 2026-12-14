class_name BossParryFlash
extends Node2D
## A boss's blow turned aside (BossStance.meet): an inked star and a ring at Rivet's guard.
## The squads' own burst (StanceMarks) is not mounted in a boss arena. Render only.

const TICKS: int = 16
const POINTS: int = 9
const REACH_M: float = 1.9
const OVER_RIGS: int = 3

var stance: BossStance
var fight: BossFight
## Pixels per metre of the canvas.
var px: float = 1.0
var _ink: Color = PaletteTokens.shared().color(&"ink")
var _cream: Color = PaletteTokens.shared().color(&"paper")


static func of(s: BossStance, f: BossFight, p_px: float) -> BossParryFlash:
	var v: BossParryFlash = BossParryFlash.new()
	v.stance = s
	v.fight = f
	v.px = p_px
	v.z_index = OVER_RIGS
	return v


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var k: float = float(fight.now() - stance.parry_tick) / TICKS
	if k < 0.0 or k >= 1.0:
		return
	var at: Vector2 = stance.parry_at * px
	var grow: float = 1.0 - pow(1.0 - k, 3.0)
	var r: float = REACH_M * px * (0.35 + 0.65 * grow)
	if (stance.defence != null and not perfect(stance)) or ImpactFlag.small_star():
		r *= 0.45
	var fade: float = 1.0 - k * k
	if ImpactN40.parry_ring(stance.defence != null and perfect(stance)):  # n40 impact: one ring
		draw_arc(at, r * 1.25, 0.0, TAU, 40, Color(_ink, fade), 12.0 * (1.0 - k) + 3.0, true)
		draw_arc(at, r * 1.25, 0.0, TAU, 40, Color(_cream, fade), 6.0 * (1.0 - k) + 1.0, true)
	if k < 0.6:
		_star(at, r * 1.12, _ink)
		_star(at, r, _cream)


## n39 unify: this parry was perfectly timed on a boss who answers it himself (no shield
## splits above him): the star keeps its full size, the one cue apart from his longer reel.
static func perfect(s: BossStance) -> bool:
	var own: BossDefenceOwn = s.defence.own if s.defence != null else null
	return own != null and own.perfect_at == s.parry_tick and own.perfect_at > BossDefenceOwn.NEVER


func _star(at: Vector2, r: float, col: Color) -> void:
	var pts: PackedVector2Array = PackedVector2Array()
	for i: int in POINTS * 2:
		var reach: float = r if i % 2 == 0 else r * 0.38
		@warning_ignore("return_value_discarded")
		pts.append(at + Vector2.from_angle(TAU * i / float(POINTS * 2)) * reach)
	draw_colored_polygon(pts, col)
