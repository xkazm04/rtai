extends GutTest
## Night n40: the flank passes him only in an open lane (VehiclePursuitBox). A kerb lane of parked
## cars on his left sends it to his right; both sides shut, it shadows him on his line instead of
## driving into the kerb. Off: n39's side, whatever stands there.


## An empty city with parked cars along y -4..-2 (his left, heading east) and, with `both`, along
## y 2..4 (his right).
class Street:
	extends VehicleWorld
	var both: bool = false

	func solid(_x: float, y: float) -> bool:
		return (y >= -4.0 and y < -2.0) or (both and y >= 2.0 and y < 4.0)


func after_each() -> void:
	CarsN40.override = ""


func _him(world: Street) -> Array:
	var svc: VehicleService = VehicleService.new()
	svc.setup(World.build_context(EventBus.new(), DataStore.new(), 1))
	svc.world = world
	var p: VehicleBody = svc.spawn_parked(&"sedan", Vector2.ZERO, Vector2.RIGHT)
	p.vel = Vector2.RIGHT * 14.0
	return [svc, p]


## The side the flank passes on, preferring his left.
func _side(made: Array) -> float:
	var svc: VehicleService = made[0]
	var p: VehicleBody = made[1]
	return VehiclePursuitBox.side(svc, p, -1.0)


func test_a_kerb_lane_on_his_left_sends_the_flank_right() -> void:
	CarsN40.override = "on"
	var made: Array = _him(Street.new())
	assert_eq(_side(made), 1.0)


func test_with_both_sides_shut_it_does_not_pass() -> void:
	CarsN40.override = "on"
	var world: Street = Street.new()
	world.both = true
	var made: Array = _him(world)
	assert_eq(_side(made), 0.0)


func test_a_flank_with_no_lane_shadows_him_on_his_line() -> void:
	CarsN40.override = "on"
	var world: Street = Street.new()
	world.both = true
	var made: Array = _him(world)
	var svc: VehicleService = made[0]
	var p: VehicleBody = made[1]
	@warning_ignore("return_value_discarded")
	svc.try_enter(p.pos)
	var cop: VehicleBody = svc.spawn_parked(VehiclePursuit.KIND, Vector2(-20.0, 0.0), Vector2.RIGHT)
	cop.vel = Vector2.RIGHT * 14.0
	var drive: VehiclePursuitDrive = VehiclePursuitDrive.new()
	var right: Vector2 = Vector2(0.0, 1.0)
	var aim: Vector2 = drive._box(cop, p, right, svc)
	assert_almost_eq(aim, Vector2(-VehiclePursuitBox.SHADOW_M, 0.0), Vector2.ONE * 0.01)


func test_without_the_flag_the_n39_side_stands() -> void:
	CarsN40.override = "off"
	var world: Street = Street.new()
	world.both = true
	var made: Array = _him(world)
	assert_eq(_side(made), -1.0)
