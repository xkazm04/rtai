class_name RouteBlock
extends RefCounted
## One block of the route map: where it is, who holds it, what is asked and what it pays.

const BOSS: StringName = &"boss"

var wave: int
var lane: int = 0
var stake: StringName = &""
## A segment id of gauntlet.json; empty keeps the block the street has already laid.
var place: StringName = &""
var crowd: RouteTable.Crowd
var goal: RouteTable.Goal
var reward: RouteTable.Reward = null
var boss: bool = false


func risk() -> int:
	return crowd.risk + goal.risk


## The four names a player reads, as Loc keys are built from them.
func crowd_id() -> StringName:
	return BOSS if boss else crowd.id


func reward_id() -> StringName:
	return reward.id if reward != null else &"none"


func to_dict() -> Dictionary:
	return {
		"wave": wave,
		"lane": lane,
		"stake": String(stake),
		"place": String(place),
		"crowd": String(crowd_id()),
		"goal": String(goal.id),
		"reward": String(reward_id()),
		"risk": risk(),
	}
