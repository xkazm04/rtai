class_name RivetLean
extends RefCounted
## n17 rivet-strike item 2 (owner 2026-11-11 "attach movement with melee"; GhostLunge's idea for
## Rivet): through a melee weapon's strike the drawn figure leans about his feet (the card's
## origin, so the boot line stays planted): back off the target through the view's wind-up, into
## the blow from the contact on, then upright again over the recovery. The lean goes toward his
## facing's screen side (cos of the screen octant: full on the sides, 0.71 on the diagonals, none
## straight toward or away, where a lean cannot show). Per weapon in melee_weapons.json
## (`lean_back_deg`, `lean_in_deg`; absent = upright, as the claw). Render only.
## `--rivet-lean=off` (CastFlags) = before (every strike upright).

## n17 item 4 (DEFECTS #12): a shot's recoil (RigClips.recoil: per weapon from arena.json
## rig_kick, 0.4-1.6, a throw's negative swing forward; decays with the clip, ~10 ticks) tips the
## drawn figure back about his feet by KICK_DEG per unit when no strike plays: the fire cell's arm
## and body kick with the round (before, one held pose). `--rivet-kick=off` (CastFlags) = before.
const KICK_DEG: float = 3.0
## n33 04c (item 4): that tip is 1.5 px at 32 px/m for every gun (the gauntlet sends each round as
## 1.0) and none firing up or down the screen (a tip about the feet seen end-on). A round now also
## snaps the drawn figure back along the barrel, opposite the aim's screen octant: SNAP[weapon].x
## metres at SNAP_REF of his height (a shear for the sideways part, a stretch or squash for the
## up/down part, both about the boot line, so the feet stay), full for .y ticks, eased out by .z.
## recoil only clocks it (its decay); the weight is this table's. `snap` false = the before.
const SNAP_REF: float = 0.6
const SNAP_DEFAULT: Vector3 = Vector3(0.30, 3.0, 12.0)
const SNAP: Dictionary[StringName, Vector3] = {
	&"pistol": Vector3(0.30, 3.0, 12.0),
	&"machine_pistol": Vector3(0.30, 1.0, 4.0),
	&"gloria": Vector3(0.30, 3.0, 12.0),
	&"plasma_rifle": Vector3(0.30, 3.0, 10.0),
	&"assault-rifle": Vector3(0.30, 3.0, 12.0),
	&"shotgun": Vector3(0.42, 4.0, 14.0),
	&"hand_cannon": Vector3(0.55, 2.0, 18.0),
	&"rocket_launcher": Vector3(0.55, 2.0, 18.0),
	&"mini_nuke": Vector3(0.55, 2.0, 18.0),
	&"gatling": Vector3(0.07, 0.0, 3.0),
	&"flamethrower": Vector3(0.04, 0.0, 3.0),
}
## n33 04c-e: the recoil clock (RigClips.RECOIL_DECAY 6/s, one round = 10 ticks) has its last live
## tick at 9, then age_ticks is INF; an ease that ran on to tick 12 or 18 popped back from 9 px.
## The ease now ends here, so it reaches 0 on the clock's last live tick.
const REST_MAX: float = 9.0
const PEAK: StringName = &"rivet_kick_peak"
const LAST: StringName = &"rivet_kick_last"
const AIMED: StringName = &"rivet_kick_oct"

static var enabled: bool = true
static var kick: bool = true
static var snap: bool = true
## n17: a strike cell stands planted (no walk bob or sway on it); false = the before (it bobbed
## 1.4 world px with the gait while he moved: 2.8 px at 64 px/m). `--rivet-lean=off` clears both.
static var plant: bool = true
static var _by: Dictionary[StringName, Vector2] = {}


## True while `rig` plays a strike clip and strikes stand planted: RivetFrames drops the walk's
## bob and sway on the strike cells (the strike's weight is the lean, not the gait).
static func held(rig: CutRig) -> bool:
	return plant and enabled and rig.clips.strike_t >= 0.0


## The lean (radians, + = clockwise on screen) of `rig` this frame; 0 outside a weapon strike.
static func rad(rig: CutRig) -> float:
	var shot: bool = rig.clips.strike_t < 0.0
	var side: float = cos((_shot_oct(rig) if shot else RivetFrames.oct_of(rig)) * PI * 0.25)
	if rig.dead or absf(side) < 0.01:
		return 0.0
	if shot:
		return deg_to_rad(-KICK_DEG * rig.clips.recoil) * side if kick else 0.0
	var lean: Vector2 = of(RivetFrames.weapon_of(rig))
	if not enabled or lean == Vector2.ZERO:
		return 0.0
	return deg_to_rad(deg_at(lean, rig.clips.strike_t, rig.clips.strike_ph)) * side


## The lean in degrees (- = back) at `t` seconds into a strike of phases `ph` (wind-up, active,
## recovery seconds) for `lean` (x back, y in): eased back over the wind-up, full in from the
## contact through the active phase, eased upright over the recovery; 0 in the hold after it.
static func deg_at(lean: Vector2, t: float, ph: Vector3) -> float:
	var w: float = maxf(ph.x, 0.001)
	if t < ph.x:
		return -lean.x * smoothstep(0.0, 1.0, t / w)
	if t < ph.x + ph.y:
		return lean.y
	var r: float = maxf(ph.z, 0.001)
	return lean.y * (1.0 - smoothstep(0.0, 1.0, (t - ph.x - ph.y) / r))


## A weapon's (back, in) lean in degrees from melee_weapons.json, ZERO for a gun or the claw.
static func of(weapon: StringName) -> Vector2:
	if weapon == &"":
		return Vector2.ZERO
	if _by.is_empty():
		for id: StringName in MeleeTable.weapon_ids():
			var m: MeleeTable = MeleeTable.weapon(id)
			_by[id] = Vector2(m.lean_back_deg, m.lean_in_deg)
	return _by.get(weapon, Vector2.ZERO)


## The snap's push (m, screen axes: + = right / toward the camera) on `rig` this frame; ZERO at
## rest, through a strike, on a throw (negative recoil) and with the kick off.
static func push_m(rig: CutRig) -> Vector2:
	var age: float = age_ticks(rig)
	if not (snap and kick) or rig.dead or rig.clips.strike_t >= 0.0:
		return Vector2.ZERO
	var w: Vector3 = snap_of(RivetFrames.weapon_of(rig))
	var end: float = maxf(minf(w.z, REST_MAX), w.y + 0.001)
	var e: float = 1.0 if age <= w.y else 1.0 - smoothstep(w.y, end, age)
	var o: int = _shot_oct(rig)
	return Vector2.ZERO if e <= 0.0 else -Vector2.from_angle(o * PI * 0.25) * w.x * e


## Ticks since the round that set `rig`'s recoil (its rise is the round; its decay the clock),
## INF with no recoil up. Call once per pose: it keeps the last reading on the rig.
static func age_ticks(rig: CutRig) -> float:
	var r: float = rig.clips.recoil
	var last: float = rig.get_meta(LAST, 0.0)
	if r > last + 0.01:
		rig.set_meta(PEAK, r)
		rig.set_meta(AIMED, RivetFrames.oct_of(rig))
	rig.set_meta(LAST, r)
	if r <= 0.0:
		return INF
	var peak: float = rig.get_meta(PEAK, r)
	peak = maxf(peak, r)
	return (peak - r) / RigClips.RECOIL_DECAY * SimClock.TICK_RATE


## The facing the round left in: the recoil runs out along that barrel. By the facing of the tick it
## turned with him, and he lost or gained a fifth of his height within the kick (n45 guns-all).
static func _shot_oct(rig: CutRig) -> int:
	var o: int = RivetFrames.oct_of(rig)
	var last: float = rig.get_meta(LAST, 0.0)
	var fresh: bool = rig.clips.recoil <= 0.0 or rig.clips.recoil > last + 0.01
	return o if fresh or not RivetGlide.on() else rig.get_meta(AIMED, o)


## A weapon's snap (metres, full ticks, rest tick); SNAP_DEFAULT for a gun the table lacks.
static func snap_of(weapon: StringName) -> Vector3:
	return SNAP.get(weapon, SNAP_DEFAULT)


## Shears and stretches the posed `card` (rotation and scale set) by the snap about its boot line,
## the card's origin; `h_m` = his standing height. Unsheared at rest.
static func snap_card(rig: CutRig, card: Sprite2D, h_m: float) -> void:
	var d: Vector2 = push_m(rig) / maxf(SNAP_REF * h_m, 0.01)
	var sk: float = atan(clampf(d.x, -0.6, 0.6))
	card.global_skew = sk
	if d != Vector2.ZERO:
		var gs: Vector2 = card.global_scale
		card.global_scale = Vector2(gs.x, gs.y * (1.0 - d.y) / cos(sk))
