extends GutTest
## n40 foes: what a new kind's card draws while it is hit or held (a stun, a parry's hold).

var arena: CombatArena
var foe: Fighter


func before_each() -> void:
	LaunchArgs.parse(["--foes-n40=on"])
	_open(NewFoes.POUNCER)


func after_each() -> void:
	LaunchArgs.parse()


func _open(kind: StringName) -> void:
	var bus: EventBus = autofree(EventBus.new())
	arena = CombatArena.new(CombatTuning.shipped(), bus, RngRegistry.new(22).stream(&"combat"))
	arena.duel = Duel.make(true, false)
	arena.guard_map = GuardRouteMap.new(Rect2(-20, -20, 40, 40), [], null, 0.45)
	arena.squad_ai = ArenaSquad.new(arena.guard_map)
	foe = arena.squad_ai.spawn_member(arena, Vector2.ZERO, kind)
	arena.rivet.pos = Vector2(6, 0)


func test_a_hit_jolts_the_card_along_the_blow_only_with_the_flag() -> void:
	MachineJolt.forced = 1
	for flag_on: bool in [true, false]:
		LaunchArgs.parse(["--foes-n40=on"] if flag_on else [])
		var card: NewFoeCard = autofree(NewFoeCard.new())
		card.setup(NewFoes.WINCH)
		_open(NewFoes.WINCH)
		foe.hurt_dir = Vector2.RIGHT
		foe.hurt_tick = arena.tick
		card.update_fighter(foe, arena)
		var placed: Transform2D = card.transform
		card.settle_jolt()
		assert_eq(card.transform != placed, flag_on, "jolted: %s" % flag_on)
	MachineJolt.forced = -1


func test_a_stunned_kind_shows_its_recoil_not_a_frozen_wind_up() -> void:
	var card: NewFoeCard = autofree(NewFoeCard.new())
	card.setup(NewFoes.POUNCER)
	arena.step(arena.tick + 1)
	var brain: NewFoeBrain = NewFoes.brain_for(arena, foe)
	brain.pose = NewFoeBrain.TELL_A
	card.update_fighter(foe, arena)
	assert_eq(card.frame_coords.y, NewFoeCard.POSE_ROW[NewFoeBrain.TELL_A], "winding up")
	arena.squad_ai.minds[foe.id].stun_until = arena.tick + 30
	card.update_fighter(foe, arena)
	assert_eq(card.frame_coords.y, NewFoeCard.ROW_HIT, "stunned: its recoil")
	LaunchArgs.parse([])
	card.update_fighter(foe, arena)
	assert_eq(card.frame_coords.y, NewFoeCard.POSE_ROW[NewFoeBrain.TELL_A], "flag off: as n39")
