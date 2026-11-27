class_name DentPathTable
extends RefCounted
## n32 ghost 03 (dev only): the summary and markdown table of a dent_path report.

const CLEAR_BAR: float = 0.95


static func summary(cases: Array) -> Dictionary:
	var clear: int = 0
	var left: float = 0.0
	var untouched: int = 0
	var dealt: float = 0.0
	var dead: int = 0
	for row: Dictionary in cases:
		var clear_k: float = row.get("clear_k", 0.0)
		var contacts: int = row.get("contacts", 1)
		var taken: float = row.get("damage_taken", 1.0)
		var row_left: int = row.get("left", 0)
		var row_dead: int = row.get("dead", 0)
		var row_dealt: float = row.get("damage_dealt", 0.0)
		clear += 1 if clear_k >= CLEAR_BAR else 0
		left += row_left
		dead += row_dead
		dealt += row_dealt
		untouched += 1 if contacts == 0 and taken <= 0.0 else 0
	var n: int = maxi(cases.size(), 1)
	return {
		"cases": cases.size(),
		"clear_cases": clear,
		"mean_left": snappedf(left / n, 0.01),
		"walks_untouched": untouched,
		"mean_damage_dealt": snappedf(dealt / n, 0.01),
		"dead": dead,
	}


static func markdown(report: Dictionary) -> String:
	var dent: Dictionary = report.dent
	var lines: Array[String] = [
		"# Dent path (%s)" % report.label,
		"",
		(
			"deploy.dent: `%s`; dent jab_damage %s, jab_knock_m %s"
			% [JSON.stringify(report.deploy_dent), dent.get("jab_damage"), dent.get("jab_knock_m")]
		),
	]
	var groups: Dictionary = report.groups
	for kind: String in groups:
		var group: Dictionary = groups[kind]
		var cases: Array = group.cases
		var summary_row: Dictionary = group.summary
		lines.append_array(_group(kind, cases, summary_row))
	return "\n".join(PackedStringArray(lines)) + "\n"


static func _group(kind: String, cases: Array, s: Dictionary) -> Array[String]:
	var lines: Array[String] = [
		"",
		"## %s x 4" % kind,
		"",
		"| seed | ram tick | dealt hp | dead | clear_k | left | walk ticks | contacts | taken hp |",
		"|---|---|---|---|---|---|---|---|---|",
	]
	for row: Dictionary in cases:
		var cells: Array = [
			row.seed,
			row.get("ram_tick", -1),
			row.get("damage_dealt", 0.0),
			row.get("dead", 0),
			row.get("clear_k", 0.0),
			row.get("left", 0),
			row.get("walk_ticks", 0),
			row.get("contacts", 0),
			row.get("damage_taken", 0.0),
		]
		lines.append("| %d | %d | %s | %d | %.3f | %d | %d | %d | %s |" % cells)
	lines.append("")
	lines.append(_tail(s))
	return lines


static func _tail(s: Dictionary) -> String:
	return (
		(
			"Summary: clear_k >= %.2f in %d of %d; mean left %s of 4; walks untouched %d of %d;"
			+ " mean damage dealt %s hp a deploy; %d dead"
		)
		% [
			CLEAR_BAR,
			s.clear_cases,
			s.cases,
			s.mean_left,
			s.walks_untouched,
			s.cases,
			s.mean_damage_dealt,
			s.dead,
		]
	)
