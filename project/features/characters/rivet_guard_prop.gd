class_name RivetGuardProp
extends RefCounted
## n39 rivet round 4 (`--rivet-feel`, also on under `--n39`): a guard and a deflect with a blade
## out keep the blade. The base stows the weapon the moment the guard comes up
## (ArenaRigs._gun_shown) and the guard sheet draws bare claws, so the blade blinked out on every
## raise. His own armed cells make no guard (a blade's wind-up reads as a strike coming and turns
## him to profile: filmed, round 4), so the guard rows stay and the held blade (RivetHeldView's
## sprite, the weapon's own painted part, without its paper rim) sits in the guard pose's pincer:
## a lift, a crouch, the cross-block with the blade raised, the perfect deflect with it thrown out.
## A broken guard drops it as before. Render only.

## The pincer per row and facing column (front, 3/4 front, side right, 3/4 back, back) as x, y
## pairs in the cell's pixels from its top-left; read off the sheets on a 20 px grid (round 4).
const PINCER: Dictionary[String, Dictionary] = {
	"p70":
	{
		&"low": [58, 157, 64, 157, 120, 137, 152, 137, 161, 122],
		&"mid": [78, 137, 96, 128, 143, 120, 157, 118, 161, 120],
		&"held": [68, 102, 64, 102, 165, 82, 158, 85, 154, 107],
		&"deflect": [30, 102, 34, 102, 73, 107, 177, 104, 181, 97],
	},
	"p55":
	{
		&"low": [55, 80, 69, 85, 80, 87, 117, 80, 123, 87],
		&"mid": [55, 110, 74, 107, 88, 107, 132, 100, 128, 110],
		&"held": [115, 92, 124, 92, 123, 90, 132, 92, 116, 105],
		&"deflect": [30, 90, 31, 92, 45, 95, 140, 95, 143, 88],
	},
}
## The weapon's screen angle (degrees, 0 = right, -90 = up) per row: [pincer on the left of the
## figure, on the right]. Raised in the guard, thrown out on the deflect.
const ANGLE: Dictionary[StringName, Vector2] = {
	&"low": Vector2(110, 70),
	&"mid": Vector2(-135, -45),
	&"held": Vector2(-100, -80),
	&"deflect": Vector2(180, 0),
}
## Cells whose pincer is behind the body (p55's back view hides both claws in the cross-block).
const BEHIND: Dictionary[String, Array] = {"p55": [&"held/4"]}
const ROWS: Array[StringName] = [&"low", &"mid", &"held"]
const HELD_Z: StringName = &"guard_prop_z"
const SPRITE: StringName = &"guard_prop"
const HELD_MAT: StringName = &"guard_prop_mat"
const HELD_TINT: StringName = &"guard_prop_tint"
## The held parts are painted pale for the old top-down look; his drawn blades are rust and
## copper. The tint takes the part to the figure's tone (his sheets' mean is about (92, 63, 44)).
const TINT: Color = Color(0.68, 0.55, 0.45)


## The arena's rig feed (ArenaRigs._gun_shown): the weapon is stowed while the guard blocks,
## unless held() keeps it.
static func stows(guard: PlayerGuard, wielding: bool) -> bool:
	return guard != null and guard.blocks_attack() and not held(guard, wielding)


## A blade stays in his hand while the guard is raised; a broken guard
## drops it to the bare stagger row as before. A gun is still stowed (the guard holds his fire,
## and its held part is a top-down view that reads as a canister when raised: filmed, round 4).
static func held(guard: PlayerGuard, wielding: bool) -> bool:
	return RivetBeats.on() and wielding and guard.up() and not guard.broken()


## The arena's rig feed: his drawn claw strike is still running though the sim's swing ended
## (a finisher cuts its swing short, StanceFinish.step), so the claw keeps the stage and the gun
## stays stowed. Filmed (round 4, gauntlet seed 5): between two chained finishers the gun's aim
## cell came back for 15 frames.
static func claw_clip(rig: CutRig, wielding: bool) -> bool:
	return RivetBeats.on() and rig != null and not wielding and rig.clips.strike_t >= 0.0


## A blade is in his hand (its held part rides the guard rows' pincer: the counter stance's
## crouch takes it too). A blade is a weapon with a drawn wind-up strip (RivetWindup).
static func blade_out(rig: CutRig) -> bool:
	var weapon: StringName = RivetFrames.weapon_of(rig)
	var art: String = ViewMode.shared().art
	var eq: String = RivetStrips.DIR + art + "/rivet_eq_" + String(weapon) + RivetWindup.FILE
	return weapon != &"" and RivetStrips.has_file(eq)


## RivetHeldView: the guard pose stands over the drawn card with a row that holds the weapon
## (the card's own weapon is hidden under it), so the held sprite is wanted.
static func shows(rig: CutRig) -> bool:
	return RivetBeats.on() and row_of(_pose(rig)) != &""


## RivetHeldView's early out: the drawn figure carries the weapon (RivetStrips.hides_held) and no
## guard pose holds it.
static func hides(rig: CutRig) -> bool:
	return rig != null and RivetStrips.hides_held(rig) and not shows(rig)


## RivetHeldView, after it placed its sprite `s` (the weapon is out): hidden while the drawn
## card owns the weapon (d9: the smear only), but on a guard row with a pincer it sits in it;
## the pose places it again last in the frame (follow).
static func place(rig: CutRig, s: Sprite2D) -> void:
	s.visible = s.visible and not RivetFrames.owns_weapon(rig)
	var pose: Sprite2D = _pose(rig)
	if pose != null:
		pose.set_meta(SPRITE, s)
	if not _put(pose, s):
		_release(s)


## PlayerGuardPose's late pass: the pose this frame (row, cell, lean, slide) carries the weapon;
## a pose that went down this frame drops it.
static func follow(pose: Sprite2D) -> void:
	var held_by: Variant = pose.get_meta(SPRITE) if pose.has_meta(SPRITE) else null
	if not is_instance_valid(held_by):
		return
	var s: Sprite2D = held_by
	if not s.has_meta(HELD_Z):
		return
	if not s.visible:  # RivetHeldView hid it this frame: the weapon is not out
		_release(s)
		return
	if _put(pose, s):
		HeldPitchArt.face(s)
	else:
		s.visible = false
		_release(s)


static func _put(pose: Sprite2D, s: Sprite2D) -> bool:
	var row: StringName = row_of(pose)
	var art: String = ViewMode.shared().art
	if row == &"" or not RivetBeats.on() or not PINCER.has(art):
		return false
	var col: int = pose.frame % RigHeadCard.FRAMES
	var cell: Vector2 = pose.texture.get_size() / Vector2(pose.hframes, pose.vframes)
	var xy: PackedInt32Array = PINCER[art][row]
	var at: Vector2 = Vector2(xy[col * 2], xy[col * 2 + 1])
	var left: bool = (at.x < cell.x * 0.5) != pose.flip_h
	if pose.flip_h:
		at.x = cell.x - at.x
	var deg: Vector2 = ANGLE[row]
	s.global_position = pose.global_transform * (pose.offset + at)
	s.global_rotation = deg_to_rad(deg.x if left else deg.y)
	s.visible = true
	if not s.has_meta(HELD_Z):
		s.set_meta(HELD_Z, s.z_index)
		s.set_meta(HELD_MAT, s.material)
		s.set_meta(HELD_TINT, s.self_modulate)
		s.self_modulate = TINT
		_rims(s, false)  # the part's cream paper rim: a halo the drawn figure does not have
	s.material = null  # the part's print material is the paper-doll's cut-out look
	var back: Array = BEHIND.get(art, [])
	var behind: bool = back.has(StringName("%s/%d" % [row, col]))
	s.z_index += RigDepthSort.eff_z(pose) + (-1 if behind else 1) - RigDepthSort.eff_z(s)
	return true


static func _release(s: Sprite2D) -> void:
	if s.has_meta(HELD_Z):
		s.z_index = s.get_meta(HELD_Z)
		s.material = s.get_meta(HELD_MAT)
		s.self_modulate = s.get_meta(HELD_TINT)
		s.remove_meta(HELD_TINT)
		s.remove_meta(HELD_Z)
		s.remove_meta(HELD_MAT)
		_rims(s, true)


static func _rims(s: Sprite2D, shown: bool) -> void:
	for c: Node in s.get_children():
		if c is Sprite2D and String(c.name).begins_with("Rim"):
			(c as Sprite2D).visible = shown


## The guard pose's row that holds a weapon: &"low", &"mid", &"held", &"deflect", else &"".
static func row_of(pose: Sprite2D) -> StringName:
	if pose == null or not pose.visible or pose.texture == null:
		return &""
	@warning_ignore("integer_division")
	var row: int = pose.frame / RigHeadCard.FRAMES
	if RivetCollar.strip(pose.texture.resource_path).ends_with(PlayerGuardPose.BEAT_STRIP):
		return &"deflect" if row == 0 else &""
	return ROWS[row] if row < ROWS.size() else &""


static func _pose(rig: CutRig) -> Sprite2D:
	if rig == null or rig.head_card == null:
		return null
	return rig.head_card.get_node_or_null(PlayerGuardPose.CHILD) as Sprite2D
