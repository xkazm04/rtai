class_name BotSpend
extends RefCounted
## wk 02 CL-10: how the test player spends scrap at a rest (test_player.json `spend`). Scout
## re-rolls (at most max_rerolls per offer) before a boss wave when neither the hand nor the
## carry answers the boss; greedy and scout buy a second card when the hand's second-best value
## is at least extra_min_value. Spends only what the purse affords.


static func choose(
	picker: BotPick,
	rules: Dictionary,
	waves: GauntletWaves,
	purse: RunPurse,
	intel: Dictionary,
	held: Array[StringName]
) -> StringName:
	var hand: Array[StringName] = waves.pending
	var boss: StringName = intel.get("boss", &"")
	var max_rerolls: int = rules.get("max_rerolls", 0)
	if boss != &"" and waves.spend.rerolls < max_rerolls and waves.spend.can_reroll(purse):
		if not _answers(boss, held) and not _answers(boss, picker.weapon_refs(hand)):
			return &"reroll"
	var floor_value: float = rules.get("extra_min_value", INF)
	if (
		waves.spend.can_buy_extra(purse, hand.size())
		and _second_best(picker, hand, intel) >= floor_value
	):
		return &"extra"
	return &""


static func _answers(boss: StringName, weapons: Array[StringName]) -> bool:
	for id: StringName in weapons:
		if BossIntel.rate(boss, id, BossIntel.FRONT) == TypeHint.EFFECTIVE:
			return true
	return false


static func _second_best(picker: BotPick, hand: Array[StringName], intel: Dictionary) -> float:
	var values: Array[float] = []
	for id: StringName in hand:
		values.append(picker.card_value(id, intel))
	values.sort()
	return values[-2] if values.size() >= 2 else -INF
