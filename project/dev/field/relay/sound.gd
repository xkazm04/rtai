class_name RelaySound02
extends Node
## Existing RTAI sound bank and user's mixer settings, including the pooled positional
## cues. Engine pitch follows speed. Warnings only play for obstacles in the runner's path.

const SEED_AUDIO := 3701

var _audio := AudioService.new(AudioTables.shipped(), SEED_AUDIO)
var _step := 0
var _gate: RelayRoute02.Gate
var _relay_warned: bool


func _ready() -> void:
	add_child(_audio)
	_audio.loops.set_on(&"engine_loop", true, -4.)
	_audio.loops.set_on(&"boss_loop", true, -5.)


func update(d: RelayRun02) -> void:
	_audio.loops.set_pitch(&"engine_loop", .87 + .04 * d.speed)
	if d.cooldown == RelayRun02.PULSE:
		_play(&"shot_plasma" if d.rewind.amplified else &"ghost_bolt", d.tick)
	if d.cooldown == RelayRun02.PULSE - RelayCurrent02.CONTACT:
		if d.moved:
			_play(&"ghost_seize", d.tick, d.beam_end.x)
		if d.struck:
			if d.struck.kind == &"boost":
				_play(&"cash_ding", d.tick)
			elif d.struck.layers > 0:
				_play(&"ghost_lash", d.tick, d.struck.position.x)
			else:
				_play(&"stance_break", d.tick, d.struck.position.x)
	_shed(d)
	_feed(d)
	if d.hurt == 36:
		_play(&"impact_wreck_thud", d.tick)
		_play(&"hit_metal", d.tick)
	if d.landing == 10:
		_play(&"footstep", d.tick)
	elif d.rise > 5.6:
		_play(&"servo", d.tick)
	var stride := floori(d.meters * .82)
	if stride != _step:
		_step = stride
		if d.jump == 0.:
			_play(&"footstep", d.tick)
	_signals(d)


func _feed(d: RelayRun02) -> void:
	var rewind := d.rewind.success_tick
	var age := d.tick - rewind if rewind > 0 else -1
	if d.cooldown == RelayRun02.PULSE - 7:
		_play(&"foe_snap_armed", d.tick, 1.)
	if d.vent == RelayRun02.VENT:
		_play(&"tazer_charge", d.tick)
	if d.vent == RelayRun02.VENT - 5 or d.vent == 23 or age == 2:
		_play(&"foe_snap_clap", d.tick, -2.)
	if d.vent == 6 or age == 4:
		_play(&"ghost_seize", d.tick, -1.)
	if age == 0:
		_play(&"ui_confirm", d.tick)


func _shed(d: RelayRun02) -> void:
	var obj := d.struck
	if not obj or obj.kind == &"boost":
		return
	var age := d.tick - obj.impact.tick
	if age == 3:
		if obj.layers > 0:
			_play(&"foe_snap_break", d.tick, obj.position.x)
		elif obj.kind == &"relay":
			_play(&"stance_finish", d.tick)
		else:
			_play(&"impact_wreck_short", d.tick, obj.position.x)
	if age == 9 and obj.layers == 0:
		_play(&"foe_lob_break", d.tick, obj.position.x)


func _signals(d: RelayRun02) -> void:
	var gate := d.course.closest_gate()
	if gate and _gate != gate and gate.marker - d.meters < d.speed * .84:
		_gate = gate
		if gate.side == 0. or gate.collides(d.eye.x, d.jump):
			_play(&"ghost_press_tell", d.tick, gate.side * 2.)
	if not _relay_warned and d.course.flights[-1].position.z >= -RelayRoute02.RANGE:
		_relay_warned = true
		_play(&"objective_ping", d.tick)
	if d.link.progress == 1 and d.link.drawing:
		_play(&"objective_ping", d.tick)
	if not d.outcome.is_empty():
		_play(&"ui_confirm" if d.outcome == &"win" else &"ui_back", d.tick)


func _play(cue: StringName, tick: int, side: float = 0.) -> void:
	@warning_ignore("return_value_discarded")
	_audio.cue(cue, Vector2(side, 0), tick)
