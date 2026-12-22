class_name FuzzCoverage
extends RefCounted
## How often each rule had something to look at. A rule whose subject was never there cannot break,
## and that is not the same as holding: the hunt's table says "not covered" for a count of 0.

## Every rule that needs a subject beyond the tick itself.
const RULES: Array[StringName] = [
	&"ammo",
	&"boss_no_tell",
	&"corpse_in_wall",
	&"corpse_jump",
	&"far_blow",
	&"fight_dead",
	&"foe_idle",
	&"form_stuck",
	&"in_wall",
	&"killed_twice",
	&"no_tell",
	&"outside",
	&"pick_twice",
	&"purse",
	&"rivet_deaf",
	&"rivet_stuck",
	&"snap",
	&"through_wall",
]

var looks: Dictionary[StringName, int] = {}


func _init() -> void:
	for rule: StringName in RULES:
		looks[rule] = 0


func saw(rule: StringName) -> void:
	assert(looks.has(rule), "a rule not in RULES: %s" % rule)
	looks[rule] += 1
