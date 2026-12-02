class_name FoeCloseRow
extends RefCounted
## wk 04 AI-02: enemies.json squad.close_answer / close_damage. "run" (the default, and what a
## stage cap resets to through EnemyRoster.max_shooters) is today's TRAVEL away from a rush;
## "answer" lets a ranged member with a melee alt_weapon strike first (FoeClose).

## Overrides close_answer (launch_flags.json row; run is the before).
const FLAG: String = "--foe-close"
const RUN: String = "run"
const ANSWER: String = "answer"

var answer: bool = false
## Rivet HP one close strike takes (03 owns the final number).
var damage: float = 0.0


static func read(t: DataTable, squad: Dictionary) -> FoeCloseRow:
	var row: FoeCloseRow = FoeCloseRow.new()
	row.answer = squad.has("close_answer") and t.text(squad, "close_answer") == ANSWER
	if LaunchArgs.has(FLAG):
		row.answer = LaunchArgs.value(FLAG) == ANSWER
	row.damage = t.num(squad, "close_damage") if squad.has("close_damage") else 0.0
	return row
