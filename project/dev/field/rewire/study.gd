extends Node
## A controlled cross of timing, draft choice, trade timing and rules.
## Reuse the production resolver, card selection and timing clock. No rendering.
const FILE: String = "res://../build/field/09/study.json"


func _ready() -> void:
	var rows: Array[Dictionary] = []
	for night: bool in [false, true]:
		for timing: String in ["mixed", "none", "all"]:
			for offer: int in [-2, -1, 0, 1, 2]:
				for trade: int in [-1, 3, 5, 7, 9]:
					rows.append(_run(night, timing, offer, trade))
	var file := FileAccess.open(FILE, FileAccess.WRITE)
	var data: Dictionary = {"schema": "gtai.rewire_study/1", "rows": rows}
	var ok: bool = file != null and file.store_string(JSON.stringify(data))
	get_tree().quit(0 if ok else 1)


func _run(night: bool, timing: String, offer: int, trade: int) -> Dictionary:
	var pilot := RewirePilot09.new()
	pilot.sell_on = trade
	pilot.unlock = offer == -2
	var d := RewireClock09.new()
	if night:
		d.advance(-1, false, true)
	while d.tick < 10800 and d.outcome.is_empty():
		pilot.read(d)
		if d.stage == d.Stage.DRAFT and offer >= 0 and not d.age:
			pilot.aim = offer
		if d.stage in [d.Stage.PLAY, d.Stage.REPLY] and timing != "mixed":
			pilot.tap = timing == "all" and d.age == d.contact - 5
		d.advance(pilot.option, pilot.tap)
	return {
		"night": night,
		"timing": timing,
		"offer": offer,
		"trade": trade,
		"ticks": d.tick,
		"hp": d.hp,
		"dealer": d.dealer,
		"vault": d.vault,
		"plays": d.plays,
		"outcome": d.outcome,
		"drafts": d.shoe.additions,
		"removed": d.pledge.removed
	}
