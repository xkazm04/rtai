class_name ServoBreath
extends RefCounted
## Pressure and breath (n37; --boss-brain only, servo.json `duel.breath`). The picker chains his
## blows back to back as long as a chain row is ready, so a fight read as one even stream. Now a
## string of blows is `strings[phase]` long (it grows as the fight goes on: the phases' arc); when
## its last blow has recovered he breathes for breath s, every row waiting, and steps (his
## footwork) before the next string. A gap of breath s or more on its own starts a new string.
## n38 (gap 4): a hit that lands while he breathes, from within CATCH_M, catches him venting:
## the breath runs `catch_s` longer, once a breath, so walking into the vent buys a follow-up (a
## shot from range does not: it fed the circling bot dead time). No `breath` block: as before.

## Rivet must be this close for a hit to catch the vent (the shove's own close-in reach).
const CATCH_M: float = 5.0

var strings: Array[int] = []
var ticks: int = 0
var catch_ticks: int = 0
## Breaths taken (telemetry), and the tick the last one ends (the rig vents until then).
var count: int = 0
var rest_until: int = 0
## Breaths a hit caught (telemetry).
var caught: int = 0
var _blows: int = 0
var _idle: int = 0
var _last_state: BossFight.State = BossFight.State.IDLE
var _hp: float = -1.0
var _caught: bool = false


## From servo.json `duel` (no `breath`: off).
static func from_row(duel: Dictionary) -> ServoBreath:
	var b: ServoBreath = ServoBreath.new()
	var row: Dictionary = BossAttack.opt_object(duel, "breath")
	b.ticks = BossAttack.ticks(BossAttack.opt(row, "s", 0.0))
	b.catch_ticks = BossAttack.ticks(BossAttack.opt(row, "catch_s", 0.0))
	var key: String = "strings_n40" if row.has("strings_n40") and DuelN40.on() else "strings"
	for n: Variant in row.get(key, []):  # n40 duel: 3 / 3 / 4 (the n37 call)
		b.strings.append(roundi(str(n).to_float()))
	return b


## The blows in a string in phase `phase` (0 = no limit).
func string_of(phase: int) -> int:
	if strings.is_empty():
		return 0
	return strings[clampi(phase, 0, strings.size() - 1)]


## Every tick (ServoDuel.step, after BossFight.step counted the tick).
func step(f: BossFight, target: Vector2) -> void:
	var was: BossFight.State = _last_state
	_last_state = f.state
	var near: bool = f.body.pos.distance_to(target) <= CATCH_M
	var hit: bool = near and _hp >= 0.0 and f.body.hp < _hp
	_hp = f.body.hp
	if ticks <= 0:
		return
	if hit and not _caught and catch_ticks > 0 and of(f):
		_caught = true
		caught += 1
		_rest(f, rest_until + catch_ticks)
	if f.state == BossFight.State.IDLE:
		_idle += 1
		if _idle >= ticks:
			_blows = 0
		var n: int = string_of(f.phase)
		if was == BossFight.State.RECOVER and n > 0 and _blows >= n:
			_breathe(f)
		return
	if f.state == BossFight.State.WINDUP and was != BossFight.State.WINDUP:
		_blows += 1
		_idle = 0
	elif f.state == BossFight.State.DOWN or f.state == BossFight.State.TRANSITION:
		_blows = 0


## Every row of his phase waits breath s from now; the string starts again.
func _breathe(f: BossFight) -> void:
	count += 1
	_blows = 0
	_caught = false
	_rest(f, f.now() + ticks)


## He rests until tick `to`: every row of his phase waits that long.
func _rest(f: BossFight, to: int) -> void:
	rest_until = to
	for id: StringName in f.spec.phases[f.phase].attacks:
		var ready: int = f.ready_at.get(id, 0)
		f.ready_at[id] = maxi(ready, to)


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(_blows)
	out.put_32(_idle)
	out.put_32(count)
	out.put_32(rest_until)
	out.put_32(caught)
	out.put_32(_last_state)


## `f`'s Servo is taking a breath now (the rig vents steam off both pads: Rivet's window).
static func of(f: BossFight) -> bool:
	var m: ServoMoves = f.moves as ServoMoves
	return (
		m != null
		and m.duel != null
		and f.state == BossFight.State.IDLE
		and (f.now() < m.duel.breath.rest_until)
	)
