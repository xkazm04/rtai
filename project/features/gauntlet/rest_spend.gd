class_name RestSpend
extends RefCounted
## wk 02 CL-10: the two spends at a rest, active only with a purse (`--purse=on`). A re-roll
## costs reroll_cost + reroll_step x the re-rolls already made on this offer and deals a new
## hand from the same draw; a second card costs extra_pick_cost and keeps the hand open for one
## more choose. Each pick then records `rerolls` and `paid` (purse runs only).

const MAX_BOT_SPENDS: int = 4

var rerolls: int = 0
## wk 02 CL-13: free re-rolls left this run (workshop re-roll tokens); spent before scrap.
var tokens: int = 0
var extra: bool = false
var _paid_next: bool = false


## A new offer opened: its re-roll price starts again.
func new_offer() -> void:
	rerolls = 0


func reroll_price(purse: RunPurse) -> int:
	if purse == null:
		return -1
	var base: int = purse.prices.get("reroll_cost", 0)
	var step: int = purse.prices.get("reroll_step", 0)
	return base + step * rerolls


func extra_price(purse: RunPurse) -> int:
	return -1 if purse == null else purse.prices.get("extra_pick_cost", 0)


func can_reroll(purse: RunPurse) -> bool:
	return tokens > 0 or (purse != null and purse.left() >= reroll_price(purse))


func can_buy_extra(purse: RunPurse, hand_size: int) -> bool:
	return purse != null and not extra and hand_size > 1 and purse.left() >= extra_price(purse)


func charge_reroll(purse: RunPurse) -> bool:
	if tokens > 0:
		tokens -= 1
		rerolls += 1
		return true
	if not can_reroll(purse) or not purse.spend(reroll_price(purse), &"reroll"):
		return false
	rerolls += 1
	return true


func charge_extra(purse: RunPurse, hand_size: int) -> bool:
	if not can_buy_extra(purse, hand_size) or not purse.spend(extra_price(purse), &"extra"):
		return false
	extra = true
	return true


## After draw.take: annotate the pick (purse runs) and, when a second card was bought, keep
## the rest of `hand` open. Returns the new pending hand.
func after_take(
	hand: Array[StringName],
	id: StringName,
	rest: Array[StringName],
	picks: Array[Dictionary],
	purse: RunPurse
) -> Array[StringName]:
	if purse != null and not picks.is_empty():
		picks[-1]["rerolls"] = rerolls
		picks[-1]["paid"] = _paid_next
	_paid_next = false
	if not extra or not rest.is_empty():
		return rest
	extra = false
	_paid_next = true
	var left: Array[StringName] = hand.duplicate()
	left.erase(id)
	return left


## Let `pilot` spend at the open offer of `waves` (GauntletPilot.spend), at most MAX_BOT_SPENDS.
static func auto(waves: GauntletWaves, pilot: GauntletPilot, purse: RunPurse) -> void:
	if purse == null:
		return
	for i: int in MAX_BOT_SPENDS:
		var action: StringName = pilot.spend(waves)
		if action == &"reroll" and waves.reroll():
			continue
		if action == &"extra" and waves.buy_extra():
			continue
		return
