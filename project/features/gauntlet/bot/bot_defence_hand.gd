class_name BotDefenceHand
extends RefCounted
## n39 squad, round 4 (`--bot-hand=on`): the gauntlet bot reads tells with the tooling lane's
## BotHand (features/test_player, bot_hands.json) instead of one fixed reaction and one roll:
## the hand named after the bot's profile (`--bot=average` -> the `average` row) adds the spread
## of a person's reaction, the fumbled press and the panic at low health. Off (the default): no
## hand, no RNG stream drawn, the bot as before.

const FLAG: String = "--bot-hand"
## Rivet's full health (BotView.Player.hp is in points).
const FULL_HP: float = 100.0


## The hand for `profile`, or null when the flag is off or the table has no such row.
static func make(profile: BotProfile, registry: RngRegistry) -> BotHand:
	if not LaunchArgs.on(FLAG):
		return null
	return BotHand.named(profile.id, registry.stream(&"bot_hand"))


## Once a tick: low health is pressure (the hand panics below its row's share). Null: nothing.
static func feel(hand: BotHand, me: BotView.Player) -> void:
	if hand != null:
		hand.feel(me.hp / (me.street_max_hp if me.street_max_hp > 0.0 else FULL_HP))


## May the bot answer the tell of `foe_id` on `tick`. `fresh`: the tell began this tick (rolled
## once, then the press itself may fumble on the tick the hand is ready).
static func ready(hand: BotHand, foe_id: int, tick: int, fresh: bool) -> bool:
	if fresh:
		hand.sees(foe_id, tick)
	return hand.reacts(foe_id, tick)


## The tells that ended since the last tick are forgotten: the next wind-up is a new stimulus.
static func forget_gone(hand: BotHand, before: Dictionary, now: Dictionary) -> void:
	for id: Variant in before:
		if not now.has(id):
			hand.forget(id)
