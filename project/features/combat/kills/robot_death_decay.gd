class_name RobotDeathDecay
extends RefCounted
## The arena's body ledger, or a render-only copy in a street/yard without a decay hook.
## Only the latter is written here. Count all deaths so crowd pressure starts the same early fades.

var decay: CorpseDecay
var local: bool = false
## The kills' own copies (n45: CorpseLinger frees them); null until the kill layer is there.
var kills: KillView = null
var _last_tick: int = -1
var _shutdowns: BrutalityHook


static func enabled() -> bool:
	return LaunchArgs.value("--robot-wrecks") != "off"


static func for_stage(stage: ArenaStage) -> RobotDeathDecay:
	if not enabled() or ArenaArgs.parse().has("--no-decay"):
		return null
	var clock: RobotDeathDecay = RobotDeathDecay.new()
	for hook: ArenaHook in stage.hooks:
		if hook is CorpseDecayHook:
			clock.decay = (hook as CorpseDecayHook).decay
			if LingerDecay.on() and hook.get_script() == CorpseDecayHook:  # not a quest's own bodies
				clock.decay = LingerDecay.beside(clock.decay)
				clock.local = true
			return clock if (hook as CorpseDecayHook).on else null
	clock.decay = LingerDecay.beside() if LingerDecay.on() else CorpseDecay.shipped()
	clock.local = true
	for hook: ArenaHook in stage.hooks:
		if hook is BrutalityHook:
			clock._shutdowns = hook
			break
	return clock


func book(id: int, tick: int) -> void:
	if local:
		decay.bodies.add(id, tick)
		_last_tick = -1


func step(tick: int) -> void:
	# The kill layer and the robot layer can attach in either order. The clock belongs
	# to the view even for a shutdown that had no live rig to copy on its kill tick.
	if _shutdowns != null and _shutdowns.view != null:
		_shutdowns.view.wreck_clock = self
		kills = _shutdowns.view
		_shutdowns = null
	if local and tick != _last_tick:
		decay.bodies.step(tick)
		_last_tick = tick


func revive(id: int) -> void:
	if local:
		decay.bodies.forget(id)


## Anchor the shrink at this body's ground point. Always start from the undiminished scale.
func apply(node: Node2D, id: int, base: Vector2 = Vector2.ONE) -> void:
	node.modulate = decay.tint_of(id)
	node.scale = base * decay.sink_of(id)


## KillView scales the shutdown's parts and their contact shadows through body_sink.
func tint_shutdown(holder: Node2D, id: int, tick: int) -> bool:
	step(tick)
	if not decay.bodies.has(id):
		return false
	holder.modulate = decay.tint_of(id)
	return true
