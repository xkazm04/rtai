class_name RivetSwipeView
extends Node2D
## n11 (the owner's "melee attack follows always only one direction"): the arc of a strike whose
## drawn cell cannot show it (RivetSwipe.needs_arc), at gun height, a child of RivetHeldView (its
## z, its process order); away from the camera it draws under his figure, otherwise over it.
## n33 fight 02b: one blade on screen. The reach is the blade's sweep, a swing smear band over the
## swing's last angles: outer edge at the hit reach plus body (radius_m), inner edge near the held
## blade's tip (IN_M), thick and full at the leading angle, thinning and fading to the trailing one.
## Drawn in every facing a strike draws (smears), the baked blade cells too. Render only.

const ARM_MIN_M: float = 1.1
const REACH_MAX_M: float = 1.35
## n33 fight 02a: the hurt body's radius the sweep adds to the hit's reach (MeleeSweep.crosses:
## `reach_m + f.radius_m`; Fighter.radius_m, combat.json human.radius_m): the crescent reaches the
## edge of the farthest body the hit can strike, in every facing.
const BODY_M: float = 0.45
## Angles kept in the trail, the frames the finished arc lingers fading, the polygon's steps.
const LINGER: int = 6
const STEPS: int = 16
## The before's crescent width share (blade_probe's model); the ink edge (px).
const THICK: float = 0.1
const EDGE_PX: float = 2.0
const CREAM: Color = Color(0.98, 0.95, 0.84, 1.0)
const MIN_SPAN: float = 0.1
## n32 melee 02b (--plasma-wide): the plasma blade's own amber (its strike cell's glow), fuller.
const PLASMA_AMBER: Color = Color(1.0, 0.8, 0.22, 1.0)
const PLASMA_THICK: float = 0.18
## n33 fight 02b: the band's inner edge at the leading angle (about the held blade's tip), the
## band's least width (m), the trailing end's alpha share and how fast the width grows to the lead.
const IN_M: float = 0.9
const MIN_BAND_M: float = 0.3
const TAIL_A: float = 0.12
const LEAD_POW: float = 0.6

var _rigs: CharacterRigs = null
var _pilot: StagePilot = null
var _rivet_id: int = 0
var _angles: PackedFloat32Array = PackedFloat32Array()
var _after: int = 0
var _root: Vector2 = Vector2.ZERO
var _r: float = 0.0
var _plasma: bool = false


static func make(rigs: CharacterRigs, pilot: StagePilot, rivet_id: int) -> RivetSwipeView:
	var v: RivetSwipeView = RivetSwipeView.new()
	v._rigs = rigs
	v._pilot = pilot
	v._rivet_id = rivet_id
	return v


func _ready() -> void:
	process_priority = 12  # after the held view fed this frame


func _process(_frame: float) -> void:
	var rig: CutRig = _rigs.rig_for(_rivet_id) if _rigs != null and _pilot != null else null
	if rig == null or rig.head_card == null:
		return
	var o: int = RivetFrames.oct_of(rig)
	var on: bool = smears(rig, o)
	if on:
		var w: StringName = RivetFrames.weapon_of(rig)
		_plasma = MeleeHit.plasma_wide and w == RivetSwipe.PLASMA
	on = on and MeleeSwing.cutting(rig.clips.strike_t, rig.clips.strike_ph)
	z_index = rig.plan.head_z - 1 - _z_over_rigs() if o >= 5 else 0
	_root = to_local(rig.global_position + ShotLift.up_m() * SimConst.PX_PER_M)
	_r = radius_m(_reach_m()) * SimConst.PX_PER_M
	if on:
		_after = 0
		var a: float = rig.face_to + _sweep(rig) - global_rotation
		if not _angles.is_empty():  # one sweep, not the long way round when the aim crosses +-PI
			a = _angles[_angles.size() - 1] + wrapf(a - _angles[_angles.size() - 1], -PI, PI)
		@warning_ignore("return_value_discarded")
		_angles.append(a)
		if _angles.size() > MeleeSmearView.trail_frames(_pilot.melee.combo.table):
			_angles.remove_at(0)
	elif not _angles.is_empty():
		_after += 1
		if _after > LINGER:
			_angles.clear()
	queue_redraw()


func _draw() -> void:
	if _angles.size() < 2:
		return
	var a0: float = _angles[0]
	var a1: float = _angles[_angles.size() - 1]
	if absf(a1 - a0) < MIN_SPAN:
		return
	var fade: float = clampf(1.6 - float(_after) / float(LINGER + 1) * 1.6, 0.0, 1.0)
	var fill: Color = PLASMA_AMBER if _plasma else CREAM
	var band: PackedVector2Array = smear_band(_root, _r, a0, a1)
	var cols: PackedColorArray = PackedColorArray()
	var edge: PackedColorArray = PackedColorArray()
	for s: int in STEPS + 1:  # the outer edge, trailing to leading
		var k: float = lerpf(TAIL_A, 1.0, float(s) / STEPS) * fade
		@warning_ignore("return_value_discarded")
		cols.append(Color(fill, fill.a * k))
		@warning_ignore("return_value_discarded")
		edge.append(Color(Ink.INK, k))
	for s: int in STEPS + 1:  # the inner edge, leading back to trailing
		@warning_ignore("return_value_discarded")
		cols.append(cols[STEPS - s])
	if not Geometry2D.triangulate_polygon(band).is_empty():
		draw_polygon(band, cols)
	draw_polyline_colors(band.slice(0, STEPS + 1), edge, EDGE_PX, true)


## The smear band about `root` (px) from trailing angle `a0` to leading `a1`: the outer edge at
## `r_px` (trailing to leading), then the inner edge back (leading to trailing), its width growing
## from MIN_BAND_M at the trailing end to r_px - IN_M at the leading one.
static func smear_band(root: Vector2, r_px: float, a0: float, a1: float) -> PackedVector2Array:
	var px: float = SimConst.PX_PER_M
	var lead_in: float = minf(IN_M * px, r_px - MIN_BAND_M * px)
	var outer: PackedVector2Array = PackedVector2Array()
	var inner: PackedVector2Array = PackedVector2Array()
	for s: int in STEPS + 1:
		var t: float = float(s) / STEPS
		var d: Vector2 = Vector2.from_angle(lerpf(a0, a1, t))
		var w: float = lerpf(MIN_BAND_M * px, r_px - lead_in, pow(t, LEAD_POW))
		@warning_ignore("return_value_discarded")
		outer.append(root + d * r_px)
		@warning_ignore("return_value_discarded")
		inner.append(root + d * (r_px - w))
	inner.reverse()
	outer.append_array(inner)
	return outer


## n33 fight 02b: the smear draws wherever a strike is drawn: the octants whose cell has no swing
## (needs_arc) and the baked blade or claw cells, beyond their tip, so the drawn reach is one in
## every facing. --plasma-wide's held plasma blade keeps its own fan (needs_arc as before).
static func smears(rig: CutRig, o: int) -> bool:
	if RivetSwipe.needs_arc(rig, o):
		return true
	if not RivetSwipe.enabled or not RivetFrames.drawn(rig) or rig.clips.strike_t < 0.0:
		return false
	return not (MeleeHit.plasma_wide and RivetFrames.weapon_of(rig) == RivetSwipe.PLASMA)


## The crescent's radius (m) for a hit of `reach_m`: with the sweep (the default) the hit's reach
## plus the body it tests (n33 02a: one reach in all facings); --melee-sweep=off keeps the before
## (the reach clamped to ARM_MIN_M..REACH_MAX_M).
static func radius_m(reach_m: float) -> float:
	if MeleeSweep.on:
		return maxf(ARM_MIN_M, reach_m + BODY_M)
	return clampf(reach_m, ARM_MIN_M, REACH_MAX_M)


func _sweep(rig: CutRig) -> float:
	var c: MeleeCombo = _pilot.melee.combo
	var side: float = 1.0 if c.last_index % 2 == 1 else -1.0
	var h: MeleeHit = _hit()
	var arc: float = (
		maxf(RivetHeldView.SWEEP_MIN, acos(clampf(h.cone_dot, -1.0, 1.0))) if h else 1.0
	)
	var style: StringName = c.table.swing_style if c.table.single_swing else &""
	return MeleeSwing.angle(rig.clips.strike_t, rig.clips.strike_ph, side, arc, style)


func _reach_m() -> float:
	var h: MeleeHit = _hit()
	return h.reach_m if h != null else ARM_MIN_M


## The current hit, or the one that just ended (its follow-through still draws).
func _hit() -> MeleeHit:
	var c: MeleeCombo = _pilot.melee.combo
	if c.current() != null:
		return c.current()
	var i: int = c.last_index
	return c.table.hits[i - 1] if i > 0 and i <= c.table.hits.size() else null


func _z_over_rigs() -> int:
	return (get_parent() as Node2D).z_index - _rigs.z_index
