class_name RunEndHook
extends ArenaHook
## wk 02 CL-14: emits Events.run_ended(mode, wave, cause) once per waves run: `death` when Rivet
## fell, `limit` when the run stopped alive at its --waves limit, `quit` when the entry closed
## mid-run (end(&"quit")). mode is the waves' encounter (gauntlet or survival).

var waves: GauntletWaves
var run: GauntletRun
var ended: bool = false
var _events: EventBus


static func attach(session: GauntletSession, w: GauntletWaves, r: GauntletRun) -> RunEndHook:
	var hook: RunEndHook = RunEndHook.new()
	hook.waves = w
	hook.run = r
	session.stage.hooks.append(hook)
	hook.setup(session.stage, session.world.context())
	return hook


func setup(_stage: ArenaStage, ctx: WorldContext) -> void:
	_events = ctx.events


func step(_stage: ArenaStage, _tick: int) -> void:
	if waves != null and waves.done:
		end(&"limit" if run.alive else &"death")


## Emits once; later calls do nothing.
func end(cause: StringName) -> void:
	if ended or _events == null:
		return
	ended = true
	var wave: int = run.death_wave if not run.alive and run.death_wave >= 0 else run.wave
	_events.run_ended.emit(waves.encounter if waves != null else &"gauntlet", wave, cause)
