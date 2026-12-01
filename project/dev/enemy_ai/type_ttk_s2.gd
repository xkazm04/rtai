class_name TypeTtkS2
extends RefCounted
## wk03 CB-01: the n36 soften S2 bars in the tool (they lived in evidence/n36/soften/bars.mjs),
## two report-only checks and the weapon niche table, over a `gtai.ttk/1` report (`rows` = the
## arm judged, `rows_off` = types off) and an optional base report (the n35 types-on rows).
## Light guns are the weapons.json `hit_class` light rows the report holds; a counter is the
## fastest non-light weapon of the report on that robot face. A timeout counts as the limit.

const ROBOTS: Array[String] = TypeTtkBars.ROBOTS
const ARMOURED: Array[String] = TypeTtkBars.ARMOURED
## The S2 counters soften froze (robot, weapon): within 10 % of the base.
const COUNTERS: Array[Array] = [
	["shield_robot", "plasma_sword"],
	["shield_robot", "ray_gun"],
	["shield_robot", "plasma_rifle"],
	["war_machine", "chainsaw"],
	["sentry_turret", "chainsaw"],
]
const PISTOL_BAR_S: float = 12.0
## Report-only: flanking pays when a light gun's rear is at most this share of its front.
const FLANK_MAX: float = 0.6
## Report-only: the fastest light gun on an armoured front is at least this many counters.
const COUNTER_MIN: float = 3.0


## The printed page: the S2 bars (only with a `base`), the report-only checks, the niche table.
static func page(report: Dictionary, base: Dictionary) -> Array[String]:
	var out: Array[String] = ["## S2 bars", ""]
	if base.is_empty():
		out.append("(no base report: S2 bars skipped)")
	else:
		out.append_array(bars(report, base))
	out.append_array(["", "## Checks (report only)", ""])
	out.append_array(checks(report))
	out.append_array(["", "## Weapon niches", ""])
	out.append_array(TypeTtkNiche.lines(report))
	return out


## The weapons of `report` whose weapons.json row is hit_class light, in report order.
static func light_guns(report: Dictionary) -> Array[String]:
	var out: Array[String] = []
	var table: WeaponTable = WeaponTable.shipped()
	for r: Dictionary in report.rows:
		var spec: WeaponSpec = table.weapons.get(StringName(str(r.weapon)))
		if spec != null and spec.hit_class == &"light" and not out.has(str(r.weapon)):
			out.append(str(r.weapon))
	return out


## The 42 S2 lines of evidence/n36/soften/bars.md (PASS / MISS), `base` = the n35 report.
static func bars(report: Dictionary, base: Dictionary) -> Array[String]:
	var out: Array[String] = []
	var rows: Array = report.rows
	var light: Array[String] = light_guns(report)
	for k: String in ROBOTS:
		for w: String in light:
			var r: Variant = row(rows, w, k, "front")
			out.append(
				_bar(r != null and r.median_s != null, "%s front %s kills (%s s)" % [k, w, _f(r)])
			)
	for k: String in ROBOTS:
		var r: Variant = row(rows, "pistol", k, "front")
		var s: float = sec(r, report)
		out.append(_bar(s <= PISTOL_BAR_S, "%s front pistol %s s <= 12 s" % [k, _f(r)]))
	out.append_array(_types(report))
	out.append_array(_counters(report, base))
	out.append_array(_moved(report, base, light))
	return out


static func _types(report: Dictionary) -> Array[String]:
	var out: Array[String] = []
	for k: String in ROBOTS:
		for f: String in ["front", "rear"]:
			var per: Dictionary = {}
			for r: Dictionary in report.rows:
				if r.kind == k and r.face == f and str(r.type) != "":
					var was: float = per.get(r.type, INF)
					per[r.type] = minf(was, sec(r, report))
			var best: float = per.values().min()
			var worst: float = per.values().max()
			var text: String = "%s %s best type %s %.2f s <= worst %s %.2f / 2.5"
			var names: Array = [per.find_key(best), per.find_key(worst)]
			out.append(_bar(best <= worst / 2.5, text % [k, f, names[0], best, names[1], worst]))
	return out


static func _counters(report: Dictionary, base: Dictionary) -> Array[String]:
	var out: Array[String] = []
	for pair: Array in COUNTERS:
		for f: String in ["front", "rear"]:
			var a: float = sec(row(base.rows, pair[1], pair[0], f), base)
			var b: float = sec(row(report.rows, pair[1], pair[0], f), report)
			var text: String = "%s %s counter %s %.2f -> %.2f s (within 10 %%)"
			out.append(_bar(absf(b - a) <= 0.1 * a + 1e-9, text % [pair[0], f, pair[1], a, b]))
	return out


static func _moved(report: Dictionary, base: Dictionary, light: Array[String]) -> Array[String]:
	var moved: int = 0
	var others: int = 0
	for r: Dictionary in report.rows:
		var b: Variant = row(base.rows, r.weapon, r.kind, r.face)
		if b == null or b.median_s != r.median_s:
			moved += 1
			if not (light.has(str(r.weapon)) and ARMOURED.has(str(r.kind))):
				others += 1
	var text: String = "only light guns on armoured robots moved (%d rows moved, %d others)"
	var same: bool = true
	for r: Dictionary in report.get("rows_off", []):
		var b: Variant = row(base.get("rows_off", []), r.weapon, r.kind, r.face)
		same = same and b != null and b.median_s == r.median_s
	return [
		_bar(others == 0, text % [moved, others]),
		_bar(same, "types-off rows identical to the base")
	]


## Report-only (CHECK ok / CHECK over): light-gun rear <= FLANK_MAX x front, and the fastest light
## gun on each armoured front >= COUNTER_MIN x that front's counter.
static func checks(report: Dictionary) -> Array[String]:
	var out: Array[String] = []
	var light: Array[String] = light_guns(report)
	for k: String in ARMOURED:
		for w: String in light:
			var front: float = sec(row(report.rows, w, k, "front"), report)
			var rear: float = sec(row(report.rows, w, k, "rear"), report)
			var text: String = "%s %s flank: rear %.2f s = %.2f x front %.2f s (<= %.1f)"
			var ratio: float = rear / maxf(front, 0.001)
			out.append(_check(ratio <= FLANK_MAX, text % [k, w, rear, ratio, front, FLANK_MAX]))
		var fast: Array = _fastest(report, k, "front", light, true)
		var counter: Array = _fastest(report, k, "front", light, false)
		var fast_s: float = fast[1]
		var counter_s: float = counter[1]
		var r: float = fast_s / maxf(counter_s, 0.001)
		var line: String = "%s front fastest light %s %.2f s = %.2f x counter %s %.2f s (>= %.1f)"
		out.append(
			_check(
				r >= COUNTER_MIN,
				line % [k, fast[0], fast[1], r, counter[0], counter[1], COUNTER_MIN]
			)
		)
	return out


## [weapon, seconds] of the fastest weapon on `kind` / `face` among the light guns (`light_only`)
## or among every other weapon of the report.
static func _fastest(
	report: Dictionary, kind: String, face: String, light: Array[String], light_only: bool
) -> Array:
	var best: Array = ["-", INF]
	for r: Dictionary in report.rows:
		if r.kind != kind or r.face != face or light.has(str(r.weapon)) != light_only:
			continue
		var s: float = sec(r, report)
		var best_s: float = best[1]
		if s < best_s:
			best = [str(r.weapon), s]
	return best


static func row(rows: Variant, weapon: Variant, kind: Variant, face: Variant) -> Variant:
	var list: Array = rows if rows is Array else []
	for r: Dictionary in list:
		if r.weapon == str(weapon) and r.kind == str(kind) and r.face == str(face):
			return r
	return null


static func sec(r: Variant, report: Dictionary) -> float:
	var limit: float = report.limit_s
	if r == null or r.median_s == null:
		return limit
	var s: float = r.median_s
	return s


static func _f(r: Variant) -> String:
	if r == null:
		return "n/a"
	if r.median_s == null:
		return "timeout"
	var s: float = r.median_s
	return "%.2f" % s


static func _bar(ok: bool, text: String) -> String:
	return "- %s %s" % ["PASS" if ok else "MISS", text]


static func _check(ok: bool, text: String) -> String:
	return "- CHECK %s %s" % ["ok" if ok else "over", text]
