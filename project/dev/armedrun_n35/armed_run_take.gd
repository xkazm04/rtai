extends "res://dev/fight_n33/gauntlet_take.gd"
## tools/armedrun_n35/take.mjs films the gauntlet with circle input. GTAI_ARMED_PERIOD sets the
## turn in ticks. Count fast frames on each drawing, glide on standing cells, drawing swaps and
## the screen error from the visible muzzle to the published shot origin.

const WALK_MPS: float = RivetFrames.WALK_SPEED
## He spawns on the kerb under the north wall: the first ticks take him down into the road.
const LEAD: int = 30

var _n: Dictionary[String, int] = {}
var _glide_px: float = 0.0
var _kind: String = ""
var _was_at: Vector2 = Vector2.INF
var _err_max: Dictionary[String, float] = {}
var _err_sum: float = 0.0
var _err_n: int = 0
var _rounds: int = 0
var _was_up: bool = false
var _held: RivetHeldView


func _ready() -> void:
	super()
	if _entry.session != null and _entry.cast != null:
		if OS.get_environment("GTAI_ARMED_BOSS_PITCH") == "1":
			ViewMode.select("combo")
			var combo: ViewPitch = ViewPitch.of("combo")
			ViewMode.shared().set_pitch(combo.boss_pitch)
			ViewMode.shared().art = combo.boss_art
		for node: Node in _entry.cast.rigs.get_parent().get_children():
			if node is RivetHeldView:
				_held = node
		_entry.session.world.loop().set_input(CircleFire.new(_entry))
		@warning_ignore("return_value_discarded")
		RenderingServer.frame_post_draw.connect(_post_draw)


func _rig() -> CutRig:
	if _entry.session == null or _entry.cast == null:
		return null
	return _entry.cast.rigs.rig_for(_entry.session.stage.arena.rivet.id)


func _process(_delta: float) -> void:
	super(0.0)
	var rig: CutRig = _rig()
	if rig == null or rig.head_card == null or not _holds(rig):
		_was_at = Vector2.INF
		return
	var up: bool = _shot_up(rig)
	_rounds += 1 if up and not _was_up else 0
	_was_up = up
	var at: Vector2 = rig.global_position
	var step: float = 0.0 if _was_at == Vector2.INF else at.distance_to(_was_at)
	_was_at = at
	if rig.speed_now <= WALK_MPS * CharacterRigs.PX_PER_M:
		_kind = ""
		_bump("slow")
		return
	var card: Sprite2D = rig.head_card
	var kind: String = "grid"
	if not RivetWalk.is_grid(card):
		var fire: bool = card.frame in [RivetFrames.Eq.FIRE_SIDE, RivetFrames.Eq.FIRE_CAM]
		kind = "fire" if fire or card.hframes == RivetStrips.DIAG_CELLS else "strip"
		_glide_px += step
	if _kind != "" and _kind != kind:
		_bump("swaps")
	_kind = kind
	_bump(kind)
	_bump("fast")


## After the frame is drawn: the muzzle the flash and the round used vs the drawn cell's own.
func _post_draw() -> void:
	var rig: CutRig = _rig()
	if rig == null or rig.head_card == null or not _holds(rig) or not _shot_up(rig):
		return
	if rig.speed_now <= WALK_MPS * CharacterRigs.PX_PER_M:
		return
	var card: Sprite2D = rig.head_card
	var drawn: String = "grid" if RivetWalk.is_grid(card) else "strip"
	var key: String = "o%d_%s" % [RivetFrames.oct_of(rig), drawn]
	var want: Vector2 = _drawn_muzzle(card)
	if want.x == INF:
		_bump("shot_nopoint_" + key)
		return
	if not HeldMuzzle.fresh():
		_bump("shot_unpublished_" + key)
		return
	var got: Vector2 = HeldMuzzle.at_m(card, Vector2.ZERO) * Ink.PX_PER_M
	var err: float = card.get_global_transform_with_canvas().basis_xform(got - want).length()
	_err_max[key] = maxf(float(_err_max.get(key, 0.0)), err)
	_err_sum += err
	_err_n += 1
	_bump("shot_" + key)


## The measured muzzle of the drawn cell in the card's local space, INF when it has none.
func _drawn_muzzle(card: Sprite2D) -> Vector2:
	if RivetWalk.is_grid(card) and not RivetWalk.is_armed(card):
		var part: Sprite2D = _held._sprite if _held != null else null
		if part == null or not part.is_visible_in_tree():
			return Vector2.INF
		_bump("held_" + ViewMode.shared().art)
		var tip: Vector2 = HeldPitchArt.muzzle_local(part, _held.art.muzzle_px(_held._shown))
		return card.to_local(part.to_global(tip))
	var on: String = str(card.get_meta(RivetFrames.ON, ""))
	var p: Vector2 = RivetMuzzle.point(on, card.frame) * RivetRes.of(on)
	if RivetWalk.is_grid(card):
		p = RivetArmedRun.point(on, card.frame)
	if p.x < 0.0:
		return Vector2.INF
	var w: float = card.texture.get_width() / float(card.hframes)
	p += RivetRecoilDraw.muzzle_push(card)
	return card.offset + Vector2(w - p.x if card.flip_h else p.x, p.y)


## The granted gun is out (a pick card's weapon later in the run is not counted).
func _holds(rig: CutRig) -> bool:
	var w: StringName = RivetFrames.weapon_of(rig)
	return w != &"" and String(w) == OS.get_environment("GTAI_TAKE_GUN")


## A round is up: the published shot (RivetFrames.FIRE) or the rig's recoil past the fire latch.
func _shot_up(rig: CutRig) -> bool:
	var kick: bool = absf(rig.clips.recoil) > RivetFrames.FIRE_RECOIL
	return rig.get_meta(RivetFrames.FIRE, false) == true or kick


func _bump(key: String) -> void:
	_n[key] = _n.get(key, 0) + 1


func _exit_tree() -> void:
	var mean: float = _err_sum / maxf(_err_n, 1)
	var glide: float = _glide_px / maxf(_rounds, 1)
	var counts: String = JSON.stringify(_n, "", true)
	var errors: String = JSON.stringify(_err_max, "", true)
	var fmt: String = "armedrun %s glide_px %.0f shots %d glide_per_shot %.1f err_mean %.2f err_max %s"
	Log.info("census", fmt % [counts, _glide_px, _rounds, glide, mean, errors])


class CircleFire:
	extends InputSource

	var entry: Entry
	var granted: bool = false
	var gun: StringName
	var period: int
	var tap: int
	var out: bool
	var sprint: bool
	var switch_mask: int = 0

	func _init(game: Entry) -> void:
		entry = game
		gun = StringName(OS.get_environment("GTAI_TAKE_GUN"))
		period = maxi(OS.get_environment("GTAI_ARMED_PERIOD").to_int(), 0)
		period = period if period > 0 else 200
		tap = maxi(OS.get_environment("GTAI_ARMED_TAP").to_int(), 0)
		tap = tap if tap > 0 else 12
		out = OS.get_environment("GTAI_ARMED_AIM") == "out"
		sprint = OS.get_environment("GTAI_ARMED_WALK") != "1"
		var switches: Array[StringName] = RivetCarry.SLOT_ACTIONS.duplicate()
		switches.append_array([&"weapon_next", &"weapon_prev"])
		for action: StringName in switches:
			switch_mask |= 1 << game.session.actions.bit(action)

	func sample(tick: int) -> TickInput:
		var actions: PlayerActions = entry.session.actions
		if tick >= 2 and not granted and gun != &"":
			granted = entry.session.bonuses.apply({"kind": "weapon", "ref": gun})
		var a: float = TAU * float(tick % period) / float(period)
		var move: Vector2 = Vector2.from_angle(a) if tick >= LEAD else Vector2.DOWN
		var aim: Vector2 = move.orthogonal() * -1.0 if out else move
		var buttons: int = PlayerCommand.pack_aim(aim, actions, 6.0)
		if sprint:
			buttons |= 1 << actions.bit(&"sprint")
		if tick > 30 and tick % tap == 0:
			buttons |= 1 << actions.bit(&"fire")
		buttons &= ~switch_mask
		return TickInput.new(
			buttons, roundi(move.x * TickInput.AXIS_MAX), roundi(move.y * TickInput.AXIS_MAX)
		)
