class_name ChoiceTape
extends RefCounted
## The run's decisions that are not held buttons (a card taken, a re-roll, the next block), as
## recorded inputs: [tick, inside, kind, value]. SimLoop owns one (`loop.choices`) and carries it in
## the replay log's `choices` field, so a gauntlet run is its seed, its TickInput tape and this.
##
## A system registers a handler per kind and makes every decision through take(), the one door:
##   choices.register(&"route", _take_route)     # func(value: int) -> bool, false = refused
##   choices.take(&"route", 1)                   # a button, or a bot answering on the spot
## A decision is taken between ticks (a menu while the world waits) or inside a step (a headless bot
## answers on the tick that opened the offer); `inside` keeps the two apart, so playback lands each
## one where it was taken. Where a bot would answer inside a step, playback answers with settle():
##   if choices.playing: choices.settle(&"route", _route_open); return

## True while a tape answers: take() then refuses the live caller (menus and bots stay out of it).
var playing: bool = false
## A shrunk tape's offers open on other ticks than the recorded ones: loose playback answers each
## offer with the next recorded decision, whatever its tick (value 0 of the asked kind once dry).
var loose: bool = false
## The first decision playback could not repeat ("" = none): the run is not the recorded one.
var refused: String = ""
## What a playing tape answers with, and every decision that was applied, live or played.
var _script: Array[Array] = []
var _entries: Array[Array] = []
var _handlers: Dictionary[StringName, Callable] = {}
var _next: int = 0
var _tick: int = 0
var _inside: bool = false


func register(kind: StringName, apply: Callable) -> void:
	_handlers[kind] = apply


## Takes a decision now and records it; false when its handler refuses it or a tape is playing.
func take(kind: StringName, value: int = 0) -> bool:
	return not playing and _apply(kind, value)


## Plays `raw` (a log's `choices`) from the start instead of listening.
func play(raw: Array) -> void:
	_script = normalised(raw)
	_entries = []
	_next = 0
	refused = ""
	playing = true


## Every decision applied so far, stamped where it landed.
func entries() -> Array[Array]:
	return _entries.duplicate(true)


## SimLoop, before the tick's systems: decisions a menu took while the world stood still.
func begin_step(tick: int) -> void:
	_tick = tick
	if playing and not loose:
		_play_due(false)
	_inside = true


func end_step() -> void:
	_inside = false
	_tick += 1


## After a tape's last step: a decision that ended the run had no step after it.
func play_last() -> void:
	if playing and not loose:
		_play_due(false)


## Playback's answer inside a step, called where a bot would answer; `is_open` says whether the
## offer still waits. A strict tape leaves an offer open that a menu answered between ticks.
func settle(kind: StringName, is_open: Callable) -> void:
	if not loose:
		_play_due(true)
		return
	while is_open.call():
		if _next < _script.size():
			_advance()
		elif not _apply(kind, 0):
			return


## Well-formed entries only (JSON numbers arrive as floats); anything that is not a list is empty.
static func normalised(raw: Variant) -> Array[Array]:
	var out: Array[Array] = []
	var items: Array = raw if raw is Array else []
	for item: Variant in items:
		var row: Array = item if item is Array else []
		if row.size() == 4 and (row[0] is int or row[0] is float):
			out.append([_int(row[0]), _int(row[1]), str(row[2]), _int(row[3])])
	return out


static func _int(value: Variant) -> int:
	return int(str(value).to_float())


func _play_due(inside: bool) -> void:
	while _next < _script.size():
		var tick: int = _script[_next][0]
		var was_inside: bool = _script[_next][1] == 1
		if tick > _tick or (tick == _tick and was_inside != inside):
			return
		_advance()


func _advance() -> void:
	var row: Array = _script[_next]
	_next += 1
	var kind: String = row[2]
	var value: int = row[3]
	if not _apply(StringName(kind), value) and refused == "":
		refused = "tick %d: %s %d refused (recorded at tick %d)" % [_tick, kind, value, row[0]]


func _apply(kind: StringName, value: int) -> bool:
	if not _handlers.has(kind):
		return false
	# Noted first: a card's handler may open the next question, which a bot answers on the spot.
	var at: int = _entries.size()
	_entries.append([_tick, int(_inside), String(kind), value])
	var ok: bool = _handlers[kind].call(value)
	if not ok:
		_entries.remove_at(at)
	return ok
