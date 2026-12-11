class_name TorquePhrase
extends RefCounted
## The rhythm of Torque's duel (--boss-brain only; torque.json `phrase`). He fights in PHRASES: a
## burst of two or three chained blows (more in the fever), then a BREATH: he breaks off to the
## edge of Rivet's reach and circles him at a prowl, and no blow starts. The breath is Rivet's
## turn, and it is short. It ends when its time is up, the moment Rivet leaves himself open (a
## whiff, a reload, a roll's end: the bait is taken), or when Rivet is not duelling at all (far
## away, circling at range, hiding: a breath is a courtesy to a duellist). A heavy blow or the
## whirl ends a phrase at once; a blow Rivet parries ends it too and buys a longer breath.

enum Mode { PRESS, BREATH }

var tuning: TorqueTuning
var mode: Mode = Mode.PRESS
## Blows thrown in this phrase, and how many it will hold.
var blows: int = 0
var plan: int = 2
## Ticks of breath left.
var left: int = 0
var phrases: int = 0
var breaths_cut: int = 0
## The side he circles to in this breath (+1 / -1).
var side: float = 1.0
## Rivet parried a blow of this phrase.
var turned: bool = false
## Blows of Rivet's that landed on him in this breath.
var taken: int = 0
## Ticks he still hangs before the string's next beat (the delayed beat; 0 = none).
var hold: int = 0
var holds_made: int = 0
## This breath follows a phrase Rivet turned: he is rebuffed (holds his ground, no hop away).
var rebuffed: bool = false
var _rng: RandomNumberGenerator


func _init(p_tuning: TorqueTuning, rng: RandomNumberGenerator) -> void:
	tuning = p_tuning
	_rng = rng


## A blow of his just recovered. `ender`: a heavy blow; `parried`: Rivet turned it.
func blow_done(phase: int, hot: bool, ender: bool, parried: bool) -> void:
	if mode != Mode.PRESS:
		return
	blows += 1
	turned = turned or parried
	if blows >= plan or ender:
		_breathe(phase, hot, turned)
	elif _rng.randf() < tuning.hold_p_of(phase):  # the delayed beat: he hangs before the next blow
		hold = BossAttack.ticks(_rng.randf_range(tuning.hold_s.x, tuning.hold_s.y))
		holds_made += 1


## Rivet's blow landed on him. In a breath he broke off for he takes phrase.takes of them, then
## he is back on Rivet (rebuffed, he takes them all: the opening a parry earned).
func struck() -> void:
	if mode != Mode.BREATH or rebuffed:
		return
	taken += 1
	if taken >= tuning.breath_takes:
		breaths_cut += 1
		press()


## Once per idle tick. `duelling`: Rivet is in the duel (close, in front, not an exploit style);
## `opening`: he just left himself open (the bait of a breath he broke off for; rebuffed, he is
## in no state to punish it).
func step(duelling: bool, opening: bool) -> void:
	hold = maxi(hold - 1, 0)
	if mode != Mode.BREATH:
		return
	left -= 1
	if left <= 0 or (opening and not rebuffed) or not duelling:
		breaths_cut += 1 if left > 0 else 0
		press()


## Rivet is in the duel: close, in sight, and not playing an exploit style.
func in_duel(brain: BossBrain) -> bool:
	var read: BossRead = brain.seen
	if read.dist > tuning.duel_m or read.los_blocked:
		return false
	for id: StringName in [BossHabits.KITE, BossHabits.ORBIT, BossHabits.HIDE]:
		if brain.habits.level(id) >= brain.table.level_floor:
			return false
	return true


## The turn of a hop off the straight line back (radians): with chance `p` he slips `deg` to one
## side, round Rivet's blade to his flank, else 0 (straight back). From the phrase's own stream.
func slip(p: float, deg: float) -> float:
	if _rng.randf() >= p:
		return 0.0
	return deg_to_rad(deg) * (1.0 if _rng.randf() < 0.5 else -1.0)


## Back to the attack (the next phrase's length was rolled when the breath began).
func press() -> void:
	mode = Mode.PRESS
	blows = 0
	left = 0
	hold = 0
	taken = 0
	turned = false
	rebuffed = false


## No blow may start: he is breathing, or hanging on a delayed beat.
func holds() -> bool:
	return mode == Mode.BREATH or hold > 0


func breathing() -> bool:
	return mode == Mode.BREATH


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(mode)
	out.put_32(blows)
	out.put_32(plan)
	out.put_32(left)
	out.put_32(hold)
	out.put_float(side)
	out.put_32(int(turned) + 2 * int(rebuffed) + 4 * taken)


func _breathe(phase: int, hot: bool, parried: bool) -> void:
	mode = Mode.BREATH
	rebuffed = parried
	phrases += 1
	var span: Vector2 = tuning.breath_of(phase)
	var s: float = _rng.randf_range(span.x, span.y)
	if parried:
		s = maxf(s, tuning.parry_breath_s)
	elif hot:
		s *= tuning.hot_breath_k
	left = BossAttack.ticks(s)
	var most: Vector2i = tuning.blows_of(phase)
	plan = _rng.randi_range(most.x, most.y) + (1 if hot else 0)
	side = 1.0 if _rng.randf() < 0.5 else -1.0
