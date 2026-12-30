class_name RivetSwipeView
extends Node2D
## n11: the arc of a strike, a child of RivetHeldView (its z, its process order); under his figure
## away from the camera, else over it. n33 02b-02e, 04e-c: a thin crescent (RivetSwipeTip.crescent)
## over the swing's last angles in every facing a strike draws, its lead on the drawn blade tip
## (none known: radius_m); holds its longest arc. n34: the baton's arc (BatonArc). Render only.

const ARM_MIN_M: float = 1.1
const REACH_MAX_M: float = 1.35
const BODY_M: float = 0.45  # 02a: the hurt body's radius the sweep adds to the reach
## Angles kept in the trail, the frames the finished arc lingers fading, the polygon's steps.
const LINGER: int = 6
const STEPS: int = 16
## The before's crescent width share; the ink edge (px).
const THICK: float = 0.1
const EDGE_PX: float = 2.0
const CREAM: Color = Color(0.98, 0.95, 0.84, 1.0)
const MIN_SPAN: float = 0.1
const PLASMA_AMBER: Color = Color(1.0, 0.8, 0.22, 1.0)
const PLASMA_THICK: float = 0.18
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
## 02d: the drawn tip's angle and length about _root (NAN: none), the wind-up tip's angle, shown.
var _lead: float = NAN
var _tip_r: float = 0.0
var _from: float = NAN
var _wind: bool = false
## 04e-c: the longest crescent of this cut (z 0: none); 02g-e: _live, the lunge's camera cell (90).
var _peak: Vector3 = Vector3.ZERO
var _live: bool = false
var _baton: bool = false  # n34: the baton's arc to the lead (BatonArc)


static func make(rigs: CharacterRigs, pilot: StagePilot, rivet_id: int) -> RivetSwipeView:
	var v: RivetSwipeView = RivetSwipeView.new()
	v._rigs = rigs
	v._pilot = pilot
	v._rivet_id = rivet_id
	return v


func _ready() -> void:
	process_priority = 12  # after the held view fed this frame
	if RivetBlow.on():  # n43 claw: the slam falls, it does not sweep
		add_child(RivetSlamMark.make(_rigs, _rivet_id))


func _process(_frame: float) -> void:
	var rig: CutRig = _rigs.rig_for(_rivet_id) if _rigs != null and _pilot != null else null
	if rig == null or rig.head_card == null:
		return
	var o: int = RivetFrames.oct_of(rig)
	var on: bool = smears(rig, o)
	if on:
		_plasma = MeleeHit.plasma_wide and RivetFrames.weapon_of(rig) == RivetSwipe.PLASMA
		_baton = BatonArc.applies(RivetFrames.weapon_of(rig))
	var c: MeleeCombo = _pilot.melee.combo
	var h: MeleeHit = c.current()
	var claw: bool = MeleeSweep.on and RivetCut.swept(rig, c.table.id)  # n45: the katana too
	if claw:
		on = on and MeleeSwing.sharp and h != null and MeleeSweep.cuts(h, c.tick_in)
	else:
		on = on and MeleeSwing.cutting(rig.clips.strike_t, rig.clips.strike_ph)
	z_index = rig.plan.head_z - 1 - _z_over_rigs() if o >= 5 else 0
	_root = band_root(self, rig)
	_r = radius_m(_reach_m()) * SimConst.PX_PER_M
	if on:
		_restart(rig)
		_drawn_tip(rig.head_card)
		var sweep: float = MeleeSweep.span(c, h).y if claw else _sweep(rig)
		var a: float = rig.face_to + sweep * RivetCut.way(rig) - global_rotation
		if not _angles.is_empty():  # one sweep, not the long way round when the aim crosses +-PI
			a = RivetSwipeTip.unwrap(_angles[_angles.size() - 1], a)
		@warning_ignore("return_value_discarded")
		_angles.append(a)
		if _angles.size() > MeleeSmearView.trail_frames(c.table):
			_angles.remove_at(0)
		_keep_peak()
	elif not _angles.is_empty():
		_after += 1
		if _after > LINGER:
			_angles.clear()
	queue_redraw()


## A cut after a pause draws a new arc.
func _restart(rig: CutRig) -> void:
	if _after > 0:
		_peak = Vector3.ZERO
		if RivetCut.shows(rig.head_card):  # n45: a chain's next cut trails from its own start
			_angles.clear()
	if _angles.is_empty():
		_from = NAN
	_after = 0


func _draw() -> void:
	if _angles.size() < 2 or _wind:
		return
	var shape: Vector3 = _held()
	var a0: float = shape.x
	var a1: float = shape.y
	var r_out: float = shape.z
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
	BatonArc.draw(self, _baton, _root, a1, r_out, fade)


## The arc on screen (trailing angle, leading angle, radius px, fade), about arc_root(); ZERO: none.
## The acid look (features/fx/acid) lights it.
func lit_arc() -> Vector4:
	if _angles.size() < 2 or _wind:
		return Vector4.ZERO
	var s: Vector3 = _held()
	var fade: float = RivetSwipeTip.fade_of(_after) if absf(s.y - s.x) >= MIN_SPAN else 0.0
	return Vector4(s.x, s.y, s.z, fade)


func arc_root() -> Vector2:
	return _root


func _shape() -> Vector3:
	return RivetSwipeTip.shape_of(_angles, _lead, _from, _r, _tip_r)


## 04e-c: what draws: the cut's longest crescent so far, else the live one (02g-e: the lunge cell).
func _held() -> Vector3:
	return _peak if _peak.z > 0.0 and not _live else _shape()


func _keep_peak() -> void:
	if _angles.size() >= 2 and not _wind and RivetSwipeTip.longer(_shape(), _peak):
		_peak = _shape()


## 02d: the drawn cell's blade tip about _root this frame, or NAN (no tip known).
func _drawn_tip(card: Sprite2D) -> void:
	var tip: Vector2 = RivetSwipeTip.tip_of(card)
	_wind = false
	_live = RivetSwipeTip.lunge_camera(card)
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


## n33 fight 02b: the smear draws wherever a strike is drawn; --plasma-wide's blade keeps its fan.
static func smears(rig: CutRig, o: int) -> bool:
	if RivetClawSheet.shows(rig.head_card, RivetClawSheet.GRAB) or RivetBlow.falls(rig):
		return false  # n43 claw: a grip cuts nothing, a slam comes straight down
	if RivetCut.thrusts(rig):
		return false  # n45: nor does a thrust
	if RivetSwipe.needs_arc(rig, o):
		return true
	if not RivetSwipe.enabled or not RivetFrames.drawn(rig) or rig.clips.strike_t < 0.0:
		return false
	return not (MeleeHit.plasma_wide and RivetFrames.weapon_of(rig) == RivetSwipe.PLASMA)


## n33 fight 04e-c: the arc's centre, his feet lifted to the blade's height (ShotLift.GUN_H_M) in
## `view`'s space, so the arc passes through the drawn blade, not the floor under it.
static func band_root(view: Node2D, rig: Node2D) -> Vector2:
	return view.to_local(rig.global_position + ShotLift.up_m() * SimConst.PX_PER_M)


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
