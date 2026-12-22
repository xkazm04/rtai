class_name StreetBeats
extends RefCounted
## Timing study. In the two four-row sheets the second row has a painted
## release. Keep the first row during the tell, then show contact and recovery.

## The claw sheet's row with the hand closed at the shoulder.
const FOLD: int = 3


static func sequence(card: Sprite2D, beat: StreetPerformancePose) -> void:
	var file: String = card.texture.resource_path.get_file()
	if file == "contractor_attack.png" and not beat.facing.is_zero_approx():
		# A recovering head can still sway through an octant when a fresh action
		# starts. Keep the whole-body drawing pointed along the actual commitment.
		var face: Vector2i = RigHeadCard.frame_of(beat.facing.angle())
		card.frame_coords.x = face.x
		card.flip_h = face.y == 1
	if file in ["contractor_attack.png", "robot_gunner_attack.png"]:
		card.frame_coords.y = release_row(beat.tell, beat.shot_age, card.frame_coords.y)
	elif file == StreetCopWalk.EIGHT and beat.shot_age in [0, 1] and not beat.moving:
		if not card.has_meta(&"contact_sole"):
			card.frame_coords.y = 0
	if beat.hurt_age >= 0 and beat.hurt_age < 60 and card.material is ShaderMaterial:
		if (card.material as ShaderMaterial).shader == RobotHitAnswer.METAL:
			# The live plate and its copy now share geometry. Keep the impact stamp.
			card.set_instance_shader_parameter(&"kick", Vector2.ZERO)


static func release_row(tell: int, age: int, row: int) -> int:
	if tell > 0:
		return 0
	if age == 0:
		return 1
	if age > 0 and age <= 3:
		return 2
	return row


## The melee clock predicts a deadline even after interruption. Only a
## completed swing starts cooldown. A scripted strike can stamp shot_tick.
static func claw_age(h: Fighter, agent: EnemyAgent, tick: int) -> int:
	if h.swing_left > 0:
		return -1
	var due: int = h.swing_tick + agent.arch.telegraph_ticks
	if h.swing_tick < 0:
		due = agent.shot_tick
	var age: int = tick - due
	if age < 0 or age > CastCardPose.RECOVERY_TICKS or h.hurt_tick >= due:
		return -1
	if agent.shot_tick == due or agent.cooldown > 0 or agent.state == EnemyAgent.State.FIRE:
		return age
	return -1


static func folds(h: Fighter) -> bool:
	return absf(h.facing.x) > 0.42


static func claw(h: Fighter, agent: EnemyAgent, tick: int) -> int:
	if h.swing_left > 0:
		# In profile the arc crosses the entire body. Pass through the folded
		# hand for 50 ms. The reach and contact still wait for the real strike.
		return FOLD if h.swing_left <= 3 and folds(h) else 0
	var age: int = claw_age(h, agent, tick)
	if age < 0:
		return -1
	# Open hand, close and draw back to the shoulder.
	if age <= 1:
		return 1
	return 2 if age <= 4 else 3


static func lean(beat: StreetPerformancePose) -> Transform2D:
	var weight: float = turn(beat)
	if is_zero_approx(weight):
		return Transform2D.IDENTITY
	var pitch: float = weight * beat.facing.x
	var drop: float = weight * (0.32 + absf(beat.facing.y) * 0.30)
	return Transform2D(pitch, Vector2(1.0, 1.0 - drop), 0.0, Vector2.ZERO)


static func turn(beat: StreetPerformancePose) -> float:
	if beat.calm:
		return 0.0
	if beat.hurt_age >= 0 and beat.hurt_age < 18:
		return recover(beat.kind, beat.hurt_age)
	if beat.tell > 0:
		var settle: float = 1.0 - smoothstep(0.0, 20.0, float(beat.tell))
		match beat.kind:
			&"contractor":
				return 0.125 * settle
			&"robot_thug":
				return -0.095 + 0.175 * settle
			&"robot_gunner":
				return 0.085 * smoothstep(0.0, 0.6, settle)
		return 0.085 * settle
	if beat.shot_age >= 0 and beat.shot_age <= 9:
		if beat.kind == &"robot_thug":
			return 0.095 * (1.0 - smoothstep(1.0, 6.0, float(beat.shot_age)))
		return -0.125 * (1.0 - smoothstep(0.0, 9.0, float(beat.shot_age)))
	if beat.pinned > 6:
		return 0.105 * smoothstep(6.0, 19.0, beat.pinned)
	return 0.0


static func recover(kind: StringName, age: int) -> float:
	var t: float = age
	var kick: float = smoothstep(0.0, 3.0, t) * (1.0 - smoothstep(3.0, 13.0, t))
	var catch: float = smoothstep(6.0, 12.0, t) * (1.0 - smoothstep(12.0, 18.0, t))
	match kind:
		&"patrol_cop":
			return -0.06 * kick + 0.085 * catch
		&"contractor":
			return -0.085 * kick + 0.115 * catch
		&"robot_thug":
			return -0.05 * kick + 0.095 * catch
		&"robot_gunner":
			return -0.09 * kick + 0.045 * catch
	return -0.045 * kick + 0.055 * catch
