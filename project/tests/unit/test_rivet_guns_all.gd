extends GutTest
## n45 guns-all: with every weapon a fight hands out the planted boot of a sideways walk stays on
## its spot, and a blow that goes from standing to running legs does not throw him.

const WALKS: Dictionary[String, Array] = {
	"tilt": [&"gatling", &"katana", &"plasma_rifle"],
	"tilt70":
	[
		&"assault-rifle",
		&"chainsaw",
		&"electro_baton",
		&"flamethrower",
		&"gatling",
		&"hand_cannon",
		&"katana",
		&"plasma_rifle",
		&"plasma_sword",
		&"rocket_launcher",
	],
}
const CM: float = CharacterRigs.PX_PER_M * 0.01
## At this pace (1.8 m/s) the short steps meet the gait's cap of two strides a second: held here.
const STILL_CM: float = 4.0
const SHORT: Dictionary[String, float] = {
	"tilt gatling left": 9.0,
	"tilt gatling right": 9.0,
	"tilt plasma_rifle right": 6.5,
	"tilt70 plasma_rifle left": 9.5,
	"tilt70 rocket_launcher right": 12.5,
}

var _guard: TestStateGuard
var _saved: PackedStringArray
var _was: ViewMode


func before_all() -> void:
	_guard = TestStateGuard.snapshot(get_tree())


func after_all() -> void:
	_guard.restore(get_tree())


func before_each() -> void:
	_saved = TestStateGuard.launch_args()
	_was = ViewMode._shared


func after_each() -> void:
	LaunchArgs.parse(_saved)
	ViewMode._shared = _was


func _flag(arm: String) -> void:
	var on: PackedStringArray = ["--halves-n43=on", "--stand-n44=on", "--armed-body-n45=on"]
	on.append_array([RivetPlant.FLAG + "=on", "--same-size-n45=on", RivetGlide.FLAG + "=" + arm])
	LaunchArgs.parse(on)


func test_every_weapon_walks_sideways_on_a_planted_boot() -> void:
	for view: String in WALKS:
		for gun: StringName in WALKS[view]:
			for move: Vector2 in [Vector2.RIGHT, Vector2.LEFT]:
				var what: String = "%s %s %s" % [view, gun, "right" if move.x > 0.0 else "left"]
				_flag("off")
				ViewMode.select(view)
				var before: float = _slip(gun, move)
				_flag("on")
				var after: float = _slip(gun, move)
				gut.p("SLIP %s: %.1f > %.1f cm" % [what, before, after])
				assert_lt(after, before, what)
				var most: float = SHORT.get(what, STILL_CM)
				assert_between(after, 0.0, most, what + " cm a step")


## The most his supporting boot slips over the ground within one drawing pair (cm), 1.8 m/s.
func _slip(gun: StringName, move: Vector2) -> float:
	var layer: CanvasLayer = CanvasLayer.new()
	add_child_autofree(layer)
	var tile: WalkSlideTile = WalkSlideTile.new()
	layer.add_child(tile)
	tile.setup(layer, Vector2i.ZERO, 1.8, true, 64)
	RivetFrames.publish(tile.rig, gun, null)
	tile._command.move = move
	tile._command.aim = move
	tile.rig.snap_facing(move.angle())
	var spans: Array[Rect2] = []
	var leg: int = -1
	for tick: int in 150:
		assert_true(tile.advance(false))
		var card: Sprite2D = tile.rig.head_card
		if tick < 40 or card.hframes != 4:
			continue
		var bend: RivetSoleSheet = RivetPlant.bend(tile.rig)
		var at: Vector2 = _sole(card) + (bend._shift if bend != null else Vector2.ZERO)
		if card.frame >> 1 != leg:
			leg = card.frame >> 1
			spans.append(Rect2(at, Vector2.ZERO))
		spans[-1] = spans[-1].expand(at)
	var most: float = 0.0
	for span: Rect2 in spans.slice(1, -1):
		most = maxf(most, span.size.length())
	return most / CM


## Where the drawing on `card` has its supporting sole, in the world.
func _sole(card: Sprite2D) -> Vector2:
	if RivetSoles._walks.is_empty():
		RivetSoles._load()
	var soles: PackedVector4Array = RivetSoles._walks[RivetPaint.sheet_of(card)]
	var cell: Vector2i = card.frame_coords
	@warning_ignore("integer_division")
	var half: int = [1, 2, 5, 6].find(cell.y) * 2 + cell.x / 2
	var sole: float = soles[half][cell.x % 2] * (-1.0 if cell.y > 4 else 1.0)
	return card.global_transform * Vector2(sole, 0.0)


## How far his helmet goes in one tick as a swing's legs start and stop to run (px).
func _hop(arm: String) -> float:
	_flag(arm)
	ViewMode.select("tilt")
	var glide: RivetGlide = RivetGlide.new()
	var most: float = 0.0
	var was: float = 0.0
	for tick: int in 40:
		var split: bool = tick >= 10 and tick < 24 and tick != 15
		var shift: Vector2 = Vector2(-8.0, 21.0) if split else Vector2.ZERO
		var card: float = shift.y
		if RivetGlide.on():
			card += glide._step(tick * SimClock.TICK_DT, true, "run" if split else "", shift).y
		most = maxf(most, absf(card - was))
		was = card
	assert_almost_eq(was, 0.0, 0.5, "he ends where he stands")
	return most


func test_a_swing_that_starts_to_run_does_not_hop() -> void:
	assert_almost_eq(_hop("off"), 21.0, 0.01)
	assert_lt(_hop("on"), 7.0)


func test_a_pose_drawn_twice_in_a_tick_stays_in_its_place() -> void:
	_flag("on")
	var glide: RivetGlide = RivetGlide.new()
	assert_eq(glide._step(1.0, true, "", Vector2.ZERO), Vector2.ZERO)
	var once: Vector2 = glide._step(1.0 + SimClock.TICK_DT, true, "run", Vector2(0.0, 20.0))
	assert_lt(once.y, -10.0)
	var again: Vector2 = glide._step(1.0 + SimClock.TICK_DT, true, "run", Vector2(0.0, 20.0))
	assert_eq(once, again)


func test_a_weapon_is_drawn_for_a_bot() -> void:
	var session: ArenaSession = ArenaSession.open_with_args(
		Events, Data, 22, null, ArenaArgs.parse([])
	)
	var hook: GunplayHook = GunplayHook.new()
	hook.weapon = &"gatling"
	hook._bot = true
	hook._arena = session.stage.arena
	hook.link = HitLink.make(session.stage.arena, HitFeel.shipped(), WeaponTable.shipped())
	session.stage.arena.gun = GunHand.make(
		WeaponTable.shipped(), &"gatling", session.world.context().rng.stream(&"gunplay")
	)
	session.stage.arena.rivet.weapon = &"gatling"
	session.stage.hooks.append(hook)
	for tick: int in 60:
		session.step()
	assert_eq(session.stage.arena.rivet.weapon, &"gatling")
	assert_eq(session.stage.arena.gun.trigger.spec.id, &"gatling")
	session.close()


func test_a_wrong_muzzle_point_is_mended_with_the_switch_only() -> void:
	var path: String = RivetStrips.DIR + "p55/rivet_eq_plasma_rifle.png"
	LaunchArgs.parse(["--guns-all-n45=off"])
	assert_eq(RivetMuzzle.point(path, RivetFrames.Eq.FIRE_CAM), Vector2(89.0, 92.0))
	var side: Vector2 = RivetMuzzle.point(path, RivetFrames.Eq.FIRE_SIDE)
	LaunchArgs.parse(["--guns-all-n45=on"])
	assert_eq(RivetMuzzle.point(path, RivetFrames.Eq.FIRE_CAM), Vector2(86.0, 78.0))
	assert_eq(RivetMuzzle.point(path, RivetFrames.Eq.FIRE_SIDE), side, "a right one stays")


func test_the_flame_thrown_at_the_camera_does_not_lift_him() -> void:
	var lifts: Dictionary[String, float] = {"p70": 141.0, "p55": 97.0}
	for art: String in lifts:
		var path: String = RivetStrips.DIR + art + "/rivet_eq_flamethrower.png"
		var card: Sprite2D = autofree(Sprite2D.new())
		RivetFrames.set_strip(card, path)
		var foot: float = card.offset.y
		card.frame = RivetFrames.Eq.FIRE_CAM
		LaunchArgs.parse(["--guns-all-n45=off"])
		RivetGlide.land(card)
		assert_eq(card.offset.y, foot, "off: as it was")
		LaunchArgs.parse(["--guns-all-n45=on"])
		RivetGlide.land(card)
		assert_eq(card.offset.y, foot + lifts[art], "his boots on the ground")
		card.frame = 0
		RivetGlide.land(card)
		assert_eq(card.offset.y, foot, "the standing cell keeps its line")
