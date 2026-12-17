class_name YardSound
extends Node

var _audio := AudioService.new(AudioTables.shipped(), 607)
var _jumps: int
var _heard: int
var _step: int


func _ready() -> void:
	add_child(_audio)
	_audio.loops.set_on(&"engine_loop", true, -19.)
	_audio.loops.set_pitch(&"engine_loop", .53)
	_audio.loops.set_on(&"siren_loop", true, -16.)
	_audio.loops.set_pitch(&"siren_loop", .58)


func update(f: YardRunner, fracture: int) -> void:
	if fracture == f.tick:
		_note(&"kronk_clang", f.tick, 16.)
	if fracture >= 0 and f.tick == fracture + 54:
		_note(&"kronk_slam", f.tick, 14.)
	_mill(f)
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
	if f.rescue.rescue_tick == f.tick:
		_note(&"objective_ping", f.tick)
	if f.hurt == 23:
		_note(&"impact_wreck_thud", f.tick)
	if not f.outcome.is_empty():
		_note(&"ui_confirm" if f.outcome == &"win" else &"ui_back", f.tick)


func _mill(f: YardRunner) -> void:
	var r := f.rescue
	if r.blast == f.tick or r.breach == f.tick:
		_note(&"blast", f.tick, -8.)
		_audio.loops.set_on(&"siren_loop", true, -9.)
	if f.tick == 1 or f.tick % 1067 == 0:
		_note(&"fire_crackle", f.tick, 6.)
	if (r.start >= 0 and f.tick == r.start + 18) or r.key == f.tick:
		_note(&"kronk_hitch", f.tick, 7. if r.key != f.tick else 0.)
	if r.start >= 0 and f.tick == r.start + 82:
		_note(&"kronk_slam", f.tick, 12.)
	if f.tick == 224 + maxi(0, r.blast) or (r.breach >= 0 and f.tick == r.breach + 197):
		_audio.loops.set_on(&"siren_loop", false)
	if r.remote_tick == f.tick:
		_note(&"stance_parry", f.tick, -5.)
	if r.rescue_tick >= 0 and f.tick == r.rescue_tick + 61:
		_note(&"servo_horn", f.tick, -12.)
	if r.relay >= 0 and f.tick == r.relay + r.CUT_DELAY:
		_note(&"kronk_hitch", f.tick, 8.)
		_note(&"stance_parry", f.tick, 7.)
	var deck := f.map.at(f.latest)
	if deck.drive != YardPier.Drive.PRESS or r.isolated(deck.id, f.tick):
		return
	var near := deck.press() - f.p.x
	if absf(near) < 401.:
		if deck.phase(f.tick) == 18.:
			_note(&"ghost_press_tell", f.tick, near * .04)
		if deck.phase(f.tick) == 54.:
			_note(&"ghost_press_land", f.tick, near * .04)


func _note(id: StringName, tick: int, pan: float = 0.) -> void:
	@warning_ignore("return_value_discarded")
	_audio.cue(id, Vector2(pan, 0.), tick)
