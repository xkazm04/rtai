extends GutTest
## n40 impact: the hit and death shaders are drawn once, near invisible, at a fight's attach, then
## the warm frees itself; nothing with the pass off.


func after_each() -> void:
	ImpactN40.mode = &""


func test_the_pass_off_adds_nothing() -> void:
	ImpactN40.mode = &"off"
	var host: Node = Node.new()
	add_child_autofree(host)
	assert_null(ShaderWarm.attach(host))
	assert_eq(host.get_child_count(), 0)


func test_headless_adds_nothing_even_with_the_pass_on() -> void:
	ImpactN40.mode = &"on"
	var host: Node = Node.new()
	add_child_autofree(host)
	if DisplayServer.get_name() != "headless":
		pass_test("a windowed run: the warm is filmed, not unit-tested")
		return
	assert_null(ShaderWarm.attach(host), "nothing draws headless")


func test_one_square_per_shader_and_a_clip_pass() -> void:
	var host: Node = Node.new()
	add_child_autofree(host)
	var w: ShaderWarm = ShaderWarm.build(host, PackedStringArray(["", ""]))
	assert_eq(w.get_child_count(), 3, "two squares and the clip pass")
	for path: String in ShaderWarm.SHADERS:
		assert_true(ResourceLoader.exists(path), path)
	var clip: Sprite2D = w.get_child(2) as Sprite2D
	assert_eq(clip.clip_children, CanvasItem.CLIP_CHILDREN_ONLY)


func test_the_squares_are_all_but_invisible() -> void:
	var host: Node = Node.new()
	add_child_autofree(host)
	var w: ShaderWarm = ShaderWarm.build(host, PackedStringArray([""]))
	for c: Node in w.get_children():
		assert_lt((c as Sprite2D).self_modulate.a, 0.02)
	assert_lt(w.layer, 0, "under the game's layers")


func test_it_frees_itself_after_its_frames() -> void:
	var host: Node = Node.new()
	add_child_autofree(host)
	var w: ShaderWarm = ShaderWarm.build(host, PackedStringArray())
	for _i: int in ShaderWarm.FRAMES:
		w._process(0.0)
	assert_true(w.is_queued_for_deletion())
