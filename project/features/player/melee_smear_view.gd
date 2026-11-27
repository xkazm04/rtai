class_name MeleeSmearView
extends Node2D
## combat-notes: the smear of a melee cut on Rivet's held weapon (live game, RivetHeldView feeds
## it each frame): a fan between the blade's last angles about the grip, from the hilt to the
## tip, pale with an ink edge on the leading side, so a 3-tick cut reads as one arc at 32-48
## px/m. While the cut runs (MeleeSwing.cutting) it keeps the last KEEP angles; after it, the
## whole fan lingers LINGER frames while it fades, then one old angle drops per frame (a 2-tick
## cut read as a flicker at 48 px/m real time when it wiped at once). Render only, no RNG.
## n15 (DEFECTS: a baton swing drew a flat white hexagon ring round Rivet): the kept angles are
## unwrapped (a step takes the short way round), the fan spans at most MAX_SPAN back from the
## newest angle, and each step is cut into chords of at most CHORD_RAD. `--melee-smear=n7` = the
## before (raw lerps, STEPS chords per step, no cap).

const KEEP: int = 4
## Frames the finished cut's fan stays whole (fading) before it wipes; 0 = the iteration-3 wipe.
const LINGER: int = 4
const STEPS: int = 5
const MAX_SPAN: float = deg_to_rad(150.0)
const CHORD_RAD: float = deg_to_rad(6.0)
const HILT_U: float = 0.3
const EDGE_PX: float = 2.0
## The ink band's alpha (at the newest step) and the pale core's radial span.
const INK_A: float = 0.35
const CORE_IN: float = 0.45
const CORE_OUT: float = 0.92
const STEEL: Color = Color(0.93, 0.91, 0.86, 0.55)
const HOT: Color = Color(1.0, 0.96, 0.78, 0.7)
const PLASMA_AMBER: Color = Color(1.0, 0.8, 0.22, 0.8)
## d8-weapons: under a tilted view (`bold`) the cut sits at hand height over Rivet's legs and the
## cop's body, not on the bare floor; the iteration-4 fan printed there as a faint grey wedge at
## 48 px/m, so it is drawn as a crescent (_crescent). Straight down (`top`) bold is false.
const BOLD_IN: float = 0.6
const BOLD_OUT: float = 1.04
const BOLD_SHADE_A: float = 0.18
const BOLD_RIM_A: float = 0.95
const BOLD_EDGE_PX: float = 3.0
const BOLD_CORE_K: float = 1.5
const SPARK: Color = Color(0.9, 0.93, 1.0, 0.6)

var tint: Color = STEEL
## Set each feed: the view lifts the shots (ShotLift.up_m non-zero), i.e. a tilt.
var bold: bool = false
var _grip: Vector2 = Vector2.ZERO
var _len: float = 0.0
var _angles: PackedFloat32Array = PackedFloat32Array()
var _after: int = 0
var _n7: int = -1


## This frame's blade: `grip` (global), `rot` (global, +x along the blade), `len_px` long;
## `on` while the cut runs.
func feed(grip: Vector2, rot: float, len_px: float, on: bool) -> void:
	_grip = to_local(grip)
	_len = len_px
	bold = ShotLift.up_m() != Vector2.ZERO
	if on:
		_after = 0
		@warning_ignore("return_value_discarded")
		_angles.append(rot - global_rotation)
		while _angles.size() > KEEP:
			_angles.remove_at(0)
	elif not _angles.is_empty():
		_after += 1
		if _after > LINGER:
			_angles.remove_at(0)
	queue_redraw()


## Angles in the fan now (0 = nothing drawn).
func steps() -> int:
	return _angles.size()


## Frames of tip travel kept by a styled swing. The saw stays tight to the bite,
## the baton snaps, and the full plasma sweep carries the longest trail.
static func trail_frames(table: MeleeTable) -> int:
	if table.single_swing:
		match table.swing_style:
			&"drive":
				return 2
			&"crack":
				return 3
			&"sweep":
				return 6
	return KEEP


## The fan's alpha share: 1 while cutting, fading through the linger and the wipe.
func fade() -> float:
	return clampf(1.0 - float(_after) / float(LINGER + KEEP + 1), 0.0, 1.0)


## The weapon's smear colour by melee id (the plasma blade hot cream, the baton's spark).
static func tint_of(weapon: StringName) -> Color:
	if weapon == &"plasma_sword":
		return PLASMA_AMBER if MeleeHit.plasma_wide else HOT  # n32 02e: the blade's own amber
	if weapon == &"electro_baton":
		return SPARK
	return STEEL


## The ink under the core at the newest step: a light shade under a tilt (`bold`, the crescent),
## INK_A straight down.
func ink_share() -> float:
	return BOLD_SHADE_A if bold else INK_A


func clear() -> void:
	_angles.clear()
	_after = 0
	queue_redraw()


## The fan's angles to draw: n7's raw list, else unwrapped and cut to MAX_SPAN from the newest
## (the oldest kept step clipped where the span runs out, older ones dropped).
func fan() -> PackedFloat32Array:
	if _n7 < 0:
		_n7 = 1 if ArenaArgs.parse().text("--melee-smear") == "n7" else 0
	if _n7 == 1 or _angles.size() < 2:
		return _angles
	var out: PackedFloat32Array = PackedFloat32Array([_angles[-1]])
	var span: float = 0.0
	for i: int in range(_angles.size() - 2, -1, -1):
		var d: float = angle_difference(_angles[i + 1], _angles[i])
		var room: float = MAX_SPAN - span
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
	for i: int in range(1, n):
		var a0: float = fan_a[i - 1]
		var a1: float = fan_a[i]
		var age: float = float(n - i) / float(KEEP)
		var a: float = tint.a * (1.0 - 0.5 * age) * fade()
		if bold:
			_crescent(a0, a1, a)
			continue
		var col: Color = Color(tint, a)
		# an ink band under a pale core: the ink reads on the cream pavement, the core on the dark
		# arena floor (a pale smear alone vanished on the city's light ground)
		_fill(_band(a0, a1, HILT_U, 1.0), Color(Ink.INK, INK_A * a / tint.a))
		var core: PackedVector2Array = _band(a0, a1, CORE_IN, CORE_OUT)
		_fill(core, col)
		draw_polyline(core.slice(0, core.size() / 2), Color(Ink.INK, col.a), EDGE_PX, true)  # the rim


## d8-weapons, the tilt's cut: a crisp pale crescent out at the blade's far half (no grey sector:
## ink under cream printed as a grey wedge over the bodies), a thin ink shade inside it and an
## ink rim on its outer arc, the swept edge.
func _crescent(a0: float, a1: float, a: float) -> void:
	var k: float = a / tint.a
	_fill(_band(a0, a1, HILT_U, BOLD_IN), Color(Ink.INK, BOLD_SHADE_A * k))
	var core: PackedVector2Array = _band(a0, a1, BOLD_IN, BOLD_OUT)
	_fill(core, Color(tint, minf(1.0, a * BOLD_CORE_K)))
	var rim: Color = Color(Ink.INK, minf(1.0, BOLD_RIM_A * k))
	draw_polyline(core.slice(0, core.size() / 2), rim, BOLD_EDGE_PX, true)


## A band near zero width (a held angle, a sheathed blade) fails to triangulate and logs an
## engine error every frame: it is skipped (it would draw nothing).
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
