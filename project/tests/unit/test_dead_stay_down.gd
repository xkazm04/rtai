extends GutTest
## n45 dead-stand: nobody dead gets up again. An officer a rocket had wounded and the overkill
## card's jump then killed on the same tick (a kill that reports no hit) lay, knelt, stood, lay.

const LONG: int = 200

var _rigs: CharacterRigs
var _arena: CombatArena
var _link: ReactLink
var _cop: Fighter
var _was: StringName


func before_each() -> void:
	_was = ViewMode.shared().id
	ViewMode.select("tilt70")
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	_rigs = CharacterRigs.new()
	add_child_autofree(_rigs)
	_rigs.setup(World.build_context(bus, data, 7))
	var reg: RngRegistry = RngRegistry.new(3)
	_arena = CombatArena.new(CombatTuning.shipped(), bus, reg.stream(&"combat"))
	_arena.areas = FightAreas.new()
	_link = ReactLink.make(_arena)
	_cop = _arena.spawn_guard(Vector2(4.0, 0.0))
	_step()


func after_each() -> void:
	ViewMode.select(_was)


func _step() -> void:
	var f: RigFeed = _rigs.feed
	f.count = 0
	@warning_ignore("return_value_discarded")
	f.put(0, _cop.id, BodyPlan.Kind.COP, _cop.pos * SimConst.PX_PER_M, Vector2.ZERO)
	f.flags[0] = 0 if _cop.alive() else ArenaRigs.DOWN_FLAGS
	_link.apply(_rigs)
	_rigs.step_ticks(1)


func _rig() -> CutRig:
	return _rigs.rig_for(_cop.id)


## How far down he is drawn: 0 on his feet, 1 flat.
func _depth() -> float:
	var kept: Sprite2D = _rigs.rest.top_sprite(_cop.id)
	var card: Sprite2D = _rig().head_card if kept == null else null
	if kept != null or card.has_node(StreetDeadPlan.NODE):
		return 1.0
	if not StreetFallBetween.is_fall_card(card) or not StreetWalkerFall.down(_rig()):
		return 0.0
	return 0.2 + 0.8 * float(card.frame_coords.y) / float(card.vframes - 1)


func _rocket_wound() -> void:
	_arena.struck.emit(_cop, Vector2.RIGHT, false, &"rocket_launcher")


func _killed_by(weapon: StringName) -> void:
	_arena.hit_dir = Vector2.RIGHT
	_arena.damage(_cop, 999.0, _arena.rivet.id, weapon)
	assert_false(_cop.alive())


func _never_rises(from: float) -> void:
	var most: float = from
	for i: int in LONG:
		_step()
		var now: float = _depth()
		if now < most - 0.01:
			fail_test("tick %d after his death: from %.2f down back to %.2f" % [i, most, now])
			return
		most = maxf(most, now)
	assert_eq(most, 1.0, "he lies in the end")


func test_a_wound_of_the_same_tick_does_not_play_on_the_dead() -> void:
	_rocket_wound()
	_killed_by(MoveTable.OVERKILL)
	_never_rises(0.0)


func test_a_kill_that_reports_no_hit_has_its_fall() -> void:
	_killed_by(MoveTable.OVERKILL)
	_step()
	assert_true(_rig().react.dying, "his death plays")
	assert_lt(_depth(), 1.0, "he falls before he lies")
	_never_rises(0.0)


func test_a_man_killed_as_he_lies_stays_as_he_lay() -> void:
	_rocket_wound()
	for i: int in 40:
		_step()
	assert_eq(_depth(), 1.0, "knocked down, he lies")
	var at: Vector2 = _rig().global_position
	_killed_by(MoveTable.OVERKILL)
	_step()
	assert_lt(at.distance_to(_rig().global_position), 0.5, "he dies where he lay")
	_never_rises(1.0)


func test_a_living_man_still_gets_up() -> void:
	_rocket_wound()
	for i: int in LONG:
		_step()
	assert_eq(_depth(), 0.0, "on his feet again")


func test_a_reported_death_is_played_once() -> void:
	_killed_by(&"rocket_launcher")
	_arena.struck.emit(_cop, Vector2.RIGHT, true, &"rocket_launcher")
	_step()
	assert_eq(_link.deaths, 1)


func test_the_kills_copy_of_a_man_who_lay_lies() -> void:
	var stood: Node2D = autofree(Node2D.new())
	KillLying.tag(_rig(), stood)
	assert_eq(KillLying.of(stood), Vector2.ZERO, "one on his feet falls as the kill draws it")
	_rocket_wound()
	for i: int in 40:
		_step()
	var lay: Node2D = autofree(Node2D.new())
	KillLying.tag(_rig(), lay)
	assert_almost_eq(KillLying.of(lay).length(), 1.0, 0.001, "his copy stays as he lay")
