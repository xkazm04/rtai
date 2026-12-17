extends GutTest

const ARM := preload("res://dev/field/arm_ik.gd")


func test_contacts_are_anchored_in_local_socket_space() -> void:
	var shoulder := Vector3(.359, -.331, -.143)
	var grip := Vector3(.22, -.24, -.57)
	for lengths: Vector2 in [Vector2(.35, .267), Vector2(.349, .426)]:
		for side: int in [-1, 1]:
			var pole := Vector3(float(side), -1., -.51)
			var joint: Vector3 = ARM.elbow(shoulder, grip, pole, lengths)
			assert_almost_eq(joint.distance_to(shoulder), lengths.x, .00001)
			assert_almost_eq(joint.distance_to(grip), lengths.y, .00001)
			var offset := pole.slide(shoulder.direction_to(grip))
			assert_gt((joint - shoulder).dot(offset), .0)
			assert_eq(joint, ARM.elbow(shoulder, grip, pole, lengths))


func test_hydraulic_forearm_takes_up_overreach() -> void:
	var size := Vector2(.349, .426)
	var limits := Vector2(.01, size.x)
	for d: float in [.012, 1.4]:
		var grip := Vector3.FORWARD * d
		var joint: Vector3 = ARM.elbow(Vector3.ZERO, grip, Vector3.DOWN, size, limits)
		assert_almost_eq(joint.length(), size.x, .00001)
		assert_almost_eq(-joint.z, limits.x if d < .1 else limits.y, .00001)


func test_coincident_or_parallel_sockets_fold_predictably() -> void:
	var size := Vector2(.35, .267)
	for grip: Vector3 in [Vector3.ZERO, Vector3.DOWN * .4, Vector3.FORWARD * .4]:
		var joint: Vector3 = ARM.elbow(Vector3.ZERO, grip, grip, size)
		assert_true(joint.is_finite())
		assert_almost_eq(joint.length(), size.x, .00001)
		if not grip.is_zero_approx():
			assert_almost_eq(joint.distance_to(grip), size.y, .00001)
