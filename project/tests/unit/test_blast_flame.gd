extends GutTest


class Cells:
	extends WeaponFxColour
	var texture: Texture2D
	var transform: Transform2D

	func cell(tex: Texture2D, xf: Transform2D, _anchor: Vector2, _a: float) -> void:
		texture = tex
		transform = xf


func test_only_the_first_two_rocket_cells_use_the_fixed_core() -> void:
	assert_eq(WeaponFxArt.BLAST_FRAMES, PackedInt32Array([0, 2, 5, 15, 25]))
	for frame: int in 4:
		var shrunk: float = 3.5 * BlastRing.K
		assert_eq(WeaponFxArt.blast_radius(frame, 3.5, true), 1.2 if frame < 2 else shrunk)
		assert_eq(WeaponFxArt.blast_radius(frame, 12.0, false), 12.0)


func test_rocket_draws_each_new_cell_at_the_expected_diameter() -> void:
	var cells: Cells = Cells.new()
	var previous: WeaponFxColour = WeaponFxArt.colour
	var beads: bool = WeaponFxArt.blast_beads
	var debris: bool = WeaponFxDebris.enabled
	WeaponFxArt.colour = cells
	WeaponFxArt.blast_beads = true
	WeaponFxDebris.enabled = false
	var canvas: Node2D = autofree(Node2D.new())
	var blast: Vector3 = Vector3(2.0, 3.0, 3.5)
	var starts: Array[int] = [0, 2, 5, 15]
	for frame: int in starts.size():
		assert_true(WeaponFxArt.blast(canvas, blast, starts[frame]))
		var expected: Texture2D = WeaponFxWarm.frames_of(&"blast")[frame]
		assert_same(cells.texture, expected)
		var radius: float = cells.transform.x.length() * 480.0 / (2.0 * Ink.PX_PER_M)
		assert_almost_eq(radius, 1.2 if frame < 2 else 3.5 * BlastRing.K, 0.0001)
	assert_true(WeaponFxArt.blast(canvas, blast, 25))
	var scorch: Texture2D = WeaponFxWarm.frames_of(&"scorch")[0]
	assert_same(cells.texture, scorch)
	WeaponFxArt.colour = previous
	WeaponFxArt.blast_beads = beads
	WeaponFxDebris.enabled = debris


func test_rocket_moves_below_the_fighters_on_its_second_frame() -> void:
	var a: FightAreas = FightAreas.new()
	var b: Vector3 = Vector3(1.0, 2.0, 3.5)
	assert_false(RocketBlastView.behind(b, 1, a))
	assert_true(RocketBlastView.behind(b, 2, a))
	assert_false(RocketBlastView.behind(Vector3(1.0, 2.0, 12.0), 2, a))
	a.patches.append(Vector4(b.x, b.y, b.z, 1.0))
	assert_false(RocketBlastView.behind(b, 2, a))
	a.blasts.append(b)
	a.blast_ticks.append(0)
	var canvas: Node2D = add_child_autofree(Node2D.new())
	RocketBlastView.sync(canvas, a, 2)
	var layer: RocketBlastView = canvas.get_node(^"RocketBlasts") as RocketBlastView
	assert_lt(RigDepthSort.eff_z(layer), RenderLayers.z(&"actors"))


func test_burning_robot_draws_over_its_visible_card() -> void:
	var cast: ArenaRigs = autofree(ArenaRigs.new())
	cast.add_child(cast.rigs)
	cast.robots = ArenaRobotRigs.new()
	cast.add_child(cast.robots)
	var view: ShockArcsView = ShockArcsView.new()
	view.host = cast
	view.rigs = cast.rigs
	view.arena = CombatArena.new(CombatTuning.shipped(), Events, RngRegistry.new(2).stream(&"fx"))
	view.arena.areas = FightAreas.new()
	view.arena.tick = 42
	var h: Fighter = Fighter.make(Fighter.Kind.GUARD, 9013, Vector2.ZERO, 5.0)
	h.machine = true
	h.archetype = &"sentry_turret"
	view.arena.hostiles.append(h)
	var e: FighterFx = FighterFx.new()
	e.burn_ticks = 5
	view.arena.areas.fx[h.id] = e
	var rig: CutRig = CutRig.new()
	cast.robots.add_child(rig)
	cast.robots._by_id[h.id] = rig
	var card: Sprite2D = add_child_autofree(Sprite2D.new())
	card.texture = FoeTurretView.HEAD
	rig.set_meta(FoeTurretCardView.CARD, card)
	add_child_autofree(view)
	await wait_process_frames(2)
	assert_true(FightBurnArt.drawn_over(h.id, 42))
	e.burn_ticks = 0
	view.arena.tick += 2
	await wait_process_frames(2)
	assert_false(FightBurnArt.drawn_over(h.id, 44))
	@warning_ignore("return_value_discarded")
	FightBurnArt.over_ids.erase(h.id)


func test_the_rocket_ring_and_slabs_shrink_and_blast_ring_off_restores_them() -> void:
	assert_eq(BlastRing.k(true), BlastRing.K)
	assert_eq(BlastRing.k(false), 1.0, "a bottle or nuke keeps its splash")
	LaunchArgs.parse(["--blast-ring=off"])
	assert_eq(BlastRing.k(true), 1.0)
	assert_eq(WeaponFxArt.blast_radius(2, 3.5, true), 3.5)
	LaunchArgs.parse([])
