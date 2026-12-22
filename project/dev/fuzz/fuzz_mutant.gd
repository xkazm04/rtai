class_name FuzzMutant
extends GauntletTestPlayer
## Rival B: the gauntlet's own test player, sabotaged. It plays to win, so it reaches late waves and
## uses its weapons and ghosts; every few seconds it changes its style, and in short bursts
## FuzzHands takes some or all of the controls, the way a player fumbles in the middle of a move.

enum Grip { NONE, BUTTONS, STICK, ALL, IDLE }

const STYLES: Array[StringName] = [
	BotStyle.BRAWL, BotStyle.KITE, BotStyle.RUSH, BotStyle.CAMP, BotStyle.DUEL
]
const GAP_TICKS: Vector2i = Vector2i(40, 420)
const BURST_TICKS: Vector2i = Vector2i(4, 90)
const GRIPS: Array[Grip] = [Grip.BUTTONS, Grip.STICK, Grip.ALL, Grip.ALL, Grip.IDLE]
const PANICS: Array[float] = [1.0, 3.0, 8.0]

var _hands: FuzzHands
var _rng: RandomNumberGenerator
var _grip: Grip = Grip.NONE
var _left: int = 0
var _panic: float = 1.0


func configure(p_profile: StringName, pick_policy: StringName, seed: int) -> void:
	super.configure(p_profile, pick_policy, seed)
	_rng = RngRegistry.new(seed).stream(&"fuzz_mutant")
	_skill.style = BotStyle.named(String(STYLES[_rng.randi_range(0, STYLES.size() - 1)]))
	_left = _rng.randi_range(GAP_TICKS.x, GAP_TICKS.y)


func bind(run: GauntletRun, session: ArenaSession) -> void:
	super.bind(run, session)
	_hands = FuzzHands.new(session, RngRegistry.new(_bot_seed).stream(&"fuzz_hands"))


func sample(tick: int) -> TickInput:
	var good: TickInput = super.sample(tick)
	var bad: TickInput = _hands.sample(_panic)
	_left -= 1
	if _left <= 0:
		_next()
	match _grip:
		Grip.BUTTONS:
			return TickInput.new(bad.buttons, good.move_x, good.move_y)
		Grip.STICK:
			return TickInput.new(good.buttons, bad.move_x, bad.move_y)
		Grip.ALL:
			return bad
		Grip.IDLE:
			return TickInput.new()
	return good


func _next() -> void:
	if _grip != Grip.NONE:
		_grip = Grip.NONE
		_left = _rng.randi_range(GAP_TICKS.x, GAP_TICKS.y)
		if _rng.randf() < 0.25 and _skill.style.id != BotStyle.DUEL:
			_skill.style = BotStyle.named(String(STYLES[_rng.randi_range(0, 3)]))
		return
	_grip = GRIPS[_rng.randi_range(0, 4)]
	_panic = PANICS[_rng.randi_range(0, 2)]
	_left = _rng.randi_range(BURST_TICKS.x, BURST_TICKS.y)
