class_name StreetBuild
extends RefCounted
## Silhouette study. Keep the rig's support under its existing drawing. The
## resting poses that need a separate strip are selected in CastCardPose.

## Offsets from cell centre, in source pixels before the mirror. The contractor
## keeps the same footing throughout all four rows. Register the reach of the
## heavy chassis separately. Only the gunner needs a distinct resting mark.
const TRIM: StringName = &"street_attack_trim"
const EDGE: int = 20
const THUG_IDLE_55: Array[float] = [0.0, 0.0, 4.0, 34.0, -32.0]
const THUG_IDLE_70: Array[float] = [0.0, 42.0, 22.0, 0.0, 0.0]
const REST_55: Dictionary[StringName, Array] = {
	&"contractor": [0, 30, 26, 22, -20],
	&"robot_thug": [0, 0, 4, 24, -24],
	&"robot_gunner": [0, 10, 0, -12, 0],
}
const REST_70: Dictionary[StringName, Array] = {
	&"contractor": [0, 16, 6, 0, 0],
	&"robot_thug": [0, 22, 22, 0, 0],
	&"robot_gunner": [0, 30, 4, 3, -12],
}


static func rest_x(card: Sprite2D, beat: StreetPerformancePose) -> float:
	if card.vframes != 4:
		return 0.0
	var fixed: bool = beat.kind != &"robot_gunner"
	if not fixed and (beat.moving or beat.tell > 0 or card.frame_coords.y != 3):
		return 0.0
	if not REST_55.has(beat.kind) or card.frame_coords.x >= 5:
		return 0.0
	var art: String = card.texture.resource_path
	if not art.ends_with("_attack.png"):
		return 0.0
	var marks: Dictionary[StringName, Array] = REST_55 if "/p55/" in art else REST_70
	var x: float = marks[beat.kind][card.frame_coords.x]
	if beat.kind == &"robot_thug" and card.frame_coords.y in [1, 2]:
		x = _reach_x(card.frame_coords, x, "/p55/" in art)
	if beat.kind == &"robot_thug" and card.frame_coords.y == 3 and not beat.moving:
		# The folded hand is shared between the last three ticks of anticipation
		# and the unhurried idle. Only settle onto the waiting boot in the latter.
		var rest: Array[float] = THUG_IDLE_55 if "/p55/" in art else THUG_IDLE_70
		var loaded: float = smoothstep(5.0, 12.0, beat.shot_age) if beat.shot_age >= 0 else 1.0
		if beat.tell == 0:
			x = lerpf(x, rest[card.frame_coords.x], loaded)
	if not fixed and beat.shot_age >= 0:
		x *= smoothstep(6.0, 12.0, beat.shot_age)
	return -x if card.flip_h else x


## Measure the load-bearing shoe, not the low swinging hand. A long step
## still carries some weight forward instead of recentering the whole pose.
static func _reach_x(cell: Vector2i, current: float, low: bool) -> float:
	if low and cell.x == 2 and cell.y == 1:
		return 24.0
	if not low and cell.x == 1:
		return 28.0
	return current


## The forward reach in both strips sits to the right of the standing figure.
## Match the midpoint of the two shoes behind the claw. This is a local offset:
## actor transform, contact shadow and gameplay reach must not travel laterally.
static func frontal_reach(card: Sprite2D) -> float:
	var cell: Vector2i = card.frame_coords
	if cell.x != 0 or cell.y not in [1, 2]:
		return 0.0
	var art: String = card.texture.resource_path
	if not art.ends_with("/robot_thug_attack.png"):
		return 0.0
	var x: float = 28.0
	if "/p55/" in art:
		x = 90.0 if cell.y == 1 else 76.0
	return x if card.flip_h else -x


static func sole(card: Sprite2D, pin: StreetCopWalk.RigContact) -> Vector2:
	if card.has_meta(&"contact_sole"):
		var point: Vector2 = card.get_meta(&"contact_sole")
		return point
	var index: int = card.frame_coords.x * card.vframes + card.frame_coords.y
	var marks: Array[Vector4]
	if pin != null and pin.registered != null:
		marks = pin.registered.marks
	elif card.vframes == 8:
		var low: bool = ViewMode.shared().art == "p55"
		var file: String = card.texture.resource_path.get_file()
		match file:
			StreetCopWalk.EIGHT:
				marks = StreetPatrolAnchors.WALK55 if low else StreetPatrolAnchors.WALK70
			StreetCopWalk.RUN:
				marks = StreetPatrolAnchors.RUN55 if low else StreetPatrolAnchors.RUN70
			_:
				marks = CastCardKinds.foe_marks(file, low)
	if index >= marks.size():
		return Vector2.ZERO
	var ink: Vector4 = marks[index]
	return Vector2(-ink.x if card.flip_h else ink.x, ink.y)


## Angles are measured from upright. Front and back mostly read through shoulder
## width. In profile the line from boot to crown carries the forward weight.
static func stance(beat: StreetPerformancePose) -> Transform2D:
	var direction: float = beat.facing.x
	match beat.kind:
		&"patrol_cop":
			return Transform2D(-0.035 * direction, Vector2(0.94, 1.035), 0.0, Vector2.ZERO)
		&"contractor":
			return Transform2D(0.085 * direction, Vector2(1.09, 0.95), 0.0, Vector2.ZERO)
		&"robot_thug":
			return Transform2D(0.065 * direction, Vector2(1.035, 0.965), 0.0, Vector2.ZERO)
		&"robot_gunner":
			return Transform2D(-0.055 * direction, Vector2(0.97, 1.035), 0.0, Vector2.ZERO)
	return Transform2D.IDENTITY


## Keep leg chains under the pelvis and turn the connected shoulders and head
## in opposition. The flat kit shares its patrol and workman body plan.
static func pose_rig(rig: CutRig, beat: StreetPerformancePose) -> void:
	var turn: float = 0.0
	match beat.kind:
		&"patrol_cop":
			turn = -0.085
			rig.torso.scale.y *= 0.94
		&"contractor":
			turn = 0.27
			rig.torso.scale.y *= 1.15
			rig.head.scale *= 1.08
		&"robot_thug":
			turn = 0.18
			rig.torso.scale.y *= 1.1
		&"robot_gunner":
			turn = -0.19
			rig.torso.scale.y *= 0.86
			rig.head.scale *= 1.1
	rig.torso.rotation += turn
	rig.pelvis.rotation -= turn * 0.50
	rig.head.rotation -= turn


## Columns 1..3 run into their right cut line. The mip chain leaks a sliver
## backwards into the next column. Narrow its transparent left margin without
## moving the ink. Keep frame_coords intact for copies made on a lethal hit.
static func trim(card: Sprite2D) -> void:
	var col: int = card.frame_coords.x
	if col < 2 or card.hframes != 5 or card.vframes != 4 or card.centered:
		return
	if card.region_enabled or card.region_rect != Rect2():
		return
	if card.texture.resource_path.get_file() != "contractor_attack.png":
		return
	card.set_meta(TRIM, card.offset)
	if not card.texture_changed.is_connected(untrim.bind(card)):
		@warning_ignore("return_value_discarded")
		card.texture_changed.connect(untrim.bind(card))
	var span: Vector2 = card.texture.get_size() - Vector2(EDGE * card.hframes, 0)
	card.region_rect = Rect2(Vector2(EDGE * (col + 1), 0), span)
	card.region_enabled = true
	if not card.flip_h:
		card.offset.x += EDGE


## A living card resets before its next pose. A dead one may be reused by its
## authored fall, even if the actor has already left the live performance pass.
static func untrim(card: Sprite2D) -> void:
	if card.has_meta(TRIM):
		card.offset = card.get_meta(TRIM)
		card.remove_meta(TRIM)
		card.region_enabled = false
		card.region_rect = Rect2()
