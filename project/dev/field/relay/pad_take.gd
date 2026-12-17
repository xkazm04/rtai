extends Node
## A short take through the live controller path. The normal pilot has no need
## to empty a cartridge, so this tape demonstrates both ways to recover.

const TICKS := 540
const RECEIPT := "res://../build/round/02/rewind.json"

var _session := FieldSession.new()
var _game := preload("game.gd").new()
var _pad := RelayPadRoute02.new()
var _miss := 0
var _split := 0
var _errors: Array[int] = []
var _events: Dictionary[StringName, Array] = {}


func _ready() -> void:
	PlayerActions.shipped(true).install()
	PlayerSettings.shared().apply()
	InputTap.mount(get_tree())
	Loc.joke = true
	for id: StringName in InputMap.get_actions():
		_events[id] = InputMap.action_get_events(id)
	# Suppress mouse capture and keep the tick on the real sample() path.
	if not _pad.install() or not _session.begin("02", _game, true):
		_game.free()
		get_tree().quit(2)
		return
	add_child(_game)
	_pad.send(_game._state)


func _physics_process(_dt: float) -> void:
	var d := _game._state
	var result := _session.advance(false)
	var cmd := _game._command
	var wish := _pad.wish
	if cmd.pulse != wish.pulse or cmd.wind != wish.wind or cmd.hop != wish.hop:
		_errors.append(d.tick)
	if d.rewind.locked and _miss == 0:
		_miss = d.tick
	if d.cooldown == RelayRun02.PULSE and d.rewind.amplified and d.struck:
		if d.struck.kind == &"shield" and d.struck.layers == 0:
			_split = d.tick
	if d.tick == TICKS or not result.is_empty():
		set_physics_process(false)
		_pad.release()
		var saved := _save(d)
		_session.cancel()
		_session.release_movie_audio()
		get_tree().quit(0 if saved else 2)
	else:
		# Inject the next sample between physics ticks. A fresh jump is an edge,
		# so queuing it inside its consuming tick can count it twice.
		_pad.send.call_deferred(d)


func _save(d: RelayRun02) -> bool:
	var receipt := {
		"schema": "gtai.relay_pad_take/1",
		"ticks": _session.ticks,
		"id": _session.id,
		"mission": _game.report(),
		"button_errors": _errors.size(),
		"mismatch": _errors,
		"stick": _game._command.stick,
		"early": _miss,
		"rewind": d.rewind.success_tick,
		"shield": _split,
		"impact": _split + RelayCurrent02.CONTACT,
	}
	var file := FileAccess.open(RECEIPT, FileAccess.WRITE)
	return file != null and file.store_string(JSON.stringify(receipt))


func _exit_tree() -> void:
	for id: StringName in _events:
		InputMap.action_erase_events(id)
		for event: InputEvent in _events[id]:
			InputMap.action_add_event(id, event)
