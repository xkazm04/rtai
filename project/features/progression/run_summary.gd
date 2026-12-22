class_name RunSummary
extends RefCounted
## wk 02 CL-12: area 02's lines on the run-end card (area 06's ResultsPage.extra_rows): scrap
## earned and spent when the run had a purse, and with --meta the salvage banked, the best
## wave and what the workshop now sells. A model only: no UI code.

static var last_banked: int = 0


static func install() -> void:
	ResultsPage.extra_rows = rows


## The lines for a finished run's `result`.
static func rows(result: Dictionary) -> Array:
	var out: Array = RouteSummary.rows(result)  # n43 run
	var purse: Dictionary = result.get("purse", {}) if result.get("purse") is Dictionary else {}
	if not purse.is_empty():
		var args: Dictionary = {"earned": purse.get("earned", 0), "spent": purse.get("spent", 0)}
		out.append(Loc.t(&"PROGRESS__SCRAP_LINE", args))
	var book: ProgressLedger = RunMeta.ledger()
	if book == null:
		return out
	var mode: String = str(result.get("mode", "gauntlet"))
	out.append(Loc.t(&"PROGRESS__SALVAGE_LINE", {"banked": last_banked, "total": book.salvage}))
	out.append(Loc.t(&"PROGRESS__BEST_LINE", {"wave": book.best_wave.get(mode, 0)}))
	var can: Array[String] = UnlockLadder.shipped().affordable(book)
	if not can.is_empty():
		var names: PackedStringArray = []
		for id: String in can:
			@warning_ignore("return_value_discarded")
			names.append(Loc.t(StringName("PROGRESS__ROW__" + id.to_upper())))
		out.append(Loc.t(&"PROGRESS__AFFORDABLE_LINE", {"rows": ", ".join(names)}))
	return out
