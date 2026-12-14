extends GutTest
## n40 souls: the deploy body's rigs are built once and kept (GhostRigCache); showing a soul
## shows its holder alone and pauses the others.


func test_a_kept_rig_is_shown_alone_and_the_others_pause() -> void:
	var mount: Node2D = autofree(Node2D.new())
	var cache: GhostRigCache = GhostRigCache.new()
	var forms: Array[StringName] = [&"tonnage", &"dent"]
	var bodies: Array[Node2D] = []
	for form: StringName in forms:
		var body: Node2D = Node2D.new()
		cache.holder(mount, form).add_child(body)
		cache.keep(form, body)
		bodies.append(body)
	assert_true(cache.has(&"tonnage"))
	assert_false(cache.has(&"kerf"), "never built")
	assert_eq(mount.get_child_count(), 2, "one holder per soul, nothing freed")
	assert_eq(cache.show(&"tonnage"), bodies[0])
	var tonnage: Node2D = mount.get_child(0)
	var dent: Node2D = mount.get_child(1)
	assert_true(tonnage.visible)
	assert_false(dent.visible)
	assert_eq(dent.process_mode, Node.PROCESS_MODE_DISABLED)
	assert_eq(cache.show(&"dent"), bodies[1], "shown again without a rebuild")
	assert_false(tonnage.visible)
	assert_true(dent.visible)


func test_the_warm_up_covers_every_soul_with_a_form_row() -> void:
	var ghosts: GhostPilot = GhostPilot.shipped()
	var all: Array[StringName] = GhostDeployWarm.forms(ghosts.forms)
	for id: StringName in [&"tonnage", &"dent", &"kerf", &"ohm"]:
		assert_has(all, id)
