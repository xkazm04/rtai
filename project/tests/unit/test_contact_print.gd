extends GutTest
## ContactPrint is eight draw_colored_polygon calls in one: byte for byte the same points,
## the same triangles in the same order and the same inks.


func test_points_triangles_and_inks_are_those_of_the_eight_polygons() -> void:
	for r: float in [0.7, 3.3, 11.0, 15.872, 23.456789, 61.0]:
		var points: PackedVector2Array = PackedVector2Array()
		var cuts: PackedInt32Array = PackedInt32Array()
		var tints: PackedColorArray = PackedColorArray()
		for ring: Vector2 in RigCastShadows.CONTACT_RINGS:
			var one: PackedVector2Array = RigCastShadows.contact_ellipse(Vector2.ZERO, r * ring.x)
			for i: int in Geometry2D.triangulate_polygon(one):
				assert_true(cuts.append(points.size() + i) == false)
			points.append_array(one)
			for i: int in one.size():
				assert_true(tints.append(Color(RigCastShadows.SHADOW, ring.y * 0.6)) == false)
		assert_eq(ContactPrint.rings(r), points, "points at %s" % r)
		assert_eq(ContactPrint.cuts(), cuts, "triangles at %s" % r)
		assert_eq(ContactPrint.inks(0.6), tints, "inks")


func test_a_kept_radius_is_the_radius_asked_for() -> void:
	for i: int in ContactPrint.KEEP * 2:
		var r: float = 5.0 + i * 0.37
		var want: float = r * RigCastShadows.CONTACT_RINGS[0].x
		assert_almost_eq(ContactPrint.rings(r)[0].x, want, 0.0001)
