extends GutTest

const FIRST: Rect2i = Rect2i(-48, -70, 96, 96)


func test_still_or_missing_body_keeps_the_first_ground_frame() -> void:
	var bodies: Array[Rect2i] = [Rect2i(), Rect2i(-20, -60, 40, 60)]
	assert_eq(MatrixCrop.strip_rect(FIRST, bodies, false), FIRST)


func test_ground_frame_grows_for_body_travel_in_every_sample() -> void:
	var bodies: Array[Rect2i] = [Rect2i(-60, -40, 24, 50), Rect2i(72, -82, 30, 58), Rect2i()]
	assert_eq(MatrixCrop.strip_rect(FIRST, bodies, false), Rect2i(-60, -82, 162, 108))


func test_surviving_strip_caps_each_axis_and_keeps_the_first_ground_frame() -> void:
	var bodies: Array[Rect2i] = [Rect2i(200, -210, 90, 40)]
	assert_eq(MatrixCrop.strip_rect(FIRST, bodies, false), Rect2i(-48, -166, 192, 192))


func test_kill_strip_keeps_the_contact_and_distant_halves_without_a_cap() -> void:
	var bodies: Array[Rect2i] = [Rect2i(65, -220, 92, 110), Rect2i(218, -50, 78, 120)]
	assert_eq(MatrixCrop.strip_rect(FIRST, bodies, true), Rect2i(-48, -220, 344, 290))
