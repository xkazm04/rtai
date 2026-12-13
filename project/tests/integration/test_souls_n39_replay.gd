extends GutTest
## n39 ghosts: the lane's sim is deterministic with its flag on (SIM-05; no scenario runs the
## flag on). The same scripted drops of all four souls in the gauntlet street, run twice, end
## in the same world state hash; with the flag off the same input ends somewhere else, so the
## flag is doing something in this script; and the round's rules each fire in it.

const TICKS: int = 420
const RIVET: Vector2 = Vector2(13.0, 0.0)
## [tick, soul, reach along +x]
const PRESSES: Array[Array] = [
	[30, &"kerf", 6.0], [120, &"ohm", 7.0], [215, &"tonnage", 5.5], [320, &"dent", 8.0]
]
## Where the cops stand, from Rivet: a file ahead, three at his back, two beside the lane.
const COPS: Array[Vector2] = [
	Vector2(5.0, 0.2),
	Vector2(6.4, -0.2),
	Vector2(7.8, 0.1),
	Vector2(9.2, 0.6),
	Vector2(-4.6, 0.3),
	Vector2(-5.8, -0.4),
	Vector2(-6.9, 0.2),
	Vector2(4.0, 2.6),
	Vector2(6.0, -2.8)
]

var _actions_before: Array[StringName] = []


func before_all() -> void:
	_actions_before = InputMap.get_actions()


## A street session adds its actions to the InputMap: take them out again (no leak).
func after_all() -> void:
	for action: StringName in InputMap.get_actions():
		if not _actions_before.has(action):
			InputMap.erase_action(action)


class Pad:
	extends InputSource
	var stage: ArenaStage

	func sample(tick: int) -> TickInput:
		var actions: PlayerActions = stage.pilot.actions
		var reach: float = 6.0
		var bits: int = 0
		for press: Array in PRESSES:
			var at: int = press[0]
			if tick == at:
				var forms: GhostForms = stage.pilot.ghosts.forms
				var soul: StringName = press[1]
				bits |= 1 << actions.bit(GhostNumberKeys.action(forms.table, soul))
				reach = press[2]
		bits |= PlayerCommand.pack_aim(Vector2.RIGHT, actions, reach)
		return TickInput.new(bits, 0, 0)


## One run: the hash at the end, and the lane's counts.
func _run(flag: int) -> Dictionary:
	SoulsN39.forced = flag
	var bus: EventBus = EventBus.new()
	var data: DataStore = DataStore.new()
	var pad: Pad = Pad.new()
	var run: GauntletRun = GauntletRun.new()
	run.seed = 24
	var session: GauntletSession = GauntletSession.open_street(bus, data, run, pad)
	pad.stage = session.stage
	var arena: CombatArena = session.stage.arena
	arena.rivet.pos = RIVET
	var all: Array[StringName] = [&"kerf", &"ohm", &"dent", &"tonnage"]
	session.pilot.ghosts.forms.apply_locks(all)
	session.pilot.ghosts.transform_unlocked = false
	for off: Vector2 in COPS:
		var cop: Fighter = arena.squad_ai.spawn_member(arena, RIVET + off, &"patrol_cop")
		cop.pos = RIVET + off
	var winch: Fighter = arena.squad_ai.spawn_member(arena, RIVET + Vector2(5.5, 0.0), &"winch")
	winch.pos = RIVET + Vector2(5.5, 0.0)
	for i: int in TICKS:
		session.step()
	var ghosts: GhostPilot = session.pilot.ghosts
	var dump: TonnageDump = ghosts.deploy.dump
	var out: Dictionary = {
		"hash": session.world.loop().state_hash(),
		"kills": arena.kills,
		"routs": dump.dread.routs,
		"chained": dump.kerf.chain.path.size(),
		"line": dump.circuit.hits,
		"pins": dump.pin.pins,
	}
	session.close()
	bus.free()
	data.free()
	SoulsN39.forced = -1
	return out


func test_the_same_soul_drops_twice_end_in_the_same_state_with_the_flag_on() -> void:
	var first: Dictionary = _run(1)
	var again: Dictionary = _run(1)
	assert_eq(again, first, "flag on: the same input, the same state")
	var kills: int = first["kills"]
	var routs: int = first["routs"]
	assert_gt(kills, 0)
	assert_gt(routs, 0, "somebody ran from a soul")
	var plain: Dictionary = _run(0)
	var plain_hash: String = plain["hash"]
	var hash_on: String = first["hash"]
	var plain_routs: int = plain["routs"]
	var plain_line: int = plain["line"]
	var plain_pins: int = plain["pins"]
	var plain_rules: int = plain_line + plain_pins
	assert_ne(plain_hash, hash_on, "the flag changes this fight")
	assert_eq(plain_routs, 0)
	assert_eq(plain_rules, 0)
	gut.p("flag on %s | flag off %s" % [first, plain])
