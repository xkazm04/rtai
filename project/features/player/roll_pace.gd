class_name RollPace
extends RefCounted
## n44 roll: how a dodge spreads its distance over its ticks (rivet_motion.json roll.pace): one
## weight a tick, scaled so the whole is still roll_m in roll_ticks. The first row whose flag is on
## counts; without one the roll eases out from its first tick, as it always did.

var _share: PackedFloat32Array = []


## The pace the launch flags ask for, null = the old ease-out. `ticks`: the roll's own.
static func of(t: DataTable, roll: Dictionary, ticks: int) -> RollPace:
	if not roll.has("pace"):
		return null
	for row: Dictionary in t.array(roll, "pace"):
		var weights: Array = t.array(row, "weights")
		if LaunchArgs.on(t.text(row, "flag")) and weights.size() == ticks:
			return RollPace.new(weights)
	return null


func _init(weights: Array) -> void:
	var sum: float = 0.0
	for w: float in weights:
		sum += w
	for w: float in weights:
		@warning_ignore("return_value_discarded")
		_share.append(w / sum)


## The share of the distance roll tick `k` covers.
func share(k: int) -> float:
	return _share[k]


## The same from `pace`, or from the old ease-out f(u) = 1 - (1 - u)^2 without one.
static func share_of(pace: RollPace, k: int, ticks: int) -> float:
	if pace != null:
		return pace.share(k)
	var u0: float = float(k) / float(ticks)
	var u1: float = float(k + 1) / float(ticks)
	return (1.0 - u0) * (1.0 - u0) - (1.0 - u1) * (1.0 - u1)
