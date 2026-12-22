class_name RouteSummary
extends RefCounted
## The road on the run-end card: goals met of the blocks taken, and the loudest one that was won.


static func rows(result: Dictionary) -> Array:
	var road: Array = result.get("route", []) if result.get("route") is Array else []
	var won: int = 0
	var best: Dictionary = {}
	for block: Dictionary in road:
		if block.get("won", false) != true:
			continue
		won += 1
		if best.is_empty() or _risk(block) > _risk(best):
			best = block
	var out: Array = []
	if road.is_empty():
		return out
	out.append(Loc.t(&"ROUTE__END_GOALS", {"won": won, "all": road.size()}))
	if not best.is_empty():
		var place: String = Loc.t(StringName("ROUTE__PLACE__" + str(best["place"]).to_upper()))
		out.append(Loc.t(&"ROUTE__END_LOUDEST", {"place": place, "risk": _risk(best)}))
	return out


static func _risk(block: Dictionary) -> int:
	return str(block.get("risk", 0)).to_int()
