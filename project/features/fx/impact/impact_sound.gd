class_name ImpactSound
extends RefCounted
## n39 impact: the sound of an earned contact: existing cues layered on the contact
## (audio_cues.json impact_* rows; fx_impact.json says which, and how many ticks after the
## contact each plays). The stage's audio offers its cue player on the arena; the view asks for
## it when a contact lands, so neither side needs the other to exist first.
## Nobody has heard the mix, so it is built to be checked: a row also declares the cues the game
## already plays on that contact (`base_cues`: the parry's ring, the break's crack, the claw's
## knock), stack() counts everything that sounds on one tick, a test holds every row to
## MAX_PER_TICK, and at run time the layer itself never asks for more than OWN_PER_TICK cues in
## a tick (two contacts landing together). A cue with a delay plays that many sim ticks later:
## a held frame stops the ticks, so "1" is the frame the hold releases.

const KEY: StringName = &"impact_cue_player"
## Cues sounding on one tick of one contact, the game's own included.
const MAX_PER_TICK: int = 3
## Cues the layer itself asks for in one tick, whatever lands.
const OWN_PER_TICK: int = 2

## Cues still to play: (id, where, the tick they are due).
var late: Array[Late] = []
## Evidence: cues asked for, and refused by the tick's cap.
var asked: int = 0
var refused: int = 0
var _tick: int = -1
var _this_tick: int = 0


class Late:
	extends RefCounted
	var id: StringName
	var at: Vector2
	var tick: int


## `player` is AudioService.cue (or a recorder in tests): (id, at, tick).
static func offer(arena: CombatArena, player: Callable) -> void:
	if arena != null and ImpactFlag.on():
		arena.set_meta(KEY, player)


## How many cues sound `delay` ticks after a contact of `row`: its own with that delay, and at
## delay 0 the ones the game already plays there.
static func stack(row: ImpactTable.Row, delay: int) -> int:
	var n: int = row.base_cues.size() if delay == 0 else 0
	for d: int in row.cue_delays:
		n += int(d == delay)
	return n


## Plays the row's cues at `at`: now, or queued by their delay. Returns how many were asked for
## at once (0 with no player offered).
func play(arena: CombatArena, row: ImpactTable.Row, at: Vector2) -> int:
	var now: int = 0
	for i: int in row.cues.size():
		if row.cue_delays[i] <= 0:
			now += int(_cue(arena, row.cues[i], at))
			continue
		var l: Late = Late.new()
		l.id = row.cues[i]
		l.at = at
		l.tick = arena.tick + row.cue_delays[i]
		late.append(l)
	return now


## Plays every queued cue that has fallen due (ImpactFx calls it once a frame).
func step(arena: CombatArena) -> void:
	var i: int = 0
	while i < late.size():
		if late[i].tick > arena.tick:
			i += 1
			continue
		var l: Late = late[i]
		late.remove_at(i)
		@warning_ignore("return_value_discarded")
		_cue(arena, l.id, l.at)


func _cue(arena: CombatArena, id: StringName, at: Vector2) -> bool:
	if arena == null or not arena.has_meta(KEY):
		return false
	var player: Callable = arena.get_meta(KEY)
	if not player.is_valid():
		return false
	if arena.tick != _tick:
		_tick = arena.tick
		_this_tick = 0
	if _this_tick >= OWN_PER_TICK:
		refused += 1
		return false
	_this_tick += 1
	asked += 1
	player.call(id, at, arena.tick)
	return true
