class_name FoeReaderPilot
extends GauntletPilot
## The game's own bot with a person's eyes for the new kinds' tells. It plays as the bot does and
## answers a tell the way a player would: it waits for the cue a player can see (the lock glint
## of a leap or a hook, the canister leaving the scoop, a close blow's wind-up, the hook biting),
## reacts REACT_MIN..REACT_MAX ticks after it, and misses MISS of them outright. mode "dodge":
## steps off the locked line (keeping his side), rolls when the blow is under a third of a second
## away, walks off a canister's landing, rolls out of a reel, and gets his guard up against a
## close blow (a block; a parry when he happens to be late enough), and stops walking into a
## snapper whose neck is coiled. mode "parry" (--stance):
## raises the guard about PARRY_AIM ticks before any blow lands, PARRY_ERR ticks early or late,
## so some become plain blocks and some land. stats says what he saw, answered and missed.

const REACT_MIN: int = 10
const REACT_MAX: int = 20
const MISS: float = 0.15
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
var stats: Dictionary[String, int] = {"seen": 0, "answered": 0, "missed": 0}
var _arena: CombatArena
var _actions: PlayerActions
var _rng: RandomNumberGenerator = RngRegistry.new(0).stream(&"foe_reader")
## Cue key -> the tick he acts on it (-1 = he missed it).
var _plans: Dictionary[String, int] = {}
var _done: Dictionary[String, bool] = {}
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
	return reader


func configure(p_profile: StringName, pick_policy: StringName, seed: int) -> void:
	super.configure(p_profile, pick_policy, seed)
	inner.configure(p_profile, pick_policy, seed)
	_rng = RngRegistry.new(seed).stream(&"foe_reader")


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
	for h: Fighter in _arena.hostiles:
		var brain: NewFoeBrain = NewFoes.brain_for(_arena, h) if h.alive() else null
		if brain != null:
			_read(FoeReaderCue.of(brain, h, tick), brain, me, was, tick)
	return _answer(input, me, tick)


## One cue of `brain`: plans the reaction on first sight, acts when its tick has come.
func _read(cue: FoeReaderCue, brain: NewFoeBrain, me: Vector2, was: Vector2, tick: int) -> void:
	if cue == null:
		return
	if not _plans.has(cue.key):
		stats["seen"] += 1
		var missed: bool = _rng.randf() < MISS
		stats["missed"] += int(missed)
		_plans[cue.key] = -1 if missed else tick + _rng.randi_range(REACT_MIN, REACT_MAX)
	var at: int = _plans[cue.key]
	if at < 0 or tick < at or _done.has(cue.key):
		return
	_done[cue.key] = true
	stats["answered"] += 1
	if cue.kind == FoeReaderCue.COIL:
		_coil_dir = brain.aim
		_coil_until = cue.blow_at + PARRY_HOLD
	elif mode == "parry" and cue.blow_at >= 0:
		_guard_from = cue.blow_at - PARRY_AIM + _rng.randi_range(-PARRY_ERR, PARRY_ERR)
		_guard_until = maxi(_guard_from, cue.blow_at) + PARRY_HOLD
	elif cue.kind == FoeReaderCue.CLOSE:  # a blow at arm's length: he gets the guard up
		_guard_from = tick
		_guard_until = cue.blow_at + PARRY_HOLD
	elif cue.kind == FoeReaderCue.SHELL:
		_leave = cue.spot
	elif cue.kind == FoeReaderCue.REEL:
		_roll = true
	else:
		_dodge(cue, brain, me, was, tick)


func _dodge(cue: FoeReaderCue, brain: NewFoeBrain, me: Vector2, was: Vector2, tick: int) -> void:
	_dir = brain.aim
	if cue.kind == FoeReaderCue.LINE:
		var side: Vector2 = brain.aim.orthogonal()
		var lean: float = was.dot(side)
		if absf(lean) < 0.3:  # no momentum of his own: toward the middle of the street
			lean = -1.0 if absf((me + side * 2.0).y) > absf((me - side * 2.0).y) else 1.0
		_dir = side * signf(lean)
		_roll = cue.blow_at - tick < PANIC_TICKS
	_move_until = tick + _rng.randi_range(HOLD_MIN, HOLD_MAX)


## The bot's own input with the reader's answer laid over it.
func _answer(input: TickInput, me: Vector2, tick: int) -> TickInput:
	var buttons: int = input.buttons
	var move: Vector2 = Vector2(input.move_x, input.move_y) / float(TickInput.AXIS_MAX)
	if _leave.is_finite():
		if me.distance_to(_leave) >= LEAVE_M or not _shell_flies():
			_leave = Vector2.INF
		else:
			move = (me - _leave).normalized() if me.distance_to(_leave) > 0.05 else Vector2.UP
	if tick < _move_until:
		move = _dir
	if tick < _coil_until and move.dot(-_coil_dir) > 0.0:
		move -= -_coil_dir * move.dot(-_coil_dir)  # not one step closer to a set trap
	if wary and _jaw_set(me, tick):
		buttons &= ~_bit(&"roll")  # the bot's own rolls too: not under an open jaw
	elif _roll:
		buttons |= _bit(&"roll")
	if tick >= _guard_from and tick <= _guard_until:
		buttons = (buttons | _bit(&"guard")) & ~_bit(&"fire") & ~_bit(&"melee")
	return TickInput.new(
		buttons, roundi(move.x * TickInput.AXIS_MAX), roundi(move.y * TickInput.AXIS_MAX)
	)


func _jaw_set(me: Vector2, tick: int) -> bool:
	for h: Fighter in _arena.hostiles:
		var snapper: SnapperBrain = NewFoes.brain_for(_arena, h) as SnapperBrain
		var out: bool = (
			snapper != null and snapper.phase in [SnapperBrain.P_WIND, SnapperBrain.P_LUNGE]
		)
		if snapper != null and h.alive() and (snapper.armed(tick) or out):
			if h.pos.distance_to(me) <= snapper.row.num("watch_m"):
				return true
	return false


func _shell_flies() -> bool:
	for h: Fighter in _arena.hostiles:
		var lobber: LobberBrain = NewFoes.brain_for(_arena, h) as LobberBrain
		if lobber != null and h.alive() and lobber.shell_lands >= 0 and not lobber.shell_back:
			if lobber.shell_to.distance_to(_leave) < 0.5:
				return true
	return false


func _bit(action: StringName) -> int:
	var bit: int = _actions.bit(action)
	return 1 << bit if bit >= 0 else 0
