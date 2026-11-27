class_name GhostN32KillTable
extends RefCounted
## n32 ghost call 01 (dev only): the kill log folded into the two tables of the report: per ghost
## weapon kills and the share drawn generic, per Rivet weapon kills per played row.

## The ghost weapons (deploy kills and the forms' own attacks); every other weapon is Rivet's.
const GHOST: Dictionary = {
	"stomp": "tonnage stomp",
	"stomp_wave": "tonnage stomp_wave",
	"ram": "tonnage ram",
	"deploy_ohm": "ohm",
	"ohm_bolt": "ohm bolt",
	"deploy_kerf": "kerf",
	"kerf_slice": "kerf slice",
	"deploy_dent": "dent",
	"dent_blast": "dent blast",
	"dent_car": "dent car",
}


## {"ghosts": {label: {kills, generic, rows}}, "rivet": {weapon: {row: n}}} over every seed.
static func fold(seeds: Array) -> Dictionary:
	var ghosts: Dictionary = {}
	var rivet: Dictionary = {}
	for s: Dictionary in seeds:
		var kills: Array = s.get("kills", [])
		for k: Dictionary in kills:
			var weapon: String = k.weapon
			var row: String = k.row
			if GHOST.has(weapon):
				var fresh: Dictionary = {"kills": 0, "generic": 0, "rows": {}}
				var g: Dictionary = ghosts.get_or_add(GHOST[weapon], fresh)
				_bump(g, "kills")
				_bump(g, "rivet_form %s" % k.get("form", "?"))  # base = a deploy, else the form
				if row == GhostN32KillLog.GENERIC:
					_bump(g, "generic")
					if not k.get("human", true):  # a machine victim: no human row can play
						_bump(g, "generic_machine")
				var rows: Dictionary = g.rows
				_bump(rows, row)
			else:
				var w: Dictionary = rivet.get_or_add(weapon, {})
				_bump(w, row)
	return {"ghosts": ghosts, "rivet": rivet}


static func _bump(counts: Dictionary, key: String) -> void:
	var n: int = counts.get(key, 0)
	counts[key] = n + 1


static func markdown(report: Dictionary) -> String:
	var t: Dictionary = report.totals
	var cells: Array = [report.seeds_run, report.profile, report.waves, report.tick_cap]
	cells.append_array([report.fit, report.wall_s])
	var head: String = (
		"Seeds %s, profile %s, waves cap %d, tick cap %d, fit %s, wall %.1f s." % cells
	)
	var lines: Array[String] = ["# n32 ghost 01 kill styles (%s)" % report.label, "", head]
	var ghosts: Dictionary = t.ghosts
	var rivet: Dictionary = t.rivet
	var rows: Array = report.rows
	lines.append_array(_ghosts(ghosts))
	lines.append_array(_rivet(rivet))
	lines.append_array(_seeds(rows))
	return "\n".join(lines) + "\n"


static func _ghosts(ghosts: Dictionary) -> Array[String]:
	var lines: Array[String] = ["", "## Ghost kills", ""]
	lines.append("| ghost weapon | kills | generic | generic on machines | % generic | rows |")
	lines.append("|---|---:|---:|---:|---:|---|")
	for label: String in _sorted(ghosts.keys()):
		var g: Dictionary = ghosts[label]
		var kills: int = g.kills
		var generic: int = g.generic
		var machine: int = g.get("generic_machine", 0)
		var rows: Dictionary = g.rows
		var pct: float = 100.0 * generic / maxi(1, kills)
		var cells: Array = [label, kills, generic, machine, pct, _rows(rows)]
		lines.append("| %s | %d | %d | %d | %.0f %% | %s |" % cells)
	return lines


static func _rivet(rivet: Dictionary) -> Array[String]:
	var lines: Array[String] = ["", "## Rivet weapon kills per row", ""]
	lines.append_array(["| weapon | row | kills |", "|---|---|---:|"])
	for weapon: String in _sorted(rivet.keys()):
		var w: Dictionary = rivet[weapon]
		for row: String in _sorted(w.keys()):
			lines.append("| %s | %s | %d |" % [weapon, row, w[row]])
	return lines


static func _seeds(seeds: Array) -> Array[String]:
	var lines: Array[String] = ["", "## Seeds", ""]
	lines.append_array(["| seed | ticks | wave | done | kills |", "|---:|---:|---:|---|---:|"])
	for s: Dictionary in seeds:
		var kills: Array = s.get("kills", [])
		var cells: Array = [s.seed, s.get("ticks", 0), s.get("wave", 0), str(s.get("done", false))]
		cells.append(kills.size())
		lines.append("| %d | %d | %d | %s | %d |" % cells)
	return lines


static func _rows(rows: Dictionary) -> String:
	var parts: Array[String] = []
	for row: String in _sorted(rows.keys()):
		parts.append("%s %d" % [row, rows[row]])
	return ", ".join(parts)


static func _sorted(keys: Array) -> Array[String]:
	var out: Array[String] = []
	for k: Variant in keys:
		out.append(str(k))
	out.sort()
	return out
