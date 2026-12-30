class_name DoctorFinding
extends RefCounted
## One fault at one place: seen once or a hundred times, it is one line of the report.

var rule: StringName = &""
## Who is in it, sorted ("traffic 12+kerb 1042.0,880.5").
var key: String = ""
var what: String = ""
var place: Vector2 = Vector2.ZERO
## Where it was seen last, and how far (m) inside the picture's edge its still was taken.
var now: Vector2 = Vector2.ZERO
var margin_m: float = -INF
var tick: int = 0
var last_tick: int = 0
var times: int = 1
## 0 (nobody would mind) to 100 (nobody would miss it).
var bad: int = 0
## The still shows the picture before beside the picture after.
var pair: bool = false
var radius_m: float = 2.5
var still: Image = null


func to_dict(file: String) -> Dictionary:
	return {
		"rule": rule,
		"key": key,
		"what": what,
		"place": [snappedf(place.x, 0.1), snappedf(place.y, 0.1)],
		"tick": tick,
		"last_tick": last_tick,
		"times": times,
		"bad": bad,
		"still": file,
	}
