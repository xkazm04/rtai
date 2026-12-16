extends GutTest
## Ordinary presses through a street pilot. Arrange bodies after the discharge so
## these are tests of the cut and missed aim, independent of the stun duration.

const POINT: Vector2 = Vector2(13, 0)
const START: Vector2 = Vector2(7, 0)

var session: GauntletSession
var ghost: GhostDeploy
var chain: KerfChain
var relay: OhmRelay
var arena: CombatArena
var _actions: Array[StringName]


func before_all() -> void:
	_actions = InputMap.get_actions()


func after_all() -> void:
	for id: StringName in InputMap.get_actions():
		if not _actions.has(id):
			InputMap.erase_action(id)


func before_each() -> void:
	LaunchArgs.parse(["--n40=on", "--relay-n41=on"])
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	var run: GauntletRun = GauntletRun.new()
	run.seed = 3
	session = GauntletSession.open_street(bus, data, run)
	arena = session.stage.arena
	arena.rivet.pos = POINT + Vector2(0, 3.6)
	session.pilot.ghosts.forms.apply_locks([&"ohm", &"kerf"])
	ghost = session.pilot.ghosts.deploy
	chain = ghost.dump.kerf.chain
	relay = chain.relay


func after_each() -> void:
	ghost.dump.stage_now = null
	session.close()
	LaunchArgs.parse()


func _tick(action: StringName = &"", reach: float = 6.0) -> void:
	session.stage.tick += 1
	var dir: Vector2 = Vector2.UP if action == &"ghost_deploy_4" else Vector2.RIGHT
	var bits: int = PlayerCommand.pack_aim(dir, session.actions, reach)
	if action != &"":
		bits |= 1 << session.actions.bit(action)
	session.pilot.drive(session.stage, TickInput.new(bits))


func _run(n: int) -> void:
	for _i: int in n:
		_tick()


func _charge() -> void:
	_tick(&"ghost_deploy_4", 3.6)
	_run(65)
	arena.rivet.pos = START


func _foe(dx: float, dy: float) -> Fighter:
	var at: Vector2 = POINT + Vector2(dx, dy)
	var foe: Fighter = arena.squad_ai.spawn_member(arena, at, &"patrol_cop")
	foe.pos = at
	foe.hp = 1.0
	return foe


func _view() -> KerfChainView:
	var host: GhostDeployView = GhostDeployView.new()
	host.stage = session.stage
	add_child_autofree(host)
	for node: Node in host.get_children():
		if node is KerfChainView:
			var view: KerfChainView = node
			view._process(0.0)
			return view
	return null
