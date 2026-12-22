class_name GauntletOffers
extends ArenaHook
## The rest between two waves: the hands dealt, what the scrap buys, and the card taken. Every
## decision goes through `choices` (ChoiceTape), so a run replays from its seed, its input tape
## and its decisions, whoever took them: a player's menu, a headless bot or a tape.

signal pick_offered(ids: Array[StringName])

var done: bool = false
var draw: GauntletDraw
var manual_picks: bool = false
var pending: Array[StringName] = []
var owed_total: int = 0
var owed_index: int = 0
var owed_remaining: int:
	get:
		return owed_total - owed_index + int(not pending.is_empty())
var spend: RestSpend = RestSpend.new()  # wk 02 CL-10
## The loop's own tape once attached (a stand-in until then, so a bare instance works).
var choices: ChoiceTape
var _run: GauntletRun
var _bonuses: GauntletBonusApply
var _picker: GauntletPilot
var _composer: GauntletComposer
var _limit: int
var _pick_wave: int
var _counter: Dictionary = BossCounter.config()  # wk 02 CL-07; {} when off


func _init() -> void:
	bind_choices(ChoiceTape.new())


func bind_choices(tape: ChoiceTape) -> void:
	choices = tape
	choices.register(&"pick", _take_pick)
	choices.register(&"reroll", _take_reroll)
	choices.register(&"extra", _take_extra)


func _clear_block() -> void:
	owed_total = 0
	owed_index = 0
	_next_offer()
	if choices.playing:
		choices.settle(&"pick", func() -> bool: return not pending.is_empty())
		return
	while not manual_picks and not pending.is_empty():
		RestSpend.auto(self as GauntletWaves, _picker, _run.purse)
		if not choose(_picker.pick(pending)):
			Log.error("gauntlet", "bot could not take its offered upgrade")
			break


## True while the run waits for a choice (a hand; with --run-n43 also the road).
func choosing() -> bool:
	return not pending.is_empty()


func pick_wave() -> int:
	return _pick_wave


## wk 02 CL-04: this session's composer, read only (BossIntel previews the next boss from it).
func composer() -> GauntletComposer:
	return _composer


## wk 02 CL-10: the run's scrap (null with --purse off).
func purse() -> RunPurse:
	return _run.purse


## wk 02 CL-06: the wave Rivet fights next (run.wave + 1), for the pick screen's boss intel.
func next_wave() -> int:
	return _run.wave + 1


func _next_offer() -> void:
	var held: Array[StringName] = _bonuses.owned()
	while _pick_wave < _run.wave:
		_pick_wave += 1
		pending = draw.offer(_pick_wave, _run.picks, held, _reserve())
		spend.new_offer()
		if not pending.is_empty():
			owed_total = owed_index + draw.offer_count(_pick_wave, _run.wave, _run.picks, held)
			owed_index += 1
			if manual_picks:
				pick_offered.emit(pending)
			return
	done = _at_limit()


func _reserve() -> Dictionary:
	return BossCounter.reserve(_counter, _composer, _run.wave + 1, _pick_wave)


## Takes the card at `index` of the open hand; false when there is none or it cannot be granted.
func choose(index: int) -> bool:
	return choices.take(&"pick", index)


## wk 02 CL-10: spend scrap on a new hand for this offer (same draw and counter reserve).
func reroll() -> bool:
	return choices.take(&"reroll")


## wk 02 CL-10: spend scrap so this hand stays open for a second card.
func buy_extra() -> bool:
	return choices.take(&"extra")


func _take_pick(index: int) -> bool:
	if index < 0 or index >= pending.size():
		return false
	var id: StringName = pending[index]
	if not _bonuses.apply(draw.rows[id]):
		return false
	var hand: Array[StringName] = pending
	pending = draw.take(pending, id, _run.picks, pick_wave(), _bonuses.mastery_free())
	pending = spend.after_take(hand, id, pending, _run.picks, _run.purse)
	if pending.is_empty():
		_next_offer()
	elif manual_picks:
		pick_offered.emit(pending)
	return true


func _take_reroll(_value: int) -> bool:
	if pending.is_empty() or not spend.charge_reroll(_run.purse):
		return false
	pending = draw.offer(_pick_wave, _run.picks, _bonuses.owned(), _reserve())
	if manual_picks:
		pick_offered.emit(pending)
	return true


func _take_extra(_value: int) -> bool:
	return not pending.is_empty() and spend.charge_extra(_run.purse, pending.size())


func _at_limit() -> bool:
	return _limit > 0 and _run.wave >= _limit
