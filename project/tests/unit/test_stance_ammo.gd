extends GutTest

var table: StanceTable = StanceTable.shipped()


func after_each() -> void:
	StanceAmmo.mode = &""


func test_ammo_modes() -> void:
	var hand: GunHand = GunHand.make(WeaponTable.shipped(), &"pistol", null)
	assert_eq(hand.trigger.reserve, Trigger.ENDLESS, "off = today's guns")
	StanceAmmo.mode = StanceAmmo.ONLY
	hand = GunHand.make(WeaponTable.shipped(), &"pistol", null)
	assert_eq(hand.trigger.reserve, table.reserve_mags)
	for i: int in table.reserve_mags:
		hand.trigger.ammo = 0
		hand.trigger.start_reload()
		for t: int in hand.trigger.spec.reload_ticks:
			hand.trigger.step()
		assert_eq(hand.trigger.ammo, hand.trigger.spec.magazine)
	hand.trigger.ammo = 0
	hand.trigger.start_reload()
	assert_false(hand.trigger.reloading(), "dry")
	var link: StanceAmmo = StanceAmmo.new()
	var bus: EventBus = autofree(EventBus.new())
	var arena: CombatArena = CombatArena.new(
		CombatTuning.shipped(), bus, RngRegistry.new(22).stream(&"combat")
	)
	arena.gun = hand
	link.watch(arena)
	link.feed()
	assert_eq(hand.trigger.ammo, hand.trigger.spec.magazine)
	assert_eq(hand.trigger.reserve, 1)
