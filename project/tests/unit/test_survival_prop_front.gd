extends GutTest
## n45 survival-roof: the yard's cover lies over who stands behind it and never over who stands
## before it, and a dead man is held inside the walls.

const FLAG: String = GauntletPropFront.FLAG
const YARD: Rect2 = Rect2(0.0, 0.0, 1000.0, 1000.0)

var _session: SurvivalYard
var _layer: Node2D
var _ground: ArenaFloorView
var _was: StringName


func before_each() -> void:
	_was = ViewMode.shared().id
	ViewMode.select("tilt70")
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	_session = SurvivalYard.create(bus, data, GauntletRun.new(), null)
	_layer = Node2D.new()
	add_child_autofree(_layer)
	_ground = autofree(ArenaFloorView.new())
	_ground.stage = _session.stage


func after_each() -> void:
	LaunchArgs.parse(PackedStringArray())
	_session.close()
	ViewMode.select(_was)


func _mount(arm: String) -> SurvivalPropFront:
	LaunchArgs.parse(PackedStringArray(["%s=%s" % [FLAG, arm]]))
	SurvivalPropFront.mount_yard(_layer, _ground, _session)
	return _layer.get_node_or_null(^"gauntlet_prop_front") as SurvivalPropFront


func test_off_nothing_is_mounted_and_no_wall_is_told() -> void:
	var before: Callable = StreetDeadPlan.solid
	assert_null(_mount("off"))
	assert_eq(_layer.get_child_count(), 0)
	assert_eq(StreetDeadPlan.solid, before)


func test_on_a_lying_body_is_told_of_the_walls_until_the_yard_is_left() -> void:
	var before: Callable = StreetDeadPlan.solid
	var front: SurvivalPropFront = _mount("on")
	assert_not_null(front)
	var wall: Vector2 = Vector2(_session.interior.end.x + 0.5, 0.0) * SimConst.PX_PER_M
	var at_wall: bool = StreetDeadPlan.solid.call(wall)
	var in_the_open: bool = StreetDeadPlan.solid.call(Vector2.ZERO)
	assert_true(at_wall)
	assert_false(in_the_open)
	_layer.remove_child(front)
	assert_eq(StreetDeadPlan.solid, before)
	front.free()


func test_every_piece_is_drawn_up_past_its_box_and_down_to_its_near_edge() -> void:
	var front: SurvivalPropFront = _mount("on")
	front._lay()
	assert_eq(front._areas.size(), 8, "four pieces of cover, four walls")
	for p: ArenaStation.Prop in front._areas:
		var box: Rect2 = front._ground(p)
		if p.kind == "cover_low" and box.size.y > box.size.x:
			continue  # the crate row laid lengthwise: its card ends on its own ground
		assert_lt(front._areas[p].position.y, box.position.y, p.kind)
		assert_almost_eq(front._areas[p].end.y, box.end.y, 0.5, p.kind)


func test_ink_past_a_side_wall_comes_back_to_its_face() -> void:
	var out: Vector2 = SurvivalFallen.back(Rect2(980.0, 500.0, 60.0, 20.0), YARD, true)
	assert_eq(out, Vector2(-40.0, 0.0))
	out = SurvivalFallen.back(Rect2(-30.0, 990.0, 60.0, 20.0), YARD, true)
	assert_eq(out, Vector2(30.0, -10.0))


func test_the_far_wall_stands_behind_a_man_on_his_feet() -> void:
	var tall: Rect2 = Rect2(500.0, -40.0, 20.0, 60.0)
	assert_eq(SurvivalFallen.back(tall, YARD, false), Vector2.ZERO)
	assert_eq(SurvivalFallen.back(tall, YARD, true), Vector2(0.0, 40.0))


func test_a_body_inside_is_not_moved() -> void:
	assert_eq(SurvivalFallen.back(Rect2(10.0, 10.0, 60.0, 20.0), YARD, true), Vector2.ZERO)
