extends GutTest
## wk 05 GA-21: the fuse escalates in three stages, the flare pulses inside the flash budget, a
## wreck fades by its ledger, and nothing changes with car combat off.

const FUSE: float = 4.0


func after_each() -> void:
	ArenaCarCombat.forced = false
	ArenaCarSeat.mode = &""


func test_three_stages_grow_toward_the_blast() -> void:
	var smoke: Vector2 = VehicleFuseLook.stage(0.2, FUSE)
	var early: Vector2 = VehicleFuseLook.stage(1.6, FUSE)
	var late: Vector2 = VehicleFuseLook.stage(3.3, FUSE)
	var flare: Vector2 = VehicleFuseLook.stage(3.6, FUSE)
	assert_eq(smoke.x, 0.0, "smoke and a lick first")
	assert_eq(early.x, 1.0, "then the bonnet flame")
	assert_gt(late.y, early.y, "the flame grows")
	assert_eq(flare.x, 2.0, "the last half second flares")
	assert_gt(flare.y, late.y)


func test_the_flare_pulses_twice_a_second() -> void:
	var lit: int = 0
	var edges: int = 0
	var was: bool = false
	for i: int in 60:  # one second of ticks
		var on: bool = VehicleFuseLook.flare_lit(i / 60.0)
		lit += int(on)
		edges += int(on and not was)
		was = on
	assert_eq(edges, 2, "two flashes a second (budget 3)")
	assert_eq(lit, 30)


func test_off_is_the_before_white_cards_and_no_fire_node() -> void:
	var b: VehicleBody = VehicleBody.new(1, VehicleProfile.new(), Vector2.ZERO, Vector2.RIGHT)
	b.state = VehicleBody.State.WRECK
	var w: VehicleWrecks = VehicleWrecks.new()
	assert_eq(VehicleFuseLook.fade(w, b), Color.WHITE, "car combat off")
	var host: Node2D = autofree(Node2D.new())
	assert_null(VehicleFuseLook.attach_fire(host, VehicleService.new()))
	assert_eq(host.get_child_count(), 0)


func test_on_a_wreck_fades_by_its_ledger_and_the_stage_gets_a_fire() -> void:
	ArenaCarCombat.forced = true
	var b: VehicleBody = VehicleBody.new(1, VehicleProfile.new(), Vector2.ZERO, Vector2.RIGHT)
	b.state = VehicleBody.State.WRECK
	var w: VehicleWrecks = VehicleWrecks.new()
	assert_eq(VehicleFuseLook.fade(w, b).a, 1.0, "no ledger: whole")
	b.state = VehicleBody.State.D1
	assert_eq(VehicleFuseLook.fade(w, b), Color.WHITE, "a live car never fades")
	var host: Node2D = autofree(Node2D.new())
	var svc: VehicleService = VehicleService.new()
	assert_eq(VehicleFuseLook.attach_fire(host, svc), svc.wrecks)
	assert_true(host.get_child(0) is VehicleFire)


func test_shards_are_dealt_from_the_car_id() -> void:
	var a: PackedVector2Array = VehicleFuseLook.shard(Vector2(10, 10), 4.0, 0.5)
	assert_eq(a.size(), 3)
	assert_eq(a, VehicleFuseLook.shard(Vector2(10, 10), 4.0, 0.5), "deterministic")


func test_a_seated_rivet_hides() -> void:
	var r: Fighter = Fighter.new()
	r.id = 7
	var layer: Node2D = Node2D.new()
	add_child_autofree(layer)
	var rigs: CharacterRigs = CharacterRigs.new()
	layer.add_child(rigs)
	var held: RivetHeldView = RivetHeldView.new()
	held.rivet_id = 7
	layer.add_child(held)
	var other: RivetHeldView = RivetHeldView.new()
	other.rivet_id = 8
	layer.add_child(other)
	r.set_meta(ArenaCarSeat.SEATED, true)
	ArenaCarSeat.show_rivet(rigs, r)
	assert_false(held.visible, "his held gun hides while he sits in the car")
	assert_true(other.visible, "nobody else's")
	r.set_meta(ArenaCarSeat.SEATED, false)
	ArenaCarSeat.show_rivet(rigs, r)
	assert_true(held.visible, "out of the car it shows again")
