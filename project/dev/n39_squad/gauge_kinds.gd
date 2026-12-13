extends RefCounted
## n39 squad gauge, per enemy kind: armed ticks, rounds, rounds with a mate on the line, in-sight
## ticks and the idle ones among them. It says WHICH kind still shoots through its mates or stands.

var _rows: Dictionary[StringName, Dictionary] = {}


func add(kind: StringName, key: String, n: int = 1) -> void:
	if not _rows.has(kind):
		_rows[kind] = {"armed": 0, "rounds": 0, "through": 0, "sight": 0, "idle": 0}
	_rows[kind][key] += n


func to_dict() -> Dictionary:
	var out: Dictionary = {}
	for kind: StringName in _rows:
		var row: Dictionary = _rows[kind].duplicate()
		var rounds: int = row["rounds"]
		var through: int = row["through"]
		var sight: int = row["sight"]
		var idle: int = row["idle"]
		row["through_share"] = snappedf(float(through) / rounds, 0.001) if rounds > 0 else 0.0
		row["idle_share"] = snappedf(float(idle) / sight, 0.001) if sight > 0 else 0.0
		out[String(kind)] = row
	return out
