extends GutTest
## n45: a car's tail lamps lie on the lenses its card shows (VehicleTails), in every view where the
## tail can be seen, and nowhere on the car where it is turned away.

const ART: String = "res://features/vehicles/art/%s/traffic_cards.png"
const AWAY: Array[int] = [0, 1, 5, 6]


func after_each() -> void:
	ViewMode.select("top")


func test_every_lamp_lies_on_an_amber_lens_of_the_drawing() -> void:
	for key: String in ["p55", "p70"]:
		var art: Image = Image.load_from_file(ProjectSettings.globalize_path(ART % key))
		var cols: int = floori(art.get_width() / float(VehicleViews.CELL_PX))
		for row: int in VehicleCards.ROWS:
			for col: int in cols:
				var tail: Array[PackedVector2Array] = VehicleTails.tail_of(key, row, col)
				assert_false(tail.is_empty(), "measured")
				assert_true(not AWAY.has(col) or tail.size() == 1, "turned away: no lens")
				assert_true(not [4, 8].has(col) or tail.size() == 3, "both lamps from behind")
				for lens: PackedVector2Array in tail.slice(1):
					var mid: Vector2 = (lens[0] + lens[2]) * 0.5
					var cell: Vector2 = Vector2(col + 0.5, row + 0.5) * VehicleViews.CELL_PX
					var c: Color = _mean(art, Vector2i(cell + mid))
					var amber: bool = c.a > 0.9 and c.r > c.g and c.g > c.b * 1.5
					assert_true(amber, "%s car %d view %d: %s" % [key, row, col, c])


## The mean colour of the 5 x 5 px round `at`.
func _mean(art: Image, at: Vector2i) -> Color:
	var sum: Color = Color(0, 0, 0, 0)
	for i: int in 25:
		sum += art.get_pixel(at.x + i % 5 - 2, at.y + floori(i / 5.0) - 2) / 25.0
	return sum


func test_the_place_goes_through_the_cards_own_transform() -> void:
	ViewMode.select("tilt70")
	var pos: Vector2 = Vector2(12.0, 7.0)
	for deg: float in [0.0, 30.0, 45.0, 90.0, 135.0, 180.0, -45.0, -90.0, -135.0]:
		var pick: Vector3 = VehicleViews.view_of(deg, true)
		var xf: Transform2D = VehicleTails.card_px(pos, deg, pick)
		assert_almost_eq(xf.origin, pos * SimConst.PX_PER_M, Vector2.ONE * 0.01)
		var nose: Vector2 = Vector2.from_angle(deg_to_rad(VehicleViews.nose_deg(int(pick.x))))
		var drawn: Vector2 = xf.basis_xform(nose)
		drawn.y *= ViewMode.shared().ground_k()
		var want: Vector2 = Vector2.from_angle(deg_to_rad(deg))
		assert_almost_eq(drawn.normalized(), want, Vector2.ONE * 0.01, "%d degrees" % deg)
