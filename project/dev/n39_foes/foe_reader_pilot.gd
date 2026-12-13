class_name FoeReaderPilot
extends GauntletPilot
## The game's own bot with a person's eyes for the new kinds' tells. It plays as the bot does and
## answers a tell the way a player would: it waits for the cue a player can see (the lock glint
## of a leap or a hook, the canister leaving the scoop, a close blow's wind-up, the hook biting)
## and asks the shared BotHand (bot_hands.json, the row of its --bot profile) whether he noticed
## it, how late he answers, and whether a roll or a guard press came out. mode "dodge":
## steps off the locked line (keeping his side), rolls when the blow is under a third of a second
## away, walks off a canister's landing, rolls out of a reel, and gets his guard up against a
## close blow (a block; a parry when he happens to be late enough), and stops walking into a
## snapper whose neck is coiled. mode "parry" (--stance): raises the guard about PARRY_AIM ticks
## before any blow lands, PARRY_ERR ticks early or late, so some become blocks and some land.

const HOLD_MIN: int = 16
const HOLD_MAX: int = 30
## With fewer ticks before the blow he rolls: turning his walk takes about 10, the line 13 more.
const PANIC_TICKS: int = 20
const LEAVE_M: float = 3.2
const PARRY_AIM: int = 4
const PARRY_ERR: int = 5
const PARRY_HOLD: int = 6

var inner: GauntletPilot
var mode: String = "dodge"
## True: he has learned the snapper and does not roll inside the watch of an armed one.
var wary: bool = true
## What he saw, answered and missed; guard_ticks: ticks his guard was up for a close blow;
## fire_held: of them, ticks the game's bot wanted to fire (the guard does not let him).
## missed: seen and not answered (not noticed, or over before he reacted); fumbled: a decided roll
## or guard press that did not come out.
var stats: Dictionary[String, int] = {
	"seen": 0, "answered": 0, "missed": 0, "fumbled": 0, "guard_ticks": 0, "fire_held": 0
}
## A person's hands (BotHand): noticed or not, how late, the fumbled press, panic at low health.
var hand: BotHand
## False (lab answer "reader-backoff"): a close blow is answered by backing off, firing, as
## round 2's reader did, not by a raised guard (round 4's question: is the guard the drop?).
var close_guard: bool = true
var _arena: CombatArena
var _actions: PlayerActions
var _rng: RandomNumberGenerator = RngRegistry.new(0).stream(&"foe_reader")
var _done: Dictionary[String, bool] = {}
var _seen: Dictionary[String, bool] = {}
var _move_until: int = -1
var _dir: Vector2 = Vector2.ZERO
var _leave: Vector2 = Vector2.INF
var _guard_from: int = -1
var _guard_until: int = -1
var _roll: bool = false
## A coiled snapper he will not walk into (its line toward him), until its strike has come.
var _coil_dir: Vector2 = Vector2.ZERO
var _coil_until: int = -1


## The reader over the game's bot `p_inner` for lab answer "reader", "reader-parry" or
## "reader-reflex" (he rolls near an armed snapper as near anything else).
static func over(p_inner: GauntletPilot, answer: String) -> FoeReaderPilot:
	var reader: FoeReaderPilot = FoeReaderPilot.new()
	reader.inner = p_inner
	reader.mode = "parry" if answer == "reader-parry" else "dodge"
	reader.wary = answer != "reader-reflex"
	reader.close_guard = answer != "reader-backoff"
	return reader


func configure(p_profile: StringName, pick_policy: StringName, seed: int) -> void:
	super.configure(p_profile, pick_policy, seed)
	inner.configure(p_profile, pick_policy, seed)
	_rng = RngRegistry.new(seed).stream(&"foe_reader")
	var hand_rng: RandomNumberGenerator = RngRegistry.new(seed).stream(&"foe_reader_hand")
	hand = BotHand.named(p_profile, hand_rng)
	if hand == null:  # a profile the hands table does not know: the average person
		hand = BotHand.named(&"average", hand_rng)


func bind(run: GauntletRun, session: ArenaSession) -> void:
	inner.bind(run, session)
	_arena = session.stage.arena
	_actions = session.actions


func pick(offered: Array[StringName]) -> int:
	return inner.pick(offered)


func spend(waves: GauntletWaves) -> StringName:
	return inner.spend(waves)


func wave_counters() -> Dictionary:
	return inner.wave_counters()


func reset_wave_counters() -> void:
	inner.reset_wave_counters()


func sample(tick: int) -> TickInput:
	var input: TickInput = inner.sample(tick)
	if _arena == null or not _arena.rivet.alive():
		return input
	var me: Vector2 = _arena.rivet.pos
	var was: Vector2 = Vector2(input.move_x, input.move_y) / float(TickInput.AXIS_MAX)
	_roll = false
	hand.feel(_arena.rivet.hp / maxf(_arena.rivet.max_hp, 1.0))
	for h: Fighter in _arena.hostiles:
		var brain: NewFoeBrain = NewFoes.brain_for(_arena, h) if h.alive() else null
		if brain != null:
			_read(FoeReaderCue.of(brain, h, tick), brain, me, was, tick)
	return _answer(input, me, tick)


## One cue of `brain`: the hand notices it (or not) on first sight; he acts once it has reacted.
func _read(cue: FoeReaderCue, brain: NewFoeBrain, me: Vector2, was: Vector2, tick: int) -> void:
	if cue == null or not _reacts(cue.key, tick):
		return
	if cue.kind == FoeReaderCue.COIL:
		_coil_dir = brain.aim
		_coil_until = cue.blow_at + PARRY_HOLD
	elif mode == "parry" and cue.blow_at >= 0:
		if _press():
			_guard_from = cue.blow_at - PARRY_AIM + _rng.randi_range(-PARRY_ERR, PARRY_ERR)
			_guard_until = maxi(_guard_from, cue.blow_at) + PARRY_HOLD
	elif cue.kind == FoeReaderCue.CLOSE and close_guard:  # a blow at arm's length: guard up
		if _press():
			_guard_from = tick
			_guard_until = cue.blow_at + PARRY_HOLD
	elif cue.kind == FoeReaderCue.SHELL:
		_leave = cue.spot
	elif cue.kind == FoeReaderCue.REEL:
		_roll = _press()
	else:
		_dodge(cue, brain, me, was, tick)


## True once, on the tick the hand answers cue `key` (BotHand.sees on first sight, then reacts).
func _reacts(key: String, tick: int) -> bool:
	if _done.has(key):
		return false
	if not _seen.has(key):
		_seen[key] = true
		stats["seen"] += 1
		stats["missed"] += 1
		hand.sees(key, tick)
	if not hand.reacts(key, tick):
		return false
	_done[key] = true
	stats["answered"] += 1
	stats["missed"] -= 1
	return true


## A decided roll or guard press: false when it did not come out (BotHand.presses).
func _press() -> bool:
	var ok: bool = hand.presses()
	stats["fumbled"] += int(not ok)
	return ok


func _dodge(cue: FoeReaderCue, brain: NewFoeBrain, me: Vector2, was: Vector2, tick: int) -> void:
	_dir = brain.aim
	if cue.kind == FoeReaderCue.LINE:
		var side: Vector2 = brain.aim.orthogonal()
		var lean: float = was.dot(side)
		if absf(lean) < 0.3:  # no momentum of his own: toward the middle of the street
			lean = -1.0 if absf((me + side * 2.0).y) > absf((me - side * 2.0).y) else 1.0
		_dir = side * signf(lean)
		_roll = cue.blow_at - tick < PANIC_TICKS and _press()
	_move_until = tick + _rng.randi_range(HOLD_MIN, HOLD_MAX)


## The bot's own input with the reader's answer laid over it.
func _answer(input: TickInput, me: Vector2, tick: int) -> TickInput:
	var buttons: int = input.buttons
	var move: Vector2 = Vector2(input.move_x, input.move_y) / float(TickInput.AXIS_MAX)
	if _leave.is_finite():
		if me.distance_to(_leave) >= LEAVE_M or not FoeReaderCue.shell_flies(_arena, _leave):
			_leave = Vector2.INF
		else:
			move = (me - _leave).normalized() if me.distance_to(_leave) > 0.05 else Vector2.UP
	if tick < _move_until:
		move = _dir
	if tick < _coil_until and move.dot(-_coil_dir) > 0.0:
		move -= -_coil_dir * move.dot(-_coil_dir)  # not one step closer to a set trap
	if wary and FoeReaderCue.jaw_set(_arena, me, tick):
		buttons &= ~_bit(&"roll")  # the bot's own rolls too: not under an open jaw
	elif _roll:
		buttons |= _bit(&"roll")
	if tick >= _guard_from and tick <= _guard_until:
		stats["guard_ticks"] += 1
		stats["fire_held"] += int(buttons & _bit(&"fire") != 0)
		buttons = (buttons | _bit(&"guard")) & ~_bit(&"fire") & ~_bit(&"melee")
	return TickInput.new(
		buttons, roundi(move.x * TickInput.AXIS_MAX), roundi(move.y * TickInput.AXIS_MAX)
	)


func _bit(action: StringName) -> int:
	var bit: int = _actions.bit(action)
	return 1 << bit if bit >= 0 else 0
