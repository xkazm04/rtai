extends Node
## Use the same buses, samples and player mix as the 2D vehicles.
const GEARS: Array[float] = [9.5, 19., 29., 37., 43., 49.]
var _service: AudioService
var _radio: CarRadio
var _rev: float = 1.
var _grip: bool = true
var _shift: int = 0
var _gear: int = 2
var _cut: int = 0


func _ready() -> void:
	if DisplayServer.get_name() == "headless":
		return
	_service = AudioService.new(AudioTables.shipped(), BossMusic.SEED)
	add_child(_service)
	_radio = CarRadio.new()
	add_child(_radio)
	_radio.station = 2
	_radio.power(true)
	_service.loops.set_on(&"engine_loop", true)
	_service.loops.set_on(&"crowd_roar", true, -8.)


func sync(race: ExitChase04) -> void:
	if not _service:
		return
	var slip: bool = race.lift < .1 and (race.grip.scrub > .37 or race.braking)
	if slip and _grip and race.tick > _shift:
		_sound(&"tyre_screech", race.tick, 0.)
		_shift = race.tick + 96
	_grip = not slip
	_motor(race)
	if race.impact == 34:
		_sound(&"crash", race.tick, race.contact_side * 3.2)
	elif race.caught == 32:
		var id: StringName = (
			&"objective_ping" if race.collected == ExitChase04.PACKETS else &"cash_ding"
		)
		_sound(id, race.tick, race.last_packet * 1.22)
	elif race.burst == 28:
		_sound(&"stance_parry", race.tick, -1.7)
	if race.contact == &"tug" and race.impact == 23:
		_sound(&"impact_wreck_short", race.tick, race.contact_side * 4.2)
	elif race.landing == 15:
		_sound(&"impact_wreck_thud", race.tick, 0.)
	if race.crowd.alarm == 52:
		_sound(&"crowd_panic", race.tick, 0.)
	if race.crowd.burst == 44:
		_sound(&"hit_flesh", race.tick, race.crowd.side * 1.2)
		_sound(&"impact_wreck_thud", race.tick, race.crowd.side * 2.)
	if race.crowd.horn == race.crowd.RELOAD:
		_sound(&"horn", race.tick, 0.)
	elif race.tick == 58:
		_sound(&"horn", race.tick, 7.)


## A stepped rev range with hysteresis. Driver pitch follows the load between changes.
func _motor(race: ExitChase04) -> void:
	var g: ExitGrip04 = race.grip
	if _gear + 2 < GEARS.size() and race.speed > GEARS[_gear + 1] and race.airborne == 0:
		_gear += 1
		_cut = 11
	elif race.speed < GEARS[_gear] - 2.1 and _gear > 0:
		_gear -= 1
		_cut = 0
	_cut = maxi(0, _cut - 1)
	var band: float = smoothstep(GEARS[_gear] - 2., GEARS[_gear + 1], race.speed)
	var strain: float = .681 + .054 * _gear + band * .364 + g.throttle * .149 + g.scrub * .182
	strain += .176 * smoothstep(.127, .513, race.lift) - .168 * g.pedal
	if race.dash > 0:
		strain += .141
	strain -= .173 * sin(PI * _cut / 11.)
	_rev = lerpf(_rev, strain, .124)
	_service.loops.set_pitch(&"engine_loop", _rev)


func _sound(id: StringName, tick: int, x: float) -> void:
	@warning_ignore("return_value_discarded")
	_service.cue(id, Vector2(x, 2.), tick)
