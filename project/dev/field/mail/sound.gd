class_name MailSound
extends Node
## Cues use the player's existing mixer and sound bank.

var _audio := AudioService.new(AudioTables.shipped(), 410)
var _braking: bool
var _turbo: bool
var _next: int


func _ready() -> void:
	add_child(_audio)
	_audio.loops.set_on(&"engine_loop", true, -5.7)
	_audio.loops.set_on(&"boss_loop", true, -8.4)


func update(f: MailFlight) -> void:
	var pitch := clampf(.848 + (f.speed - f.GLIDE) * .017, .82, 1.42)
	_audio.loops.set_pitch(&"engine_loop", pitch)
	if f.brake and not _braking:
		_cue(&"servo", f.tick)
	if f.boost and not _turbo:
		_cue(&"ghost_seize", f.tick)
	_braking = f.brake
	_turbo = f.boost
	if f.roll.age == 0:
		_cue(&"ghost_lash", f.tick)
	if f.roll.receipt == 53 and f.roll.won:
		_cue(&"objective_ping", f.tick)
	if f.hurt == 24:
		_cue(&"hit_metal", f.tick)
		_cue(&"impact_wreck_thud", f.tick)
	if f.parcel.stamp == f.tick:
		match f.parcel.event:
			&"pick":
				_cue(&"objective_ping", f.tick)
			&"arrive":
				_cue(&"cash_ding", f.tick)
			&"spill":
				_cue(&"impact_wreck_thud", f.tick)
	elif f.flash == 54:
		match f.grade:
			&"center":
				_cue(&"cash_ding", f.tick)
			&"hit":
				_cue(&"objective_ping", f.tick)
			&"gold", &"repair":
				_cue(&"ui_confirm", f.tick)
	if _next == f.index:
		var gap := MailChart.target(_next).z - f.p.z
		if gap > -f.speed * .96:
			_next += 1
			if MailChart.offset(f.index, f.p).length() > MailChart.aperture(f.index, f.p):
				_cue(&"ghost_press_tell", f.tick)
	if not f.outcome.is_empty():
		_cue(&"ui_confirm" if f.outcome == &"win" else &"ui_back", f.tick)


func _cue(id: StringName, tick: int) -> void:
	@warning_ignore("return_value_discarded")
	_audio.cue(id, Vector2.ZERO, tick)
