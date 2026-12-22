class_name FuzzShrink
extends RefCounted
## Cuts a failing run down to a short tape that still breaks the same rule. A fight is chaotic: a
## stretch cut out of its middle gives another fight, so cutting alone stalls. The first half of the
## budget therefore replays the case under other hands, each with less time than the best so far
## (reroll), and the rest cuts what is left: whole stretches of time out, idle hands over stretches
## that must stay, and each button dropped from the whole tape. Every candidate is a full run on a
## fresh world.

const SMALLEST: int = 8

var best: FuzzTrial
var replays: int = 0
var ticks_run: int = 0
var _want: String
var _errors: FuzzErrors
var _budget: int


func _init(from: FuzzTrial, want: String, errors: FuzzErrors, budget_ticks: int) -> void:
	best = from
	_want = want
	_errors = errors
	_budget = budget_ticks


## The smallest tape found; null when the run does not even fail again from its own tape.
func run() -> FuzzTrial:
	var words: PackedInt64Array = best.words.slice(0, best.fault(_want).tick + 1)
	if not _try(words, best.choices):
		return null
	_reroll(_budget / 2)
	var before: int = -1
	while before != best.words.size() and _budget > 0:
		before = best.words.size()
		_cut_time()
	_rest_hands()
	_drop_buttons()
	_cut_time()
	return best


## Other hands on the same street: any run that breaks the rule sooner becomes the best.
func _reroll(ticks_left: int) -> void:
	var seed: int = 0
	while ticks_left > 0:
		seed += 1
		var player: GauntletPilot = FuzzMutant.new() if seed % 2 == 0 else FuzzMonkey.new()
		player.configure(&"average", &"random", best.case.seed * 1000 + seed)
		var trial: FuzzTrial = FuzzTrial.new(best.case, _errors)
		trial.live(player, best.words.size() - 1, _want)
		replays += 1
		ticks_run += trial.ticks
		ticks_left -= trial.ticks + 60
		_budget -= trial.ticks + 60
		if trial.fault(_want) != null:
			trial.words = trial.words.slice(0, trial.fault(_want).tick + 1)
			best = trial


func _try(words: PackedInt64Array, choices: Array[Array]) -> bool:
	if _budget <= 0:
		return false
	var trial: FuzzTrial = FuzzTrial.new(best.case, _errors)
	trial.taped(words, choices, true, _want)
	replays += 1
	ticks_run += trial.ticks
	_budget -= trial.ticks + 60  # opening a world is not free either
	var fault: FuzzFault = trial.fault(_want)
	if fault == null:
		return false
	trial.words = trial.words.slice(0, fault.tick + 1)
	best = trial
	return true


func _cut_time() -> void:
	var size: int = maxi(best.words.size() / 2, SMALLEST)
	while size >= SMALLEST and _budget > 0:
		var at: int = maxi(best.words.size() - size, 0)
		while at >= 0 and _budget > 0:
			var words: PackedInt64Array = best.words.slice(0, at)
			words.append_array(best.words.slice(mini(at + size, best.words.size())))
			if words.size() < best.words.size():
				@warning_ignore("return_value_discarded")
				_try(words, best.choices)
			at = at - size if at > 0 else -1
			at = mini(at, best.words.size() - 1)
		size /= 2


## Idle input over stretches that have to pass anyway.
func _rest_hands() -> void:
	var idle: int = TickInput.new().pack()
	var size: int = maxi(best.words.size() / 4, SMALLEST)
	while size >= SMALLEST and _budget > 0:
		for at: int in range(0, best.words.size(), size):
			var words: PackedInt64Array = best.words.duplicate()
			var changed: bool = false
			for i: int in range(at, mini(at + size, words.size())):
				changed = changed or words[i] != idle
				words[i] = idle
			if changed:
				@warning_ignore("return_value_discarded")
				_try(words, best.choices)
		size /= 2


func _drop_buttons() -> void:
	var used: int = 0
	for word: int in best.words:
		used |= word >> 16
	for bit: int in 48:
		if (used >> bit) & 1 == 0 or (bit >= 16 and bit < 29):  # 16..28 carry the aim
			continue
		var words: PackedInt64Array = best.words.duplicate()
		for i: int in words.size():
			words[i] &= ~(1 << (bit + 16))
		@warning_ignore("return_value_discarded")
		_try(words, best.choices)
