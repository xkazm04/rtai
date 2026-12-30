class_name LastKillHold
extends RefCounted
## Dev gauntlet pick timing. Sample all deaths since the previous offer on the sim clock.

const GRACE_TICKS: int = 10
const FLOOR_TICKS: int = 36
const CAP_TICKS: int = 150

var rig_lookup: Callable
var _session: GauntletSession
var _need: LastKillNeed
var _gibs: GibSim
var _first_serial: int = 0
var _clear: int
var _settled: int


func attach(session: GauntletSession) -> void:
	_session = session
	if session.kills_hook != null:
		var kills: SignatureKills = session.kills_hook.kills
		_gibs = kills.gibs
		_first_serial = _gibs.kills
		@warning_ignore("return_value_discarded")
		kills.killed.connect(_killed)
	_need = LastKillNeed.new(_gibs)
	@warning_ignore("return_value_discarded")
	session.stage.arena.kill_landed.connect(_landed)


func begin() -> void:
	_clear = _session.tick()
	_settled = -1


func ready_to_show() -> bool:
	var now: int = _session.tick()
	var elapsed: int = now - _clear
	if elapsed < CAP_TICKS:
		if _playing(now):
			_settled = -1
			return false
		if _settled < 0:
			_settled = now
		if elapsed < FLOOR_TICKS or now - _settled < GRACE_TICKS:
			return false
	_need.records.clear()
	if _gibs != null:
		_first_serial = _gibs.kills
	return true


func _playing(now: int) -> bool:
	if _gibs != null:
		for i: int in GibSim.CAPACITY:
			if _gibs.kill_of[i] >= _first_serial and not _gibs.at_rest(i):
				return true
	for r: LastKillRec in _need.records:
		if r.serial < 0 and rig_lookup.is_valid():
			var rig: CutRig = rig_lookup.call(r.victim)
			if rig != null and rig.react != null and rig.react.dying:
				if now - r.tick <= death_ticks(rig.react):
					return true
				continue
		# Signature tracks and bodies without a full rig only expose their authored duration.
		if now - r.tick < r.table:
			return true
	return false


## The ticks a body takes to fall, from its kill. Counted on the sim's clock, never read off the
## drawn body: that one is posed once a frame, so on a slow machine it lags and the next wave would
## start a tick or more later (n45 same-fight).
static func death_ticks(react: HumanReact) -> int:
	return ceili(react.length * SimClock.TICK_RATE - 0.001)


func _killed(v: int, serial: int, row: SignatureKill, _at: Vector2, _dir: Vector2) -> void:
	_need.on_killed(v, serial, row, _session.tick())


func _landed(
	v: Fighter, weapon: StringName, _dir: Vector2, _at: Vector2, _kind: StringName
) -> void:
	_need.on_landed(v, weapon, _session.tick())
