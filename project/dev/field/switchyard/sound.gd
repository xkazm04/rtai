class_name YardSound
extends Node

var _audio := AudioService.new(AudioTables.shipped(), 607)
var _jumps: int
var _heard: int
var _step: int


func _ready() -> void:
	add_child(_audio)
	_audio.loops.set_on(&"engine_loop", true, -19.)
	_audio.loops.set_pitch(&"engine_loop", .73)


func update(f: YardRunner) -> void:
	var contact := floori((f.gait() + PI * .5) / PI)
	if contact != _step:
		_step = contact
		if f.floor_id >= 0 and f.land < 5 and not f.motor.skid:
			_note(&"footstep", f.tick)
	if _jumps != f.jumps:
		_jumps = f.jumps
		_note(&"ghost_lash" if f.boosted else &"servo", f.tick)
	if f.line.enabled and f.line.frames == 1:
		_note(&"ghost_seize", f.tick)
	if f.line.release == f.tick:
		_note(&"ghost_lash", f.tick)
	if f.motor.power == 25:
		_note(&"hit_metal", f.tick)
	if f.land == 10:
		_note(&"hit_metal", f.tick)
	if f.pogo == 30:
		_note(&"ghost_lash", f.tick)
	if _heard != f.coins.total:
		_heard = f.coins.total
		_note(&"objective_ping" if _heard % 3 == 0 else &"cash_ding", f.tick)
	if f.coins.last_stamp == f.tick:
		_note(&"objective_ping", f.tick)
	if f.hurt == 23:
		_note(&"impact_wreck_thud", f.tick)
	if not f.outcome.is_empty():
		_note(&"ui_confirm" if f.outcome == &"win" else &"ui_back", f.tick)


func _note(id: StringName, tick: int) -> void:
	@warning_ignore("return_value_discarded")
	_audio.cue(id, Vector2.ZERO, tick)
