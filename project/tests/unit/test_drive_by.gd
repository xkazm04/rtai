extends GutTest
## StageDriveBy (w07 VC-11): seated, a one-hand gun fires from the window on the aimed side
## (never inside its own hull), a two-hand or no gun refuses, the cadence stretches by 1 / rate_k,
## and with the flag off a seated press does nothing. On foot the arena fires as before.

var stage: CollectCallStage
var car: VehicleBody


func before_each() -> void:
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	var ctx: WorldContext = World.build_context(bus, data, 7)
	stage = CollectCallStage.new(StageLayout.shipped(false))
	stage.setup(ctx)
	stage.vehicles = VehicleService.new()
	stage.vehicles.setup(ctx)
	car = stage.vehicles.spawn_parked(&"sedan", Vector2(10, 10), Vector2.RIGHT)
	stage.vehicles.seat(car)
	stage.arena.rivet.pos = car.pos
	stage.arena.rivet.weapon = &"gloria"
	stage.arena.rivet.cooldown = 0


func after_each() -> void:
	StageDriveBy.mode = &""


func test_off_a_seated_press_does_nothing() -> void:
	stage.intent.fire_at = Vector2(10, 30)
	assert_false(StageDriveBy.fire(stage))
	assert_eq(StageDriveBy.seated_aim(Vector2(1, 1)), Vector2.INF)


func test_the_round_leaves_from_the_window_on_the_aimed_side() -> void:
	StageDriveBy.mode = &"on"
	stage.intent.fire_at = Vector2(10, 30)  # south of an east-bound car: its right side
	assert_true(StageDriveBy.fire(stage))
	var s: Shot = stage.arena.shots.back()
	var muzzle: float = s.pos.distance_to(car.pos + Vector2(0, 1.1))
	assert_lt(muzzle, 1.0, "the right window (the round starts a muzzle length out)")
	var local: Vector2 = s.pos - car.pos
	assert_gt(absf(local.dot(car.head.orthogonal())), VehicleContacts.HALF_W, "outside the hull")
	assert_eq(stage.arena.rivet.pos, car.pos, "Rivet stays in his seat")


func test_the_left_side_and_the_cadence() -> void:
	StageDriveBy.mode = &"on"
	stage.intent.fire_at = Vector2(10, -20)
	var plain: int = CombatTuning.shipped().weapon(&"gloria").cooldown_ticks
	assert_true(StageDriveBy.fire(stage))
	var s: Shot = stage.arena.shots.back()
	assert_lt(s.pos.y, car.pos.y - VehicleContacts.HALF_W, "the left window")
	assert_eq(stage.arena.rivet.cooldown, ceili(plain / 0.75), "rate x 0.75")


func test_a_two_hand_gun_refuses() -> void:
	StageDriveBy.mode = &"on"
	stage.arena.rivet.weapon = &"assault-rifle"
	stage.intent.fire_at = Vector2(10, 30)
	assert_false(StageDriveBy.fire(stage))
	assert_true(StageDriveBy.one_hand(&"pistol"))
	assert_false(StageDriveBy.one_hand(&"rocket_launcher"))


func test_on_foot_the_arena_fires() -> void:
	stage.vehicles.finish_exit(car, Vector2(10, 13))
	stage.arena.rivet.pos = Vector2(10, 13)
	stage.intent.fire_at = Vector2(10, 30)
	assert_true(StageDriveBy.fire(stage))
