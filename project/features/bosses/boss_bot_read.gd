class_name BossBotRead
extends RefCounted
## `--bot-human`: the boss bot reads tells like a fair human player, not a perfect one. Each
## windup it sees begins, its hand (BotHand, the `average` row of data/tables/bot_hands.json, the
## one set of hands the street, duel and driving bots share since n39 round 4) rolls once whether
## this tell is read and how late; an unread tell is walked into. The duel keeps two habits of its
## own: the guard's lead on a parried blow (GUARD_EARLY) and an aim that sways AIM_SWAY_DEG on a
## slow sine, so some shots miss small targets. Every roll comes from its own RNG stream
## (`boss_bot`), so the fight replays. Encounter-balance-simulation: the dodging bot is the skill
## ceiling, the standing bot the floor, this one the middle each attack's hit rate is judged
## against.

const HAND: StringName = &"average"
const AIM_SWAY_DEG: float = 9.0
const SWAY_RATE: float = 0.07
## n39: a person's guard does not go up on the same frame every time. Ticks added to the
## bot's lead before a parried blow lands, rolled per tell: with a lead of 2 (a 4 tick perfect
## window) that is 1 in 8 too late (the blow lands), 3 in 8 perfect, 4 in 8 an ordinary parry.
const GUARD_EARLY: Vector2i = Vector2i(-2, 5)
## Asked outside a tell: "was it noticed at all" (a read tell is still dodged in its blow).
const EVER: int = 1 << 30

var hand: BotHand
var _rng: RandomNumberGenerator
## Per threat (a BossFight): [was in a windup last tick, guard lead, a tell of it was seen].
var _plan: Dictionary = {}


func _init(rng: RandomNumberGenerator) -> void:
	_rng = rng
	hand = BotHand.named(HAND, rng)


## Called each tick for every threat before the bot reads any of them.
func see(f: BossFight) -> void:
	var winding: bool = f.state == BossFight.State.WINDUP
	var p: Array = _plan.get(f, [false, 0, false])
	if winding and not p[0]:
		hand.forget(f)
		hand.sees(f, 0)  # ticks into the tell: it began at 0
		p = [true, _rng.randi_range(GUARD_EARLY.x, GUARD_EARLY.y), true]
	p[0] = winding
	_plan[f] = p


## Does the bot react to this threat's tell yet (read, and past its own reaction time)? A threat
## whose tell it never saw begin is answered (the bot was not looking for one).
func reacts(f: BossFight) -> bool:
	if not _plan.has(f) or not _plan[f][2]:
		return true
	return hand.reacts(f, f.t if f.state == BossFight.State.WINDUP else EVER)


## The ticks `human`'s guard comes up earlier (later when negative) than the bot's own lead on
## this tell; 0 for the perfect bot (`human` null).
static func lead(human: BossBotRead, f: BossFight) -> int:
	var p: Array = human._plan.get(f, []) if human != null else []
	return p[1] if p.size() > 1 else 0


## The aim a human's hand gives: the true aim swayed on a slow sine.
static func sway(aim: Vector2, tick: int) -> Vector2:
	return aim.rotated(deg_to_rad(AIM_SWAY_DEG) * sin(float(tick) * SWAY_RATE))
