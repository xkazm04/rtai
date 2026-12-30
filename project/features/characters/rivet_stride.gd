class_name RivetStride
extends RefCounted
## n10 world (the owner's "angle of movement"): a walk grid is drawn striding the way the figure
## faces and its row follows the aim, so a twin-stick strafe or backpedal walked the drawn legs
## across the ground. This is RigHips for a strip: past RigHips.BACKPEDAL_RAD the walk folds and
## the grid plays backwards, and the row turns toward the walk by at most TWIST_ROWS (a whole
## turn would point the drawn gun off the aim; the fire cells still draw the aim's own octant).
## Drawn locomotion steps by ground distance. Eight walk columns show contact/down/passing/up for
## each foot in base-octant order (evidence/n9/rivet_walk8_measure.md). --rivet-walk=4 uses gait
## phase, =bob the facing card and =walk8 keeps walking above RUN_FROM_MPS. Run8 adds flight.
## Native grids paint the weapon. The fallback adds a held sprite. Fire, strikes and
## --rivet-walk-armed=off use the equipped pose. A missing armed run keeps its native walk.
## The armed cycle doubles the mean of both profile rows' contact-to-contact stance travel over
## two of four frames (evidence/n9/rivet_walk_armed_cycle.md). The flamer uses the bare walk cycle.
## The row factor shortens a run where its stance travels less than the bare profile.
## RivetWalk.cycle_cell returns the active grid's drawn cycle in cell pixels.
## RivetWalk.row_k looks up the run's measured octant and defaults to 1.
## RivetWalk.frame_of takes one full stride, or two steps, as a phase cycle.

## P55 front-right/front-left vs bare (54.5/55): pistol 43/49, rifle 41.5/49, blade 46/53,
## heavy 42/45.5, flamer 37/51. Left profiles vs 50: heavy 46, flamer 50. At p70, heavy left
## is 59/63, flamer front-left 42/46 and flamer left 58/63.
const OCT_RAD: float = PI * 0.25
## How far the legs' row may turn off the aim, in rows of 45 degrees; 0 = the row is the aim's.
const TWIST_ROWS: int = 1
## Rows past the halfway point a walk must lean before the row changes (a flicker guard).
const HOLD_ROWS: float = 0.25
## How far past the fold angle a walk must go to change between stepping forward and backward.
const FOLD_HOLD_RAD: float = deg_to_rad(15.0)
## The shortest time a turned row stays up: a reversal's frame of crossing never draws a row.
const DWELL_S: float = 0.1
const META_ROW: StringName = &"rivet_stride_row"
const META_AT: StringName = &"rivet_stride_at"
const META_BACK: StringName = &"rivet_stride_back"
## n11: how far past an octant's half-width the look must go before the drawn octant changes (a
## cursor resting on a boundary flipped the card every frame), and the octant last drawn.
const OCT_HOLD_RAD: float = deg_to_rad(4.0)
const OCT_AT: StringName = &"rivet_oct_at"
## The sheet row facing left, and its first half stride's place in RivetSoles' rows.
const LEFT_PROFILE_ROW: int = 6
const LEFT_PROFILE_SOLES: int = 6
const RIGHT_PROFILE_SOLES: int = 2
static var enabled: bool = true


static func profile_cycle(card: Sprite2D, px_per_texel: float, fallback: float) -> float:
	if card != null and card.texture != null and card.frame_coords.y == StrideMatch.PROFILE_ROW:
		var travel: Vector2 = RivetGridStride.shared().walk_profile_travel.get(
			RivetPaint.sheet_of(card), Vector2.ZERO
		)
		if travel != Vector2.ZERO and card.hframes == 4:
			var sole: float = travel.x if card.frame_coords.x < 2 else travel.y
			return StrideMatch.cycle_length(sole, 1, card.hframes, px_per_texel)
	var measured: float = StrideMatch.profile_cycle(card, px_per_texel, -1.0)
	var own: float = _side_travel(card, measured < 0.0 and RivetGlide.on())
	if own > 0.0:
		return StrideMatch.cycle_length(own, 1, card.hframes, px_per_texel)
	return measured if measured >= 0.0 else fallback


## n45 gun-steps: how far the drawn boot travels on a left-profile gun walk (texels), 0 for any
## other drawing. The lengths above and StrideMatch's are the right profile's; `right`: they have
## none for this weapon (n45 guns-all).
static func _side_travel(card: Sprite2D, right: bool) -> float:
	if card == null or card.texture == null or card.hframes != 4:
		return 0.0
	var row_at: int = card.frame_coords.y
	if row_at != LEFT_PROFILE_ROW and not (right and row_at == StrideMatch.PROFILE_ROW):
		return 0.0
	var soles: PackedVector4Array = RivetSoles.of(RivetPaint.sheet_of(card))
	if soles.is_empty():
		return 0.0
	var from: int = LEFT_PROFILE_SOLES if row_at == LEFT_PROFILE_ROW else RIGHT_PROFILE_SOLES
	var boot: Vector4 = soles[from + (0 if card.frame_coords.x < 2 else 1)]
	return boot.x - boot.y


## The drawn octant of the look (0 = screen right, +1 = 45 deg toward the camera): the aim the feed
## hands the rig, not the head (the facing spring lags it), held at the boundary.
static func oct_of(rig: CutRig) -> int:
	var a: float = rig.face_to
	var last: int = rig.get_meta(OCT_AT, -1)
	if last >= 0 and absf(angle_difference(a, last * OCT_RAD)) <= PI / 8.0 + OCT_HOLD_RAD:
		return last
	var o: int = posmod(roundi(a / OCT_RAD), 8)
	rig.set_meta(OCT_AT, o)
	return o


## The octant of the grid row drawn for a figure aiming along octant `o`. Below the hips' walking
## speed the row holds, so a reversal's one-tick stop does not snap it back to the aim.
static func row(rig: CutRig, o: int) -> int:
	if not enabled:
		return o
	var last: int = rig.get_meta(META_ROW, o)
	var held: int = wrapi(last - o, -4, 4)
	if absi(held) > TWIST_ROWS:
		held = 0
	if rig.vel_in.length() < RigHips.MOVE_PX_S:
		return posmod(o + held, 8)
	var rows: float = _folded(rig, o) / OCT_RAD
	var at: float = rig.get_meta(META_AT, -INF)
	var dwelt: bool = rig.t_alive - at >= DWELL_S
	if dwelt and absf(rows - held) > 0.5 + HOLD_ROWS:
		var turn: int = clampi(roundi(rows), -TWIST_ROWS, TWIST_ROWS)
		if RivetStop.on():  # n45: a strafe turned round goes through the aim's own row
			turn = clampi(turn, held - 1, held + 1)
		if turn != held:
			rig.set_meta(META_AT, rig.t_alive)
		held = turn
	var out: int = posmod(o + held, 8)
	rig.set_meta(META_ROW, out)
	return out


## +1 walks the grid forward, -1 backward (the walk is behind octant `o`: a backpedal).
static func direction(rig: CutRig, o: int) -> float:
	if not enabled or rig.vel_in.length() < RigHips.MOVE_PX_S:
		return 1.0
	return -1.0 if _backward(rig, _rel(rig, o)) else 1.0


static func _rel(rig: CutRig, o: int) -> float:
	return wrapf(rig.vel_in.angle() - o * OCT_RAD, -PI, PI)


static func _folded(rig: CutRig, o: int) -> float:
	var rel: float = _rel(rig, o)
	return wrapf(rel + PI, -PI, PI) if _backward(rig, rel) else rel


## The fold is latched so a strafe leaning back across the fold angle does not flip the row.
static func _backward(rig: CutRig, rel: float) -> bool:
	var was: bool = rig.get_meta(META_BACK, false)
	var limit: float = RigHips.BACKPEDAL_RAD + (-FOLD_HOLD_RAD if was else FOLD_HOLD_RAD)
	var back: bool = absf(rel) > limit
	rig.set_meta(META_BACK, back)
	return back
