class_name StreetBuild
extends RefCounted
## Silhouette study. Select a double-support drawing at rest, never a walking
## pass with the trailing leg in the air. Let the original aim and wound rows win.


static func stand(card: Sprite2D, beat: StreetPerformancePose) -> void:
	if beat.moving or beat.tell > 0 or beat.hurt_age < 14:
		return
	var file: String = card.texture.resource_path.get_file()
	match file:
		StreetCopWalk.EIGHT:
			card.frame_coords.y = 2
		CastContractorAnchors.EIGHT:
			card.frame_coords.y = 4
		CastThugAnchors.EIGHT:
			card.frame_coords.y = 0


static func sole(card: Sprite2D, pin: StreetCopWalk.RigContact) -> Vector2:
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
