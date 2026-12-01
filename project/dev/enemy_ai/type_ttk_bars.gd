class_name TypeTtkBars
extends RefCounted
## n35 types: the T4 bars over a `gtai.ttk/1` report, and its markdown matrix. A censored median
## (timeout) counts as the limit, so a ratio against it is a lower bound.

const ROBOTS: Array[String] = [
	"robot_thug", "robot_gunner", "sentry_turret", "shield_robot", "war_machine"
]
const ARMOURED: Array[String] = ["sentry_turret", "shield_robot", "war_machine"]
const MELEE: Array[String] = ["claw", "chainsaw", "electro_baton", "katana", "plasma_sword"]
const LIGHT_GUNS: Array[String] = ["pistol", "machine_pistol"]


static func markdown(
	report: Dictionary, weapons: Array[StringName], kinds: Array[StringName]
) -> String:
	var limit: float = report.limit_s
	var lines: Array[String] = [
		"# n35 types: TTK matrix",
		"",
		(
			"Median seconds to kill over %d paired seeds (FoeTtkTrial: guns at 8 m, melee at its"
			% report.seeds
		),
		(
			"shortest reach, held trigger), `--damage-types` off -> on. `-` = timeout (%.0f s)."
			% limit
		),
		"",
	]
	lines.append_array(bars(report))
	var rows_on: Array = report.rows
	var rows_off: Array = report.get("rows_off", [])
	for kind: StringName in kinds:
		lines.append_array(
			["", "## %s" % kind, "", "| weapon | type | front | rear |", "|---|---|---:|---:|"]
		)
		for w: StringName in weapons:
			var cells: Array[String] = []
			for face: String in ["front", "rear"]:
				var off: Variant = cell(rows_off, w, kind, face)
				var on: Variant = cell(rows_on, w, kind, face)
				cells.append("%s -> %s" % [_s(off), _s(on)])
			lines.append(
				"| %s | %s | %s | %s |" % [w, DamageTypes.of_weapon(w), cells[0], cells[1]]
			)
	return "\n".join(lines) + "\n"


## The bar lines (PASS / MISS with the numbers) for the "on" rows.
static func bars(report: Dictionary) -> Array[String]:
	var rows: Array = report.rows
	var limit: float = report.limit_s
	var out: Array[String] = ["## Bars (on)", ""]
	for kind: String in ROBOTS:
		for face: String in ["front", "rear"]:
			var per: Dictionary = by_type(rows, kind, face, limit)
			if per.is_empty():
				continue
			var best: float = per.values().min()
			var worst: float = per.values().max()
			var text: String = "%s %s best type %s <= worst %s / 2.5"
			out.append(
				_bar(text % [kind, face, _t(per, best), _t(per, worst)], best <= worst / 2.5)
			)
	out.append_array(_counter_bars(rows, limit))
	return out


static func _counter_bars(rows: Array, limit: float) -> Array[String]:
	var out: Array[String] = []
	var shield: float = minf(
		_v(rows, "plasma_sword", "shield_robot", "front", limit),
		_v(rows, "chainsaw", "shield_robot", "front", limit)
	)
	var text: String = "shield_robot front with plasma sword or chainsaw %.2f s <= 3 s"
	out.append(_bar(text % shield, shield <= 3.0))
	for face: String in ["front", "rear"]:
		var saw: float = _v(rows, "chainsaw", "war_machine", face, limit)
		var claw: float = _v(rows, "claw", "war_machine", face, limit)
		text = "war_machine %s chainsaw %.2f s <= claw %.2f / 2"
		out.append(_bar(text % [face, saw, claw], saw <= claw / 2.0))
	for kind: String in ARMOURED:
		var blade: float = limit
		for m: String in MELEE:
			blade = minf(blade, _v(rows, m, kind, "front", limit))
		for gun: String in LIGHT_GUNS:
			var g: float = _v(rows, gun, kind, "front", limit)
			text = "%s front %s %.2f s >= 2 x counter blade %.2f s"
			out.append(_bar(text % [kind, gun, g, blade], g >= 2.0 * blade))
	return out


## Per damage type, the fastest median of any weapon of that type on `kind` / `face`.
static func by_type(rows: Array, kind: String, face: String, limit: float) -> Dictionary:
	var per: Dictionary = {}
	for r: Dictionary in rows:
		if r.kind != kind or r.face != face or r.type == "":
			continue
		var s: float = limit if r.median_s == null else _num(r.median_s)
		per[r.type] = minf(_num(per.get(r.type, INF)), s)
	return per


static func cell(rows: Array, weapon: StringName, kind: StringName, face: String) -> Variant:
	for r: Dictionary in rows:
		if r.weapon == String(weapon) and r.kind == String(kind) and r.face == face:
			return r.median_s
	return "n/a"


static func _v(rows: Array, weapon: String, kind: String, face: String, limit: float) -> float:
	var c: Variant = cell(rows, StringName(weapon), StringName(kind), face)
	return limit if c == null or c is String else _num(c)


static func _t(per: Dictionary, s: float) -> String:
	for t: Variant in per:
		if per[t] == s:
			return "%s %.2f s" % [t, s]
	return "%.2f s" % s


static func _s(v: Variant) -> String:
	if v == null:
		return "-"
	return v if v is String else "%.2f" % _num(v)


static func _bar(text: String, ok: bool) -> String:
	return "- %s %s" % ["PASS" if ok else "MISS", text]


static func _num(v: Variant) -> float:
	var x: float = v
	return x
