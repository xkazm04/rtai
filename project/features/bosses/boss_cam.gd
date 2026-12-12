class_name BossCam
extends Node
## Dev `--boss-cam` (clips) and the handheld rows (devices.json `boss_cam`): the arena camera frames
## Rivet and the boss together, sitting FRAME_K of the way from Rivet to the boss, so a filmed
## attack keeps both on screen. View only (SIM-03): it sets CollectCallView.focus, never the sim;
## without the flag or the row the camera follows Rivet. The centre is clamped so the screen stays
## on the fight's floor (BossHook.bounds, the arena record's area): no off-area ground at the
## boulevard's edge. The floor's top edge clears the boss bar: the clamp lets the screen rise HUD_PX
## (the bar's band, in screen pixels) above the floor, so a boss at the top edge (Servo's bays) is
## never under it. The boss wins over the floor: after the clamp the view shifts so the boss and
## BOSS_MARGIN_M round it stay on screen between the bar and the ghost card at the bottom (keep_in):
## a boss on the floor's bottom edge (Servo at the conveyor) shows a strip of off-floor ground
## rather than standing under the ghost card or off the screen.

const FLAG: String = "--boss-cam"
const FRAME_K: float = 0.45
## Farther apart than this (a respawn, the procession's far end) it follows Rivet alone.
## Between NEAR_M and FAR_M the lean fades out on a smoothstep: a hard switch at 20 m snapped
## the King clip 76 px in one frame (n9 it7, the procession closing at ~15 m/s).
const NEAR_M: float = 14.0
const FAR_M: float = 28.0
## The boss bar's band at the top of the screen (BossBar.TOP + BAR_H + its title), screen px.
const HUD_PX: float = BossBar.TOP + BossBar.BAR_H + 10.0

## Metres kept on screen round the boss's centre (Servo's rack is 5.4 m across).
const BOSS_MARGIN_M: float = 3.0
## Sideways the screen is wider, so more is kept: a boss turned side-on (Servo's rack with its
## spine gap reaches 3.1 m from his centre, his defeat spill more) stays whole at the floor's
## side edge. 3.0 = the same margin on both axes (it11).
const BOSS_MARGIN_X_M: float = 5.5
## The band at the bottom of the screen kept clear of the boss across the whole width, screen px.
## The ghost card's old height (n11 removed the card; 198 keeps the boss framing as approved).
const FOOT_PX: float = 198.0

## Under a tilt the boss draws up the screen from his ground point: the King's 2.0x bust on the
## throne-car reaches ~4 m. The top margin is kept round that lifted top (n8 it7: at 64 px/m the
## bust rose into the boss bar). Straight down the lift is 0 (today's frame, exact).
const BOSS_TOP_M: float = 4.0
## n38: under --boss-brain the lift is the boss's own drawn height (BossBody `drawn_h_m`, Kronk's
## 8 m) and, when the screen cannot hold both, the top wins until FEET_MIN_M is left under the feet,
## counted from the screen's bottom edge, not FOOT_PX's band (the card it kept clear is gone since
## n11; the body's wind-up is the tell, his feet need only a step of floor).
const FEET_MIN_M: float = 1.0
## Kept above that lifted top (the crown's air under the bar). 3 m (BOSS_MARGIN_M) round the
## ground point plus 3 m over a 2.8 m lift did not fit 12.5 m of screen at 64 px/m.
const TOP_MARGIN_M: float = 1.0
## Rivet is kept on screen with this margin when the boss's own margins leave room (the boss wins;
## n8 it7: at 64 px/m the frame held the boss and lost Rivet ~10 m away).
const RIVET_MARGIN_M: float = 1.5
## The focus's speed changes by at most this many screen px a tick (CamFollow; n9-handheld it8):
## a keep-in margin engaging started a pan at 20 px a frame in one frame. `--boss-cam-ease=off`
## (the before) or 0 = the framing exactly, every frame.
const ACCEL_PX: float = 3.0
## A focus jump farther than this (m) cuts instead of easing (a respawn, the first frame).
const SNAP_M: float = 10.0
const EASE_OFF: String = "--boss-cam-ease=off"

var view: CollectCallView = null
var hook: BossHook = null
var _follow: CamFollow = CamFollow.new()
var _tick: int = -1
var _accel_px: float = 0.0 if _has(EASE_OFF) else ACCEL_PX
var _tall: bool = LaunchArgs.on(BossBrain.FLAG)
## n38: `--duel-zoom=on` closes the view in on the duel (DuelZoom); null = the zoom as set.
var _zoom: DuelZoom = DuelZoom.new() if DuelZoom.wanted() else null
var _zoomer: Node = null


## The dev flag, or a device row with `boss_cam` (the handheld rows: DeviceProfile.boss_cam).
static func wanted() -> bool:
	return _has(FLAG) or DeviceProfile.shared().boss_cam


static func _has(flag: String) -> bool:
	return OS.get_cmdline_user_args().has(flag)


## The point the camera leans to: FRAME_K of the way from Rivet `r` to the boss `b` when they
## are within NEAR_M, Rivet alone past FAR_M, a smoothstep between (no step in the focus).
static func aim(r: Vector2, b: Vector2) -> Vector2:
	var k: float = FRAME_K * (1.0 - smoothstep(NEAR_M, FAR_M, r.distance_to(b)))
	return r.lerp(b, k)


## `focus` moved so a view of `half_m` (half the screen, metres) stays inside `area`; on an
## axis where the view is wider than the area it sits on the area's centre.
static func clamp_focus(focus: Vector2, half_m: Vector2, area: Rect2) -> Vector2:
	if area.size.x <= 0.0 or area.size.y <= 0.0:
		return focus
	var lo: Vector2 = area.position + half_m
	var hi: Vector2 = area.end - half_m
	var c: Vector2 = area.get_center()
	var x: float = clampf(focus.x, lo.x, hi.x) if lo.x <= hi.x else c.x
	var y: float = clampf(focus.y, lo.y, hi.y) if lo.y <= hi.y else c.y
	return Vector2(x, y)


## `focus` moved the least so that `p` +- `margin_m` sits inside the view of `half_m` less its
## HUD bands (`band_m`: x the top, y the bottom, metres); an axis where the view cannot hold it
## is left as it was.
static func keep_in(
	focus: Vector2, half_m: Vector2, p: Vector2, margin_m: float, band_m: Vector2
) -> Vector2:
	var lo: Vector2 = Vector2(p.x + margin_m - half_m.x, p.y + margin_m - half_m.y + band_m.y)
	var hi: Vector2 = Vector2(p.x - margin_m + half_m.x, p.y - margin_m + half_m.y - band_m.x)
	var x: float = clampf(focus.x, lo.x, hi.x) if lo.x <= hi.x else focus.x
	var y: float = clampf(focus.y, lo.y, hi.y) if lo.y <= hi.y else focus.y
	return Vector2(x, y)


func _process(_delta: float) -> void:
	if view == null or hook == null or hook.fight == null:
		return
	var r: Vector2 = hook.rivet_pos()
	var b: Vector2 = hook.fight.body.pos
	if _zoom != null:
		_set_ppm(_zoom.step(_ppm(), r.distance_to(b)))
	var at: Vector2 = aim(r, b)
	var half: Vector2 = _half_m()
	var m_per_px: float = half.y / maxf(view.get_viewport_rect().size.y * 0.5, 1.0)
	var hud_m: float = HUD_PX * m_per_px
	var floor_r: Rect2 = hook.bounds.grow(DuelZoom.OFF_FLOOR_M) if _zoom != null else hook.bounds
	var on_floor: Vector2 = clamp_focus(at, half, floor_r.grow_side(SIDE_TOP, hud_m))
	var bands: Vector2 = Vector2(hud_m, FOOT_PX * m_per_px)
	var with_r: Vector2 = keep_in(on_floor, half, r, RIVET_MARGIN_M, bands)
	var held_x: Vector2 = keep_in(with_r, half, b, BOSS_MARGIN_X_M, bands)
	var y: float = keep_in(with_r, half, b, BOSS_MARGIN_M, bands).y
	var top_m: float = _top_m()
	var framed: Vector2 = Vector2(held_x.x, hold_top(Vector2(held_x.x, y), half, b, bands, top_m))
	var now: int = hook.fight.now()
	var ticks: int = now - _tick if _tick >= 0 and now >= _tick else 1
	_tick = now
	view.focus = _follow.advance(framed, ticks, _accel_px * m_per_px, SNAP_M)


## The focus y that keeps the boss's lifted top (`top_m` up the screen under a tilt) and
## TOP_MARGIN_M above it under the boss bar; the ground point's bottom margin is kept first. A
## top above BOSS_TOP_M (n38: a tall boss) wins over the bottom margin down to FEET_MIN_M.
static func hold_top(
	focus: Vector2, half_m: Vector2, b: Vector2, bands: Vector2, top_m: float = BOSS_TOP_M
) -> float:
	var top: Vector2 = b + ViewMode.shared().lift_px(top_m) / SimConst.PX_PER_M
	if top.is_equal_approx(b):
		return focus.y
	var lo: float = b.y + BOSS_MARGIN_M - half_m.y + bands.y
	var hi: float = top.y - TOP_MARGIN_M + half_m.y - bands.x
	if lo <= hi:
		return clampf(focus.y, lo, hi)
	if top_m <= BOSS_TOP_M:
		return focus.y
	return maxf(hi, b.y + FEET_MIN_M - half_m.y)


## The boss's drawn height now: its BossBody line under --boss-brain, else BOSS_TOP_M.
func _top_m() -> float:
	if not _tall:
		return BOSS_TOP_M
	var f: BossFight = hook.fight
	return BossBody.shipped().drawn_h_m(f.spec.id, BossBody.phase_of(f), BOSS_TOP_M)


## The view's zoom now, px per m.
func _ppm() -> float:
	return view.print_stage.zoom * SimConst.PX_PER_M if view.print_stage != null else view.px_per_m


## Applies a zoom through the scene's own setter (the dev arena's set_zoom keeps its HUD and the
## mouse aim on the same px/m); without one, the print stage's zoom alone.
func _set_ppm(ppm: float) -> void:
	if is_equal_approx(ppm, _ppm()):
		return
	if _zoomer == null:
		var n: Node = get_parent()
		while n != null and not n.has_method(&"set_zoom"):
			n = n.get_parent()
		_zoomer = n if n != null else self
	if _zoomer != self:
		_zoomer.call(&"set_zoom", ppm)
	elif view.print_stage != null:
		view.print_stage.zoom = ppm / SimConst.PX_PER_M


## Half the screen in metres at the view's zoom now.
func _half_m() -> Vector2:
	var ppm: float = view.px_per_m
	if view.print_stage != null:
		ppm = view.print_stage.zoom * SimConst.PX_PER_M
	return view.get_viewport_rect().size * 0.5 / maxf(ppm, 1.0)
