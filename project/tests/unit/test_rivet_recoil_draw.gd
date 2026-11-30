extends GutTest
## n34 recoil R1: a round bends Rivet's drawn arm and gun (RivetRecoilDraw): the muzzle lifts and
## folds back, harder for a heavier gun, the boots stay, and it is back to rest on the fire cell's
## last tick with no pop (envelope); at rest, off, mid-strike or tinted the card keeps its material.

const STRIP: String = "res://features/characters/art/view/p70/rivet_eq_pistol.png"

var _was_enabled: bool


func before_each() -> void:
	_was_enabled = RivetRecoilDraw.enabled


func after_each() -> void:
	RivetRecoilDraw.enabled = _was_enabled


func _rig(weapon: StringName) -> CutRig:
	var rig: CutRig = autofree(CutRig.new())
	rig.gun_out = true
	rig.set_meta(RivetFrames.WEAPON, String(weapon))
	return rig


func _card(frame: int, flip: bool = false) -> Sprite2D:
	var card: Sprite2D = add_child_autofree(Sprite2D.new())
	card.texture = load(STRIP) as Texture2D
	card.hframes = RivetFrames.EQ_CELLS
	card.centered = false
	card.frame = frame
	card.flip_h = flip
	var w: float = card.texture.get_width() / float(card.hframes)
	card.offset = Vector2(-w * 0.5, RivetStrips.foot_px(STRIP) - card.texture.get_height())
	card.set_meta(RivetFrames.ON, STRIP)
	return card


func _shot(rig: CutRig) -> void:
	rig.clips.shoot(1.0)
	rig.clips.sample(rig, SimClock.TICK_DT)


func test_the_envelope_rises_on_the_round_and_rests_on_the_fire_cells_last_tick() -> void:
	for gun: StringName in [&"pistol", &"hand_cannon", &"machine_pistol", &"gatling"]:
		assert_eq(RivetRecoilDraw.envelope(gun, INF), 0.0, "no round up: %s" % gun)
		assert_almost_eq(RivetRecoilDraw.envelope(gun, 0.0), 0.5, 1e-4, "half on the round")
		assert_gt(RivetRecoilDraw.envelope(gun, 1.0), 0.65, "about full a tick on: %s" % gun)
		assert_eq(RivetRecoilDraw.envelope(gun, RivetRecoilDraw.REST_TICK), 0.0, "rest %s" % gun)
		var last: float = RivetRecoilDraw.envelope(gun, 1.0)
		for t: int in range(2, int(RivetRecoilDraw.REST_TICK) + 1):
			var now: float = RivetRecoilDraw.envelope(gun, t)
			assert_true(now <= last + 1e-5, "never grows back: %s at %d" % [gun, t])
			assert_lt(last - now, 0.4, "no pop: %s at %d" % [gun, t])
			last = now
	assert_eq(RivetRecoilDraw.envelope(&"flamethrower", 1.0), 0.0, "the flamer's jet does not kick")
	assert_eq(RivetRecoilDraw.REST_TICK, RivetFrames.FIRE_TICKS - 1.0, "the fire cell's last tick")


func test_the_muzzle_lifts_and_folds_back_and_the_boots_stay() -> void:
	for flip: bool in [false, true]:
		var rig: CutRig = _rig(&"pistol")
		_shot(rig)
		rig.clips.sample(rig, SimClock.TICK_DT)
		var card: Sprite2D = _card(RivetFrames.Eq.FIRE_SIDE, flip)
		var w: RivetRecoilDraw.Warp = RivetRecoilDraw.warp_of(rig, card)
		assert_not_null(w, "a fire cell with a muzzle warps")
		var push: Vector2 = w.moved(w.muzzle)
		assert_lt(push.y, -4.0, "the muzzle rises")
		assert_lt(push.x, -2.0, "and folds back toward him (unmirrored cell)")
		assert_almost_eq(w.moved(w.pivot).length(), 0.0, 1e-3, "the shoulder stays")
		var boot: Vector2 = Vector2(w.cell_px.z * 0.5, -card.offset.y)
		for side: float in [-25.0, 0.0, 25.0]:
			assert_almost_eq(w.moved(boot + Vector2(side, 0.0)).length(), 0.0, 1e-3, "boots")


func test_a_heavier_gun_bends_harder() -> void:
	var push: Dictionary[StringName, float] = {}
	for gun: StringName in [&"pistol", &"hand_cannon", &"machine_pistol"]:
		var rig: CutRig = _rig(gun)
		_shot(rig)
		rig.clips.sample(rig, SimClock.TICK_DT)
		var w: RivetRecoilDraw.Warp = RivetRecoilDraw.warp_of(rig, _card(RivetFrames.Eq.FIRE_SIDE))
		push[gun] = w.moved(w.muzzle).length()
	assert_gt(push[&"hand_cannon"], push[&"pistol"] * 1.3, "the hand cannon over the pistol")
	assert_lt(push[&"machine_pistol"], push[&"pistol"] * 0.8, "the machine pistol is a twitch")
	assert_eq(RivetRecoilDraw.draw_of(&"ray_gun"), RivetRecoilDraw.DRAW[&"ray_gun"], "pinned")
	assert_eq(
		RivetRecoilDraw.draw_of(&"zap"), RivetRecoilDraw.DRAW_DEFAULT, "a gun the table lacks"
	)


func test_no_warp_at_rest_off_mid_strike_or_on_a_cell_without_a_muzzle() -> void:
	var rig: CutRig = _rig(&"pistol")
	var card: Sprite2D = _card(RivetFrames.Eq.FIRE_SIDE)
	assert_null(RivetRecoilDraw.warp_of(rig, card), "no round")
	_shot(rig)
	assert_null(RivetRecoilDraw.warp_of(rig, _card(RivetFrames.Eq.REST)), "no muzzle on the cell")
	RivetRecoilDraw.enabled = false
	assert_null(RivetRecoilDraw.warp_of(rig, card), "--gun-recoil-draw=off")
	RivetRecoilDraw.enabled = true
	assert_not_null(RivetRecoilDraw.warp_of(rig, card), "on")
	rig.clips.strike_t = 0.0
	assert_null(RivetRecoilDraw.warp_of(rig, card), "a strike plays")


func test_apply_lends_the_card_its_material_and_gives_it_back() -> void:
	var rig: CutRig = _rig(&"hand_cannon")
	var card: Sprite2D = _card(RivetFrames.Eq.FIRE_SIDE)
	_shot(rig)
	RivetRecoilDraw.apply(rig, card)
	assert_true(card.material is ShaderMaterial, "warped through the round")
	assert_ne(RivetRecoilDraw.muzzle_push(card), Vector2.ZERO, "the published muzzle rides it")
	for t: int in 12:
		rig.clips.sample(rig, SimClock.TICK_DT)
		RivetRecoilDraw.apply(rig, card)
	assert_null(card.material, "its own (raw) material at rest")
	assert_eq(RivetRecoilDraw.muzzle_push(card), Vector2.ZERO, "the muzzle back on the drawing")


func test_guard_uses_its_own_sheet_on_a_shot_and_still_inherits_the_hit_flash() -> void:
	var rig: CutRig = _rig(&"pistol")
	var card: Sprite2D = _card(RivetFrames.Eq.FIRE_SIDE)
	_shot(rig)
	RivetRecoilDraw.apply(rig, card)
	var recoil: Material = card.material
	PlayerGuardPose.apply(card, "p70", PlayerGuardPose.Phase.LOW, 0)
	var guard: Sprite2D = card.get_node(PlayerGuardPose.CHILD)
	assert_eq(card.self_modulate.a, 0.0, "the guard is the only visible body")
	assert_true(guard.visible)
	assert_eq(guard.self_modulate.a, 1.0)
	assert_not_null(recoil)
	assert_false(guard.use_parent_material, "the gun's cell rect would clip the guard sheet")
	assert_null(guard.material)
	card.material = InkHit.flash_material()
	PlayerGuardPose.apply(card, "p70", PlayerGuardPose.Phase.HELD, 0)
	assert_true(guard.use_parent_material, "the raised guard still flashes")
	card.material = recoil
	PlayerGuardPose.apply(card, "p70", PlayerGuardPose.Phase.MID, 0)
	assert_false(guard.use_parent_material, "lowering the same guard during recoil")
	PlayerGuardPose.apply(card, "p70", PlayerGuardPose.Phase.REST, 0)
	assert_false(guard.visible)
	assert_eq(card.self_modulate.a, 1.0)
	assert_eq(card.material, recoil, "the revealed weapon still recoils")


func test_the_camera_cell_keeps_its_boots() -> void:
	var rig: CutRig = _rig(&"hand_cannon")
	_shot(rig)
	rig.clips.sample(rig, SimClock.TICK_DT)
	var card: Sprite2D = _card(RivetFrames.Eq.FIRE_CAM)
	var w: RivetRecoilDraw.Warp = RivetRecoilDraw.warp_of(rig, card)
	assert_not_null(w, "the camera fire cell warps")
	assert_lt(w.moved(w.muzzle).y, -2.0, "its gun folds up toward him")
	assert_almost_eq(w.moved(Vector2(w.feet.x, w.feet.y)).length(), 0.0, 1e-3, "left boot")
	assert_almost_eq(w.moved(Vector2(w.feet.z, w.feet.w)).length(), 0.0, 1e-3, "right boot")


func test_drawn_recoil_ships_enabled_and_obeys_both_launch_overrides() -> void:
	assert_true(RivetRecoilDraw.enabled, "shipped default")
	var was_read: bool = CastFlags._read
	for value: String in ["off", "on"]:
		CastFlags._read = false
		CastFlags.apply(PackedStringArray(["--gun-recoil-draw=" + value]))
		assert_eq(RivetRecoilDraw.enabled, value == "on", value)
	CastFlags._read = was_read
