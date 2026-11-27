class_name RivetSwipeView
extends Node2D
## n11 (the owner's "melee attack follows always only one direction"): the arc of a strike whose
## drawn cell cannot show it (RivetSwipe.needs_arc), a child of RivetHeldView (its z, its process
## order); away from the camera it draws under his figure, otherwise over it.
## n33 fight 02b: one blade on screen. The reach is the blade's sweep, a swing smear band over the
## swing's last angles: outer edge at the hit reach plus body (radius_m), inner edge near the held
## blade's tip, thick and full at the leading angle, thinning and fading to the trailing one.
## Drawn in every facing a strike draws (smears), the baked blade cells too. Render only.
## n33 fight 02d: where the drawn cell's blade tip is known (RivetSwipeTip) the band rides it: its
## leading angle on the tip, its inner edge on the blade's outer third, trailing back
## toward the wind-up cell's tip by the sim's swept span; the leading end rounded (CAP points).
## n33 fight 02e: a thin crescent (RivetSwipeTip.crescent) just outside the arc the tip traced, its
## width greatest behind the tip, tapering to 0 at the trailing end; no tip known: at radius_m.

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
## n33 fight 02e: the trailing end's alpha share. 04e: 0.0 -> 0.5, a transparent trailing half
## left a 50 px flicker at 32 px/m.
const TAIL_A: float = 0.5
const CAP: int = 6
const CAP_K: float = 0.6

var _rigs: CharacterRigs = null
var _pilot: StagePilot = null
var _rivet_id: int = 0
var _angles: PackedFloat32Array = PackedFloat32Array()
var _after: int = 0
var _root: Vector2 = Vector2.ZERO
var _r: float = 0.0
var _plasma: bool = false
## 02d: the drawn tip's angle and length about _root (NAN: no tip, the sim's angles stand), the
## wind-up cell's tip angle, and whether the wind-up cell shows now (no band yet).
var _lead: float = NAN
var _tip_r: float = 0.0
var _from: float = NAN
var _wind: bool = false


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
	var c: MeleeCombo = _pilot.melee.combo
	var h: MeleeHit = c.current()
	var claw: bool = MeleeSweep.on and c.table.id == MeleeTable.CLAW
	if claw:
		on = on and MeleeSwing.sharp and h != null and MeleeSweep.cuts(h, c.tick_in)
	else:
		on = on and MeleeSwing.cutting(rig.clips.strike_t, rig.clips.strike_ph)
	z_index = rig.plan.head_z - 1 - _z_over_rigs() if o >= 5 else 0
	_root = band_root(self, rig)
	_r = radius_m(_reach_m()) * SimConst.PX_PER_M
	if on:
		if _angles.is_empty():
			_from = NAN
		_after = 0
		_drawn_tip(rig.head_card)
		var sweep: float = MeleeSweep.span(c, h).y if claw else _sweep(rig)
		var a: float = rig.face_to + sweep - global_rotation
		if not _angles.is_empty():  # one sweep, not the long way round when the aim crosses +-PI
			a = RivetSwipeTip.unwrap(_angles[_angles.size() - 1], a)
		@warning_ignore("return_value_discarded")
		_angles.append(a)
		if _angles.size() > MeleeSmearView.trail_frames(c.table):
			_angles.remove_at(0)
	elif not _angles.is_empty():
		_after += 1
		if _after > LINGER:
			_angles.clear()
	queue_redraw()


func _draw() -> void:
	if _angles.size() < 2 or _wind:
		return
	var a0: float = _angles[0]
	var a1: float = _angles[_angles.size() - 1]
	var r_out: float = _r
	if not is_nan(_lead):  # 02d: on the drawn blade
		a0 = RivetSwipeTip.trail_of(_lead, _from, a0, a1)
		a1 = _lead
		r_out = RivetSwipeTip.out_of_tip(_tip_r)
	if absf(a1 - a0) < MIN_SPAN:
		return
	var fade: float = RivetSwipeTip.fade_of(_after)
	var fill: Color = PLASMA_AMBER if _plasma else CREAM
	var band: PackedVector2Array = RivetSwipeTip.crescent(
		_root, r_out, a0, a1, r_out * RivetSwipeTip.THIN
	)
	var cols: PackedColorArray = PackedColorArray()
	var edge: PackedColorArray = PackedColorArray()
	for s: int in STEPS + 1 + CAP:  # the outer edge, trailing to leading, then the rounded lead
		var k: float = RivetSwipeTip.alpha_at(s) * fade
		@warning_ignore("return_value_discarded")
		cols.append(Color(fill, fill.a * k))
		@warning_ignore("return_value_discarded")
		edge.append(Color(Ink.INK, k))
	for s: int in STEPS:  # the inner edge, leading back to trailing (the tail is one point)
		@warning_ignore("return_value_discarded")
		cols.append(cols[STEPS - s])
	if not Geometry2D.triangulate_polygon(band).is_empty():
		draw_polygon(band, cols)
	draw_polyline_colors(band.slice(0, STEPS + 1 + CAP), edge, EDGE_PX, true)


## 02d: the drawn cell's blade tip about _root this frame (RivetSwipeTip), or NAN (no tip known).
func _drawn_tip(card: Sprite2D) -> void:
	var tip: Vector2 = RivetSwipeTip.tip_of(card)
	_wind = false
	if not tip.is_finite():
		_lead = NAN
		return
	var d: Vector2 = to_local(tip) - _root
	if RivetSwipeTip.winding(card):
		_from = d.angle()
		_wind = true
		return
	_lead = d.angle()
	_tip_r = d.length()


## n33 fight 02b: the smear draws wherever a strike is drawn: the octants whose cell has no swing
## (needs_arc) and the baked blade or claw cells, beyond their tip, so the drawn reach is one in
## every facing. --plasma-wide's held plasma blade keeps its own fan (needs_arc as before).
static func smears(rig: CutRig, o: int) -> bool:
	if RivetSwipe.needs_arc(rig, o):
		return true
	if not RivetSwipe.enabled or not RivetFrames.drawn(rig) or rig.clips.strike_t < 0.0:
		return false
	return not (MeleeHit.plasma_wide and RivetFrames.weapon_of(rig) == RivetSwipe.PLASMA)


## n33 fight 02e: the arc's centre, his feet (rig root) in `view`'s space, where reach is measured.
static func band_root(view: Node2D, rig: Node2D) -> Vector2:
	return view.to_local(rig.global_position)


## The crescent's radius (m) for a hit of `reach_m`: with the sweep the hit's reach plus the body
## it tests (n33 02a); --melee-sweep=off keeps the before (clamped to ARM_MIN_M..REACH_MAX_M).
static func radius_m(reach_m: float) -> float:
	if MeleeSweep.on:
		return maxf(ARM_MIN_M, reach_m + BODY_M)
	return clampf(reach_m, ARM_MIN_M, REACH_MAX_M)


func _sweep(rig: CutRig) -> float:
	var c: MeleeCombo = _pilot.melee.combo
	var side: float = RivetSwipeTip.side_of(c.last_index)
	var h: MeleeHit = RivetSwipeTip.hit_of(c)
	var arc: float = (
		maxf(RivetHeldView.SWEEP_MIN, acos(clampf(h.cone_dot, -1.0, 1.0))) if h else 1.0
	)
	var style: StringName = c.table.swing_style if c.table.single_swing else &""
	return MeleeSwing.angle(rig.clips.strike_t, rig.clips.strike_ph, side, arc, style)


func _reach_m() -> float:
	var h: MeleeHit = RivetSwipeTip.hit_of(_pilot.melee.combo)
	return h.reach_m if h != null else ARM_MIN_M


func _z_over_rigs() -> int:
	return (get_parent() as Node2D).z_index - _rigs.z_index
