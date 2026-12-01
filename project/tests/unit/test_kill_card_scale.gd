extends GutTest
## n29 (cast NEED): a killed card foe keeps the size his living card draws (KillFallCells
## victim_scale); a street walker keeps his crowd build. The live scale is measured from
## StreetWalkerCards.place itself, so a merge that changes the card's scale source and leaves the
## seam stale fails here.

const SERGEANT: StringName = &"sergeant_mulroney"
const CAST_HUMANS: Array[StringName] = [
	SERGEANT, &"appliance_warden", &"contractor", &"rocket_trooper"
]
## StreetCrowdCards.body_scale(7) from the n29 code (1 + 0.16 * vary(7, 3)), pinned.
const WALKER_7: float = 1.066937056534676

var _mode: ViewMode


func before_each() -> void:
	_mode = ViewMode.shared()
	ViewMode.select("combo")


func after_each() -> void:
	ViewMode._shared = _mode
	LaunchArgs.parse()


## A near card foe of `archetype` on a pooled rig, posed one tick (FoeCastView's near path).
func _card_foe(archetype: StringName) -> CutRig:
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	var ctx: WorldContext = World.build_context(bus, data, 3)
	var host: ArenaRigs = autofree(ArenaRigs.new())
	add_child_autofree(host.rigs)
	host.rigs.setup(ctx)
	var arena: CombatArena = CombatArena.new(CombatTuning.shipped(), bus, ctx.rng.stream(&"combat"))
	arena.guard_map = GuardRouteMap.new(Rect2(-30, -30, 60, 60), [], null, 0.45)
	arena.squad_ai = ArenaSquad.new(arena.guard_map)
	var h: Fighter = arena.squad_ai.spawn_member(arena, Vector2.ZERO, archetype)
	@warning_ignore("return_value_discarded")
	arena.squad_ai.mind_for(h)
	var view: FoeCastView = FoeCastView.attach(host, arena)
	host._put(0, h, BodyPlan.Kind.COP)
	host.rigs.feed.looks[0] = RigVariant.SWAT
	view.feed(h, 0)
	host.react.apply(host.rigs)
	host.rigs.step_ticks(1)
	view._process(0.0)
	return host.rigs.rig_for(h.id)


func _ped(look: int, id: int) -> CutRig:
	var pool: RigPool = RigPool.new()
	add_child_autoqfree(pool)
	@warning_ignore("return_value_discarded")
	pool.prewarm(BodyPlan.Kind.PED, 1)
	var rig: CutRig = pool.acquire(BodyPlan.Kind.PED, RigVariant.crowd(look), Vector2.ZERO, 0.0)
	rig.actor_id = id
	rig.drive(SimClock.TICK_DT)
	return rig


## The build the living card draws: place's scale with the card pose over its scale without it
## (the pose-less branch is the crowd build), times that crowd build.
func _live_scale(rig: CutRig) -> float:
	var card: Sprite2D = rig.head_card
	StreetWalkerCards.place(rig, card)
	var with_pose: float = card.global_scale.x
	var pose: Variant = card.get_meta(CastCardPose.META)
	card.remove_meta(CastCardPose.META)
	StreetWalkerCards.place(rig, card)
	var bare: float = card.global_scale.x
	card.set_meta(CastCardPose.META, pose)
	StreetWalkerCards.place(rig, card)
	return StreetCrowdCards.body_scale_of(rig) * with_pose / bare


func _base_h() -> float:
	return StreetWalkerCards.HEIGHT_BY_ART.get(ViewMode.shared().art, StreetWalkerCards.HEIGHT_M)


func test_a_card_victim_falls_at_his_live_card_scale() -> void:
	for archetype: StringName in [SERGEANT, &"appliance_warden", &"contractor"]:
		var rig: CutRig = _card_foe(archetype)
		assert_not_null(CastCardPose.of(rig), str(archetype))
		var live: float = _live_scale(rig)
		assert_almost_eq(KillFallCells.victim_scale(rig), live, 1e-5, str(archetype))
		assert_almost_eq(KillFallCells.height_px(rig, 64.0), _base_h() * 64.0 * live, 1e-3)
		var body: Node2D = autofree(Node2D.new())
		var extra: KillTrackRows.Extra = KillTrackRows.of(&"molotov_torch")
		var cells: Sprite2D = KillFallCells.attach(rig, body, Vector2.RIGHT, extra)
		assert_not_null(cells, str(archetype))
		if cells != null:
			var want: float = _base_h() * CharacterRigs.PX_PER_M * live / StreetWalkerFall.STILL_PX
			assert_almost_eq(cells.scale.x, want, 1e-5, str(archetype))


func test_a_sized_card_is_not_drawn_at_the_crowd_build() -> void:
	var rig: CutRig = _card_foe(SERGEANT)
	var sheets: CastCards.Sheets = CastCardPose.of(rig).sheets
	assert_ne(sheets.body_scale, 1.0, "Mulroney's row carries his own body_scale")
	var crowd: float = StreetCrowdCards.body_scale(rig.actor_id)
	assert_true(absf(KillFallCells.victim_scale(rig) - crowd) > 0.01)


func test_each_sword_half_contains_ink_from_the_victims_equipped_cell() -> void:
	var table: SignatureKillTable = SignatureKillTable.load_table()
	for pitch: String in ["tilt70", "tilt"]:
		ViewMode.select(pitch)
		for kind: StringName in [SERGEANT, &"appliance_warden"]:
			var rig: CutRig = _card_foe(kind)
			for weapon: StringName in [&"katana", &"plasma_sword"]:
				var row: SignatureKill = table.for_human(weapon, kind)
				# The throw alternates these two diagonals on successive kills.
				var angle: float = row.cut_deg if weapon == &"katana" else -row.cut_deg
				var parts: Array[Node2D] = KillSplitFx.cut(
					rig, Vector2.RIGHT.rotated(deg_to_rad(angle)), SimConst.PX_PER_M, row
				)
				for half: int in [SignatureKill.HALF_A, SignatureKill.HALF_B]:
					var mask: Sprite2D = parts[half].get_child(0) as Sprite2D
					var share: float = _visible_share(mask, rig.head_card)
					assert_between(
						share, 0.2, 0.8, "%s %s %s half %d" % [kind, weapon, pitch, half]
					)
					parts[half].free()


## Sample the alpha of the actual copied frame against its clip rectangle in mask space.
func _visible_share(mask: Sprite2D, source: Sprite2D) -> float:
	for node: Node in mask.find_children("*", "Sprite2D", true, false):
		var copy: Sprite2D = node as Sprite2D
		if copy.texture != source.texture or copy.frame != source.frame:
			continue
		var image: Image = copy.texture.get_image()
		if image.is_compressed():
			assert_eq(image.decompress(), OK)
		var rect: Rect2 = copy.get_rect()
		var origin: Vector2i = copy.frame_coords * Vector2i(rect.size)
		var to_mask: Transform2D = (copy.get_parent() as Node2D).transform * copy.transform
		var total: int = 0
		var kept: int = 0
		for y: int in range(0, int(rect.size.y), 4):
			for x: int in range(0, int(rect.size.x), 4):
				if image.get_pixelv(origin + Vector2i(x, y)).a < 0.5:
					continue
				total += 1
				var pixel: Vector2 = Vector2(x + 0.5, y + 0.5)
				if copy.flip_h:
					pixel.x = rect.size.x - pixel.x
				kept += int(mask.get_rect().has_point(to_mask * (rect.position + pixel)))
		return float(kept) / maxi(1, total)
	return 0.0


func test_a_street_walker_keeps_his_crowd_build() -> void:
	var rig: CutRig = _ped(2, 7)
	assert_true(StreetWalkerCards.hides_parts(rig))
	assert_null(CastCardPose.of(rig))
	assert_almost_eq(KillFallCells.victim_scale(rig), WALKER_7, 1e-9)
	assert_almost_eq(KillFallCells.height_px(rig, 64.0), _base_h() * 64.0 * WALKER_7, 1e-6)


func test_the_same_id_draws_the_same_size() -> void:
	assert_eq(KillFallCells.victim_scale(_ped(2, 12)), KillFallCells.victim_scale(_ped(4, 12)))
	var a: CutRig = _card_foe(SERGEANT)
	var b: CutRig = _card_foe(SERGEANT)
	assert_eq(a.actor_id, b.actor_id)
	assert_eq(KillFallCells.victim_scale(a), KillFallCells.victim_scale(b))
	assert_ne(KillFallCells.victim_scale(_ped(2, 7)), KillFallCells.victim_scale(_ped(2, 12)))


func test_a_street_cop_dies_at_his_cop_build() -> void:
	var pool: RigPool = RigPool.new()
	add_child_autoqfree(pool)
	@warning_ignore("return_value_discarded")
	pool.prewarm(BodyPlan.Kind.COP, 1)
	var rig: CutRig = pool.acquire(BodyPlan.Kind.COP, RigVariant.crowd(5), Vector2.ZERO, 0.0)
	assert_eq(rig.plan.art_dir, "cop")
	assert_null(CastCardPose.of(rig))
	var differs: int = 0
	for id: int in [7, 12, 19]:
		rig.actor_id = id
		var want: float = StreetCrowdCards.body_scale_of(rig)
		assert_almost_eq(KillFallCells.victim_scale(rig), want, 1e-9, str(id))
		assert_true(absf(want - 1.0) <= StreetCrowdCards.COP_SCALE_VAR + 1e-9)
		differs += int(absf(want - StreetCrowdCards.body_scale(id)) > 1e-6)
	assert_gt(differs, 0, "the cop build is not the crowd build")


func test_a_cast_explosion_throws_six_pieces_from_its_own_grid(
	kind: StringName = use_parameters(CAST_HUMANS)
) -> void:
	var rig: CutRig = _card_foe(kind)
	var groups: Array[Node2D] = GibCut.cut(rig)
	for group: Node2D in groups:
		autofree(group)
	for k: int in 6:
		var piece: Sprite2D = groups[k].get_child(0) as Sprite2D
		assert_eq(piece.texture.resource_path.get_file(), str(kind) + "_gib.png")
		assert_eq(piece.region_rect, Rect2(96 * k, 0, 96, 96))


func test_the_control_uses_the_pool_look_except_for_the_warden() -> void:
	LaunchArgs.parse(["--own-pieces=off"])
	assert_eq(GibCardPieces.row_of(_card_foe(&"appliance_warden")), "appliance_warden")
	for rig: CutRig in [_card_foe(SERGEANT), _ped(2, 7)]:
		assert_eq(GibCardPieces.row_of(rig), StreetWalkerCards.row_of(rig))


func test_a_burning_cast_keeps_its_card_and_falls_in_its_own_clothes(
	kind: StringName = use_parameters(CAST_HUMANS)
) -> void:
	var file: String = (
		"contractor_cast_fall.png" if kind == &"contractor" else str(kind) + "_fall.png"
	)
	for pitch: String in ["p55", "p70"]:
		ViewMode.shared().art = pitch
		var rig: CutRig = _card_foe(kind)
		var groups: Array[Node2D] = GibCut.cut(rig, true)
		for group: Node2D in groups:
			autofree(group)
		var body: Node2D = groups[SignatureKill.BODY]
		var ember_box: Rect2 = KillFigure.box(body, 8.0)
		KillCharCells.tag(body, rig)
		assert_eq(KillFigure.cached(body, 8.0), ember_box)
		var standing: Sprite2D = KillCharCells.swap(body)
		assert_not_null(standing)
		if standing == null:
			return
		assert_eq(standing.texture, rig.head_card.texture)
		assert_eq(standing.self_modulate, Color(0.58, 0.53, 0.47))
		var fall: Sprite2D = KillFallCells.of(body)
		assert_not_null(fall)
		if fall == null:
			return
		assert_false(KillCharCells.collapse(body, 0.0))
		assert_true(standing.visible and not fall.visible)
		assert_false(KillCharCells.collapse(body, 1.0), "the char effect fades him to ash")
		assert_true(fall.visible and not standing.visible)
		assert_true(fall.self_modulate.is_equal_approx(Color(0.28, 0.25, 0.22)))
		assert_true(fall.texture.resource_path.ends_with(pitch + "/" + file))
		assert_eq(fall.frame_coords.y, fall.vframes - 1)


func test_a_warden_keeps_his_standing_card_when_collapse_is_disabled() -> void:
	var rig: CutRig = _card_foe(&"appliance_warden")
	var groups: Array[Node2D] = GibCut.cut(rig, true)
	for group: Node2D in groups:
		autofree(group)
	var body: Node2D = groups[SignatureKill.BODY]
	var previous: int = KillCharCells._no_collapse
	KillCharCells._no_collapse = 1
	KillCharCells.tag(body, rig)
	var card: Sprite2D = KillCharCells.swap(body)
	var collapsed: bool = KillCharCells.collapse(body, 1.0)
	KillCharCells._no_collapse = previous
	assert_not_null(card)
	assert_null(KillFallCells.of(body))
	assert_false(collapsed)
	if card != null:
		assert_true(card.visible)
		assert_eq(card.texture, rig.head_card.texture)
