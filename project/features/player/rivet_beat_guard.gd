class_name RivetBeatGuard
extends RefCounted
## n39 rivet: what Rivet's defence did since the last tick, told to RivetBeats (RivetBeatsView
## owns one). The duel signals only a timed parry; a perfect deflect or block (Perfect), a plain
## block, the street's pay (PerfectStreet) and a perfect roll through a boss's blow are counters,
## read here. Reads the sim, writes none.

## A round tips him this share of what a slab does.
const LIGHT: float = 0.35

var _blocks: int = 0
var _melee_blocks: int = 0
var _landed: int = 0
var _paid: int = 0
var _dodges: int = 0


func bind(guard: PlayerGuard) -> void:
	_blocks = guard.turned() if guard != null else 0
	_melee_blocks = guard.melee_blocks if guard != null else 0


## True: a beat began this tick. `toward`: his facing on screen axes.
func poll(feel: RivetBeats, guard: PlayerGuard, toward: Vector2) -> bool:
	var t: PerfectTiming = guard.perfect
	var blocks: int = guard.turned()
	var began: bool = false
	if t.landed != _landed and feel.beat != RivetBeats.Beat.PERFECT:
		feel.on_guard(true, true, toward)
		began = true
	elif blocks != _blocks and feel.beat not in [RivetBeats.Beat.PARRY, RivetBeats.Beat.PERFECT]:
		var slab: bool = guard.melee_blocks != _melee_blocks
		feel.on_guard(false, false, toward, 1.0 if slab else LIGHT)
		began = true
	if t.paid != _paid:  # the street: his attacker stands open, the next swing is the answer
		feel.on_opening(false, toward)
	_landed = t.landed
	_paid = t.paid
	_blocks = blocks
	_melee_blocks = guard.melee_blocks
	return began


## The duel's own signal: a timed parry, back along `back` (screen axes).
func parried(feel: RivetBeats, guard: PlayerGuard, back: Vector2) -> void:
	feel.on_guard(true, guard != null and Perfect.parry(guard.perfect), back)
	_blocks = guard.turned() if guard != null else 0
	_landed = guard.perfect.landed if guard != null else 0


## A perfect roll through a boss's blow (BossDefence counts it whether the boss then lies open or
## reels by himself, and only the first sends a signal): the ball pops, the opening is his.
func rolled(feel: RivetBeats, duel: Duel, toward: Vector2) -> bool:
	var d: BossDefence = duel.brace.get_object() as BossDefence if duel.brace.is_valid() else null
	if d == null or d.perfect_dodges == _dodges:
		return false
	_dodges = d.perfect_dodges
	feel.on_opening(true, toward)
	return true
