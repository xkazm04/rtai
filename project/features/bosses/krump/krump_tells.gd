class_name KrumpTells
extends RefCounted
## What tells Krump's blows when the floor zones are off (n38 gap 1; `BossTellView.zones_shown()`,
## off by default under --boss-brain). His own floor marks (the megaphone's marching rings, the
## backhand's second-beat outline, the shells' rings) are zones: they are drawn only with the
## zones on. Without them the tell is the body and the world: the suit's poses (KrumpSuitSheet:
## the raised foot, the cocked fist, the megaphone at his mouth; the rings only in the blast
## itself), the shell you see falling with its shadow darkening under it, the shield arm you see
## whip back for the second beat. KrumpBodyView's helper; render only (SIM-03).

## How high a shell starts its fall (m), and its shadow's share of the strike ring at landing.
const FALL_M: float = 14.0
const SHADOW_K: float = 0.6
## A falling shell's outline behind its nose (px).
const SHELL: Array[Vector2] = [Vector2(-9, -16), Vector2(-9, -44), Vector2(9, -44), Vector2(9, -16)]
## Frames the second beat's whip stays drawn.
const WHIP_FRAMES: int = 5

var zones: bool = BossTellView.zones_shown()
## n45: the shells' real bursts (null with --krump-call-n45 off: the bare disc).
var bursts: KrumpShellBurst = null
## n45: the shell as big as what it hits (null with --shell-shadow-n45 off).
var big: KrumpShellFall = KrumpShellFall.new() if KrumpShellFall.on() else null


## The floor layer: the zone marks with the zones on, else the shells' shadows and the shout.
func ground(
	ci: CanvasItem, f: BossFight, m: KrumpMoves, paint: KrumpDraw, arena: CombatArena = null
) -> void:
	if big != null:
		big.listen(f, arena)
	if zones:
		paint.strikes(ci, m.strikes)
		paint.megaphone(ci, f)
		paint.echo(ci, f, m.echo)
		return
	shells(ci, m.strikes, f)
	if f.attack != null and f.attack.id == &"megaphone" and f.state == BossFight.State.ACTIVE:
		paint.megaphone(ci, f)  # the shout itself, not its tell


## The body layer (the suit): the whip of the second beat (the poses are KrumpSuitSheet's).
func body(ci: CanvasItem, f: BossFight, m: KrumpMoves, cell_m: float) -> void:
	if zones or m.ejected:
		return
	whip(ci, f, m.echo, cell_m)


## Each told shell: a dark shadow that grows and firms under a shell seen falling onto it. The
## airstrike's own first shell too (n38: its ring was a zone only, nothing told it with them off).
func shells(ci: CanvasItem, s: KrumpStrikes, f: BossFight) -> void:
	var r: float = s.table.strike_radius_m * KrumpDraw.PX
	for shell: KrumpStrikes.Shell in s.shells:
		if shell.wait <= 0:
			fall(ci, KrumpDraw.px(shell.at), s.progress(shell), r, f.now())
	if bursts == null:
		bursts = KrumpShellBurst.make(ci, big)
	if bursts != null:
		bursts.step(f, s)
		bursts.draw(ci)
	for at: Vector2 in s.burst if bursts == null else [] as Array[Vector2]:
		ci.draw_circle(KrumpDraw.px(at), r * 0.7, Color(KrumpDraw.CREAM, 0.7))
	var a: BossAttack = f.attack
	if a == null or a.id != KrumpMoves.AIRSTRIKE:
		return
	if f.state == BossFight.State.WINDUP:
		var k: float = clampf(float(f.t) / float(maxi(a.windup, 1)), 0.0, 1.0)
		fall(ci, KrumpDraw.px(f.origin), k, a.radius_m * KrumpDraw.PX, f.now())
	elif f.state == BossFight.State.ACTIVE and bursts == null:
		ci.draw_circle(
			KrumpDraw.px(f.origin), a.radius_m * KrumpDraw.PX * 0.7, Color(KrumpDraw.CREAM, 0.7)
		)


## One shell `k` (0..1) of the way down onto `at` (px), over its shadow for a ring of `r` px.
func fall(ci: CanvasItem, at: Vector2, k: float, r: float, tick: int = 0) -> void:
	if big != null:
		big.fall(ci, at, k, r, tick)
		return
	ci.draw_set_transform(at, 0.0, Vector2(1.0, KrumpFloor.FLAT))
	var dark: Color = Color(KrumpDraw.INK, 0.12 + 0.4 * k)
	ci.draw_circle(Vector2.ZERO, r * SHADOW_K * (0.3 + 0.7 * k), dark)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var nose: Vector2 = at + Vector2(0.0, -FALL_M * (1.0 - k) * KrumpDraw.PX)
	var case: PackedVector2Array = PackedVector2Array(
		[nose, nose + SHELL[0], nose + SHELL[1], nose + SHELL[2], nose + SHELL[3]]
	)
	ci.draw_colored_polygon(case, KrumpDraw.DOWN)
	ci.draw_polyline(case + PackedVector2Array([nose]), KrumpDraw.INK, 3.0)


## The backhand's second beat: the shield arm whipping back across the wider cone.
func whip(ci: CanvasItem, f: BossFight, e: KrumpEcho, cell_m: float) -> void:
	if not e.live(f) or f.now() - e.last_tick > WHIP_FRAMES or f.landed:  # landed: no 2nd beat
		return
	var z: BossAttack = e.zone(f.attack)
	var k: float = float(f.now() - e.last_tick) / float(WHIP_FRAMES)
	var half: float = deg_to_rad(z.arc_deg) * 0.5
	var from: float = f.aim.angle() + half
	var to: float = lerpf(from, f.aim.angle() - half, k)
	var c: Vector2 = KrumpDraw.px(f.origin) + Vector2(0.0, -cell_m * KrumpDraw.PX * 0.3)
	var r: float = z.range_m * KrumpDraw.PX * 0.8
	ci.draw_set_transform(c, 0.0, Vector2(1.0, 0.7))
	ci.draw_arc(Vector2.ZERO, r, to, from, 14, Color(KrumpDraw.OLIVE.darkened(0.45), 0.9), 26.0)
	ci.draw_arc(Vector2.ZERO, r + 13.0, to, lerpf(from, to, 0.5), 10, KrumpDraw.CREAM, 5.0)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
