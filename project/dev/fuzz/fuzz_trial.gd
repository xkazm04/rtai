class_name FuzzTrial
extends RefCounted
## One case played to its end under FuzzRules: by a player (`live`) or from words and decisions
## (`taped`). It keeps what a tape needs, so any run can be saved, replayed and cut down.

var case: WaveCase
var words: PackedInt64Array = PackedInt64Array()
var choices: Array[Array] = []
var faults: Array[FuzzFault] = []
var ticks: int = 0
var wave: int = 0
var picks: int = 0
var final_hash: String = ""
## Actions that reached the sim at least once.
var used: int = 0

## What earlier runs of the launch had left when this one began (RunMemory): nothing, for a hunt's
## own runs, or a tape's.
var carried: Dictionary = {}
## How often each rule had something to look at (FuzzCoverage).
var looks: Dictionary[StringName, int] = {}
## What each boss did (FuzzBossWatch); empty without one.
var bosses: Array[Dictionary] = []
## Who went through a car's hull or hung at one (FuzzCarWatch).
var cars: Dictionary = {}
var _errors: FuzzErrors


## Keeps every word the player hands the loop.
class Tap:
	extends InputSource
	var words: PackedInt64Array = PackedInt64Array()
	var used: int = 0
	var _from: InputSource

	func _init(from: InputSource) -> void:
		_from = from

	func sample(tick: int) -> TickInput:
		var input: TickInput = _from.sample(tick)
		@warning_ignore("return_value_discarded")
		words.append(input.pack())
		used |= input.buttons
		return input


func _init(p_case: WaveCase, errors: FuzzErrors) -> void:
	case = p_case
	_errors = errors


## Plays `player` for at most `limit` ticks, or to the first fault with signature `want`.
func live(player: GauntletPilot, limit: int, want: String = "") -> void:
	var play: WavePlay = _open(player)
	if play != null:
		_steps(play, player, limit, want)


## Plays words and decisions; stops at the first fault with signature `want` ("" = at the end).
## `loose` answers offers in order, for a tape whose ticks have moved.
func taped(p_words: PackedInt64Array, p_choices: Array[Array], loose: bool, want: String) -> void:
	choices = p_choices
	var tape: FuzzTape = FuzzTape.new(p_words)
	var play: WavePlay = _open(tape)
	if play == null:
		return
	play.loop().choices.loose = loose
	play.loop().choices.play(p_choices)
	_steps(play, tape, p_words.size(), want)


func fault(signature: String) -> FuzzFault:
	for f: FuzzFault in faults:
		if f.signature() == signature:
			return f
	return null


## The run as a replay log with its hashes and events, recorded on a fresh world; null when the
## world does not open.
func to_log(loose: bool = false) -> ReplayLog:
	var play: WavePlay = _open(FuzzTape.new(words))
	if play == null:
		return null
	play.loop().choices.loose = loose
	play.loop().choices.play(choices)
	play.loop().start_recording()
	while play.session.tick() < words.size() and not play.over():
		play.step()
	var log: ReplayLog = play.loop().finish_recording()
	play.close()
	return log


func _open(pilot: GauntletPilot) -> WavePlay:
	var log_errors: Array[Array] = _errors.drain()
	RunMemory.restore(carried)
	var events: EventBus = EventBus.new()
	var data: DataStore = DataStore.new()
	var play: WavePlay = case.open(events, data, pilot)
	if play == null:
		events.free()
		data.free()
		return null
	play.owned = [events, data]
	for row: Array in log_errors + _errors.drain():
		faults.append(FuzzFault.new(&"error", str(row[0]), 0, str(row[1])))
	return play


func _steps(play: WavePlay, pilot: GauntletPilot, limit: int, want: String) -> void:
	var rules: FuzzRules = FuzzRules.new(play, _errors)
	var watch: FuzzBossWatch = FuzzBossWatch.new(play)
	var hulls: FuzzCarWatch = FuzzCarWatch.new(play)
	var tap: Tap = Tap.new(pilot)
	play.loop().set_input(tap)
	while play.session.tick() < limit and not play.over():
		play.step()
		rules.check(tap.words[-1])
		watch.step()
		hulls.step()
		if want != "" and not rules.faults.is_empty() and rules.faults[-1].signature() == want:
			break
	faults.append_array(rules.faults)
	looks = rules.coverage.looks
	bosses = watch.to_rows()
	cars = hulls.to_dict()
	words = tap.words
	used = tap.used
	ticks = play.session.tick()
	wave = play.run.wave
	picks = play.run.picks.size()
	final_hash = play.loop().state_hash()
	choices = play.loop().choices.entries()
	play.close()
