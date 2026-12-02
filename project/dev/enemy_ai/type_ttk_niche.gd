class_name TypeTtkNiche
extends RefCounted
## wk03 CB-01: the weapon niche table of a `gtai.ttk/1` report: per robot and face the fastest
## weapon (the best grant) and the runner-up, then every weapon that another single weapon beats
## or ties on all ten robot cells and beats on at least one (dominated). A timeout counts as the
## limit, so two weapons that both time out tie.


## The markdown lines: the best-grant table, then the dominated list.
static func lines(report: Dictionary) -> Array[String]:
	var out: Array[String] = [
		"| robot | face | best | s | runner-up | s |",
		"|---|---|---|---:|---|---:|",
	]
	var weapons: Array[String] = _weapons(report)
	for k: String in TypeTtkBars.ROBOTS:
		for f: String in ["front", "rear"]:
			var ranked: Array = _ranked(report, weapons, k, f)
			var a: Array = ranked[0]
			var b: Array = ranked[1] if ranked.size() > 1 else ["-", 0.0]
			out.append("| %s | %s | %s | %.2f | %s | %.2f |" % [k, f, a[0], a[1], b[0], b[1]])
	out.append("")
	var dominated: Dictionary = dominated_by(report)
	if dominated.is_empty():
		out.append("No weapon is dominated on every robot cell.")
	for w: String in dominated:
		out.append("- %s is dominated by %s on all 10 robot cells" % [w, dominated[w]])
	return out


## weapon -> the first weapon (report order) at least as fast on every robot cell and faster on one.
static func dominated_by(report: Dictionary) -> Dictionary:
	var weapons: Array[String] = _weapons(report)
	var grid: Dictionary[String, PackedFloat64Array] = {}
	for w: String in weapons:
		var cells: Array[float] = []
		for k: String in TypeTtkBars.ROBOTS:
			for f: String in ["front", "rear"]:
				cells.append(TypeTtkS2.sec(TypeTtkS2.row(report.rows, w, k, f), report))
		grid[w] = PackedFloat64Array(cells)
	var out: Dictionary = {}
	for w: String in weapons:
		for v: String in weapons:
			if v != w and _beats(grid[v], grid[w]):
				out[w] = v
				break
	return out


static func _beats(a: PackedFloat64Array, b: PackedFloat64Array) -> bool:
	var strictly: bool = false
	for i: int in a.size():
		if a[i] > b[i]:
			return false
		strictly = strictly or a[i] < b[i]
	return strictly


static func _ranked(report: Dictionary, weapons: Array[String], k: String, f: String) -> Array:
	var out: Array = []
	for i: int in weapons.size():
		var w: String = weapons[i]
		out.append([w, TypeTtkS2.sec(TypeTtkS2.row(report.rows, w, k, f), report), i])
	out.sort_custom(
		func(x: Array, y: Array) -> bool:
			var xs: float = x[1]
			var ys: float = y[1]
			var xi: int = x[2]
			var yi: int = y[2]
			return xs < ys or (xs == ys and xi < yi)
	)
	return out


static func _weapons(report: Dictionary) -> Array[String]:
	var out: Array[String] = []
	for r: Dictionary in report.rows:
		if not out.has(str(r.weapon)):
			out.append(str(r.weapon))
	return out
