class_name CampaignState
extends RefCounted
## The campaign's state between runs: today only its cash (money-between-runs, the cash slice of
## NQ-04's planned CampaignState{done, vars, unlocks, acts_done, cash}; NQ-04 folds it into the v2
## save envelope later). Quest 1's Wallet starts each run from `cash` and the bank mirrors the
## Wallet as it changes, so cash carries between runs. Plain data: to_dict / from_dict validated.

const SCHEMA: String = "gtai.campaign-state/1"

var cash: int = 0


func to_dict() -> Dictionary:
	return {"cash": cash}


## null when `d` is not a campaign state (cash missing, not a whole number, or negative).
static func from_dict(d: Dictionary) -> CampaignState:
	var raw: Variant = d.get("cash")
	var value: float = -1.0
	if raw is int or raw is float:  # JSON numbers arrive as floats (DAT-05)
		value = raw
	if value < 0.0 or value != floorf(value):
		return null
	var state: CampaignState = CampaignState.new()
	state.cash = int(value)
	return state
