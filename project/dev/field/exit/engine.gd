extends Node
## Use the same buses, samples and player mix as the 2D vehicles.
var _service: AudioService
var _rev: float = 1.
var _grip: bool = true
var _shift: int = 0


func _ready() -> void:
	if DisplayServer.get_name() == "headless":
		return
	_service = AudioService.new(AudioTables.shipped(), BossMusic.SEED)
	add_child(_service)
	_service.loops.set_on(&"engine_loop", true)
	_service.loops.set_on(&"city_ambience", true, -11.)


func sync(race: ExitChase04) -> void:
	if not _service:
		return
	var slip: bool = race.drifting or race.braking
	if slip and _grip and race.tick > _shift:
		_sound(&"tyre_screech", race.tick, 0.)
		_shift = race.tick + 96
	_grip = not slip
	var strain: float = .75 + race.speed * .021 + race.charge * .19
	if race.dash > 0:
		strain += .163
	if race.braking:
		strain -= .146
	_rev = lerpf(_rev, strain, .091)
	_service.loops.set_pitch(&"engine_loop", _rev)
	if race.impact == 34:
		_sound(&"crash", race.tick, signf(race.x) * 3.2)
	elif race.caught == 32:
		var id: StringName = (
			&"objective_ping" if race.collected == ExitChase04.PACKETS else &"cash_ding"
		)
		_sound(id, race.tick, race.last_packet * 1.22)
	elif race.burst == 28:
		_sound(&"stance_parry", race.tick, -1.7)
	if race.tick == 58:
		_sound(&"horn", race.tick, 7.)


func _sound(id: StringName, tick: int, x: float) -> void:
	@warning_ignore("return_value_discarded")
	_service.cue(id, Vector2(x, 2.), tick)
