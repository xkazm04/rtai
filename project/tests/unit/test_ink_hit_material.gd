extends GutTest
## n34 chores C4: InkHit's reset, warm-up sprite and material parameters (the mutants the first
## pass left alive: `_rows.clear()`, the warm guard, the 4 px image, its alpha, the cells floor).


func before_each() -> void:
	InkHit.reset()


func after_each() -> void:
	InkHit.reset()


func _cells(m: ShaderMaterial) -> Vector2:
	var cells: Vector2 = m.get_shader_parameter("cells")
	return cells


func test_reset_forgets_the_loaded_table() -> void:
	assert_gt(InkHit.row_of(&"light").x, 0, "loads the shipped table")
	InkHit._rows[&"zz_probe"] = Vector2i(3, 9)
	assert_eq(InkHit.row_of(&"zz_probe"), Vector2i(3, 9))
	InkHit.reset()
	assert_eq(InkHit.row_of(&"zz_probe"), Vector2i.ZERO, "a reset re-reads the table")


func test_the_warm_runs_for_any_light_level_above_zero() -> void:
	@warning_ignore("return_value_discarded")
	InkHit.row_of(&"light")
	InkHit._rows[&"light"] = Vector2i(1, 5)
	var parent: Node2D = add_child_autofree(Node2D.new())
	InkHit.warm(parent)
	assert_eq(parent.get_child_count(), 1, "level 1 still warms")
	InkHit._rows[&"light"] = Vector2i(0, 5)
	var other: Node2D = add_child_autofree(Node2D.new())
	InkHit.warm(other)
	assert_eq(other.get_child_count(), 0, "level 0 is the feel off")


func test_the_warm_sprite_is_a_plain_four_px_square_at_one_percent() -> void:
	var parent: Node2D = add_child_autofree(Node2D.new())
	InkHit.warm(parent)
	var s: Sprite2D = parent.get_child(0) as Sprite2D
	assert_eq(s.texture.get_size(), Vector2(4.0, 4.0))
	assert_false((s.texture as ImageTexture).get_image().has_mipmaps(), "no mipmaps")
	assert_eq(s.modulate, Color(1.0, 1.0, 1.0, 0.01))
	assert_eq(s.material, InkHit.material(1), "wears the level-1 line material")


func test_the_cells_parameter_floors_each_grid_axis_at_one() -> void:
	var zero: ShaderMaterial = InkHit.material(2, Vector2i(0, 0))
	assert_eq(_cells(zero), Vector2(1.0, 1.0))
	assert_eq(_cells(InkHit.material(2, Vector2i(0, 3))), Vector2(1.0, 3.0))
	assert_eq(_cells(InkHit.material(2, Vector2i(5, 0))), Vector2(5.0, 1.0))
	assert_eq(_cells(InkHit.material(2, Vector2i(5, 8))), Vector2(5.0, 8.0))


func test_every_level_grid_and_lit_pair_has_its_own_material() -> void:
	var seen: Dictionary[int, bool] = {}
	var made: int = 0
	for lvl: int in range(0, InkHit.MAX_LEVEL + 1):
		for gx: int in range(1, 6):
			for gy: int in range(1, 9):
				for lit: bool in [false, true]:
					var m: ShaderMaterial = InkHit.material(lvl, Vector2i(gx, gy), lit)
					seen[m.get_instance_id()] = true
					made += 1
	assert_eq(seen.size(), made, "no two (level, grid, lit) share a material")
