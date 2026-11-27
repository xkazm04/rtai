class_name MeleeSmearView
extends Node2D
## combat-notes: a melee cut's smear on Rivet's held weapon (RivetHeldView feeds it each frame):
## a fan of the blade's last KEEP angles about the grip, hilt to tip, pale with an ink leading
## edge; after the cut it lingers LINGER frames fading, then drops one angle a frame. Render only.
## n15: angles unwrapped, span <= MAX_SPAN, chords <= CHORD_RAD (`--melee-smear=n7` = the before).

const KEEP: int = 4
const LINGER: int = 4  # 0 = the iteration-3 wipe
const STEPS: int = 5
const MAX_SPAN: float = deg_to_rad(150.0)
const CHORD_RAD: float = deg_to_rad(6.0)
const HILT_U: float = 0.3
const EDGE_PX: float = 2.0
const INK_A: float = 0.35
const CORE_IN: float = 0.45
const CORE_OUT: float = 0.92
const STEEL: Color = Color(0.93, 0.91, 0.86, 0.55)
const HOT: Color = Color(1.0, 0.96, 0.78, 0.7)
const PLASMA_AMBER: Color = Color(1.0, 0.8, 0.22, 0.8)
## d8-weapons: under a tilt (`bold`) the cut is drawn as a crescent (_crescent), not a grey wedge.
const BOLD_IN: float = 0.6
const BOLD_OUT: float = 1.04
const BOLD_SHADE_A: float = 0.18
const BOLD_RIM_A: float = 0.95
const BOLD_EDGE_PX: float = 3.0
const BOLD_CORE_K: float = 1.5
const SPARK: Color = Color(0.9, 0.93, 1.0, 0.6)
## n32 02h (plasma(): --plasma-wide plasma_sword): the whole cut <= PLASMA_MAX_SPAN out to the tip,
## inner edge PLASMA_IN.x (newest) to .y (trailing), alpha to PLASMA_TAIL_A; LINGER, then WIPE.
const PLASMA_KEEP: int = 40
const PLASMA_MAX_SPAN: float = deg_to_rad(210.0)
const PLASMA_LINGER: int = 8
const PLASMA_WIPE: int = 4
const PLASMA_IN: Vector2 = Vector2(0.35, 0.7)
const PLASMA_OUT: float = 1.0
const PLASMA_TAIL_A: float = 0.45
const TRAIL: Dictionary[StringName, int] = {&"drive": 2, &"crack": 3, &"sweep": 6}

var tint: Color = STEEL
var bold: bool = false  # set each feed: ShotLift.up_m non-zero, a tilt
var _grip: Vector2 = Vector2.ZERO
var _len: float = 0.0
var _angles: PackedFloat32Array = PackedFloat32Array()
var _after: int = 0
var _n7: int = -1


## This frame's blade: `grip`, `rot` (global, +x along the blade), `len_px`; `on` while cutting.
func feed(grip: Vector2, rot: float, len_px: float, on: bool) -> void:
	_grip = to_local(grip)
	_len = len_px
	bold = ShotLift.up_m() != Vector2.ZERO
	var p: bool = plasma()
	if on:
		if p and _after > 0:
			_angles.clear()  # a new plasma cut starts its own fan
		_after = 0
		@warning_ignore("return_value_discarded")
		_angles.append(rot - global_rotation)
		while _angles.size() > (PLASMA_KEEP if p else KEEP):
			_angles.remove_at(0)
	elif not _angles.is_empty():
		_after += 1
		if p and _after > PLASMA_LINGER + PLASMA_WIPE:
			_angles.clear()
		elif not p and _after > LINGER:
			_angles.remove_at(0)
	queue_redraw()


## Angles in the fan now (0 = nothing drawn).
func steps() -> int:
	return _angles.size()


## Frames of tip travel kept by a styled swing (saw tight, baton snaps, plasma sweep longest).
static func trail_frames(table: MeleeTable) -> int:
	return TRAIL.get(table.swing_style, KEEP) if table.single_swing else KEEP


## n32 02h: the plasma blade's wide fan (its tint is PLASMA_AMBER only under the flag).
func plasma() -> bool:
	return MeleeHit.plasma_wide and tint == PLASMA_AMBER


## The fan's alpha share: 1 while cutting, fading through the linger and the wipe.
func fade() -> float:
	if plasma():
		var hold: float = 1.0 - 0.3 * minf(float(_after), PLASMA_LINGER) / PLASMA_LINGER
		return hold * clampf(1.0 - float(_after - PLASMA_LINGER) / PLASMA_WIPE, 0.0, 1.0)
	return clampf(1.0 - float(_after) / float(LINGER + KEEP + 1), 0.0, 1.0)


## The weapon's smear colour by melee id (the plasma blade hot cream, the baton's spark).
static func tint_of(weapon: StringName) -> Color:
	if weapon == &"plasma_sword":
		return PLASMA_AMBER if MeleeHit.plasma_wide else HOT  # n32 02e: the blade's own amber
	if weapon == &"electro_baton":
		return SPARK
	return STEEL


## The ink under the core at the newest step: BOLD_SHADE_A under a tilt, INK_A straight down.
func ink_share() -> float:
	return BOLD_SHADE_A if bold else INK_A


func clear() -> void:
	_angles.clear()
	_after = 0
	queue_redraw()


## The fan's angles: n7's raw list, else unwrapped and clipped to the span cap from the newest.
func fan() -> PackedFloat32Array:
	if _n7 < 0:
		_n7 = 1 if ArenaArgs.parse().text("--melee-smear") == "n7" else 0
	if _n7 == 1 or _angles.size() < 2:
		return _angles
	var out: PackedFloat32Array = PackedFloat32Array([_angles[-1]])
	var span: float = 0.0
	var cap: float = PLASMA_MAX_SPAN if plasma() else MAX_SPAN
	for i: int in range(_angles.size() - 2, -1, -1):
		var d: float = angle_difference(_angles[i + 1], _angles[i])
		var room: float = cap - span
		if absf(d) >= room:
			@warning_ignore("return_value_discarded")
			out.insert(0, out[0] + signf(d) * room)
			break
		span += absf(d)
		@warning_ignore("return_value_discarded")
		out.insert(0, out[0] + d)
	return out


func _steps(a0: float, a1: float) -> int:
	return STEPS if _n7 == 1 else maxi(2, ceili(absf(a1 - a0) / CHORD_RAD))


func _draw() -> void:
	var fan_a: PackedFloat32Array = fan()
	var n: int = fan_a.size()
	if plasma() and n >= 2:
		_plasma_fan(fan_a)
		return
	for i: int in range(1, n):
		var a0: float = fan_a[i - 1]
		var a1: float = fan_a[i]
		var a: float = tint.a * (1.0 - 0.5 * (float(n - i) / float(KEEP))) * fade()
		if bold:
			_crescent(a0, a1, a)
			continue
		var col: Color = Color(tint, a)
		# an ink band under a pale core: ink reads on cream pavement, the core on the dark arena
		_fill(_band(a0, a1, HILT_U, 1.0), Color(Ink.INK, INK_A * a / tint.a))
		var core: PackedVector2Array = _band(a0, a1, CORE_IN, CORE_OUT)
		_fill(core, col)
		draw_polyline(core.slice(0, core.size() / 2), Color(Ink.INK, col.a), EDGE_PX, true)  # the rim


## d8-weapons, the tilt's cut: a pale crescent at the blade's far half, ink shade inside, ink rim.
func _crescent(a0: float, a1: float, a: float) -> void:
	var k: float = a / tint.a
	_fill(_band(a0, a1, HILT_U, BOLD_IN), Color(Ink.INK, BOLD_SHADE_A * k))
	var core: PackedVector2Array = _band(a0, a1, BOLD_IN, BOLD_OUT)
	_fill(core, Color(tint, minf(1.0, a * BOLD_CORE_K)))
	var rim: Color = Color(Ink.INK, minf(1.0, BOLD_RIM_A * k))
	draw_polyline(core.slice(0, core.size() / 2), rim, BOLD_EDGE_PX, true)


## n32 02h: one band per step, inner edge and alpha by its age (0 newest, 1 trailing), HOT rim.
func _plasma_fan(fan_a: PackedFloat32Array) -> void:
	var span: float = maxf(absf(fan_a[-1] - fan_a[0]), 0.0001)
	for i: int in range(1, fan_a.size()):
		var age: float = absf(fan_a[-1] - fan_a[i - 1]) / span
		var u0: float = lerpf(PLASMA_IN.x, PLASMA_IN.y, age)
		var a: float = PLASMA_AMBER.a * lerpf(1.0, PLASMA_TAIL_A, age) * fade()
		_fill(_band(fan_a[i - 1], fan_a[i], u0, PLASMA_OUT), Color(PLASMA_AMBER, a))
	var lead: PackedVector2Array = _band(fan_a[-2], fan_a[-1], PLASMA_IN.x, PLASMA_OUT)
	draw_polyline(lead.slice(0, lead.size() / 2), Color(HOT, HOT.a * fade()), BOLD_EDGE_PX, true)


## A near-zero-width band fails to triangulate (an engine error a frame): skipped, it draws nothing.
func _fill(pts: PackedVector2Array, col: Color) -> void:
	if not Geometry2D.triangulate_polygon(pts).is_empty():
		draw_colored_polygon(pts, col)


## The sector band between angles a0 and a1 from radius u0 to u1 (shares of the blade's length).
func _band(a0: float, a1: float, u0: float, u1: float) -> PackedVector2Array:
	var pts: PackedVector2Array = PackedVector2Array()
	var n: int = _steps(a0, a1)
	for s: int in n + 1:
		@warning_ignore("return_value_discarded")
		pts.append(_grip + Vector2.from_angle(lerpf(a0, a1, float(s) / n)) * _len * u1)
	for s: int in range(n, -1, -1):
		@warning_ignore("return_value_discarded")
		pts.append(_grip + Vector2.from_angle(lerpf(a0, a1, float(s) / n)) * _len * u0)
	return pts
