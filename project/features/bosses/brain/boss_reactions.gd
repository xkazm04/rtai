class_name BossReactions
extends RefCounted
## The instant layer of --boss-brain (bosses.json boss row `brain.reactions`): what Rivet's hands do
## THIS tick, answered with a move of the boss now, where BossHabits answers multi-second averages
## (habits stay the slow layer; a reaction never replaces them). A row is a trigger -> a move:
##   on   windup (Rivet's hit is winding up with the boss in range_m), whiff (his swing ended
##        without a hit), reload, sprint (sprinting in, closing >= closing_mps), shoot (a shot left
##        his gun), low_hp (his health at or under hp_below).
##   move an attack row of the boss (any phase: pick one the boss really throws) that fits the
##        distance and is off its own cooldown; rows of one trigger are tried in order.
## A trigger is seen once per cooldown_s (so it cannot be farmed) and waits at most react_s for the
## boss to be free to start a tell (busy, or still turning to Rivet: BossBrainMoves); a tell's aim
## locks as always. Latency = ticks from the trigger seen to the tell begun, the number the feel
## gauge shows. A boss with no rows is untouched.

## `=off` keeps the brain without this layer (the before of the feel gauge); default on.
const FLAG: String = "--boss-reactions"
const ON: Array[StringName] = [&"windup", &"whiff", &"reload", &"sprint", &"shoot", &"low_hp"]
## A habit id (BossHabits.IDS) is also a trigger: it holds while that habit is at its floor, so a
## held habit is answered once per cooldown_s on top of the weights it already shifts.
const REACT_S: float = 0.6
const CLOSING_MPS: float = 3.0


class Row:
	extends RefCounted
	var on: StringName = &""
	var move: StringName = &""
	var range_m: float = 99.0
	var cooldown: int = 0
	var window: int = 0
	var hp_below: float = 0.0
	var closing: float = CLOSING_MPS
	var seen: int = -1
	var ready: int = 0


var rows: Array[Row] = []
var latencies: Array[int] = []
var fired: Dictionary[StringName, int] = {}
var missed: int = 0
## Misses by trigger (telemetry only; n38 kronk).
var missed_by: Dictionary[StringName, int] = {}


func _init(cfg: Dictionary = {}) -> void:
	var list: Variant = cfg.get("reactions")
	if not list is Array or LaunchArgs.value(FLAG) == "off":
		return
	for v: Variant in list:
		var d: Dictionary = v if v is Dictionary else {}
		var r: Row = Row.new()
		r.on = StringName(str(d.get("on", "")))
		r.move = StringName(str(d.get("move", "")))
		if not (r.on in ON or r.on in BossHabits.IDS) or r.move == &"":
			Log.warn("bosses", "reaction row skipped: %s" % str(d))
			continue
		r.range_m = BossAttack.opt(d, "range_m", 99.0)
		r.cooldown = BossAttack.ticks(BossAttack.opt(d, "cooldown_s", 3.0))
		r.window = BossAttack.ticks(BossAttack.opt(d, "react_s", REACT_S))
		r.hp_below = BossAttack.opt(d, "hp_below", 0.0)
		r.closing = BossAttack.opt(d, "closing_mps", CLOSING_MPS)
		rows.append(r)


## Every tick: sees the triggers (arming a row) and lets a waiting one expire.
func step(read: BossRead, now: int, habits: BossHabits = null) -> void:
	for r: Row in rows:
		if r.seen >= 0 and now - r.seen > r.window:
			r.seen = -1
			r.ready = now + r.cooldown
			missed += 1
			missed_by[r.on] = missed_by.get(r.on, 0) + 1
		if r.seen < 0 and now >= r.ready and holds(r, read, habits):
			r.seen = now


func holds(r: Row, read: BossRead, habits: BossHabits = null) -> bool:
	if r.on in BossHabits.IDS:
		return (
			habits != null
			and read.dist <= r.range_m
			and habits.level(r.on) >= habits.table.level_floor
		)
	var shows: Dictionary[StringName, bool] = {
		&"windup": read.winding,
		&"whiff": read.opening == &"whiff",
		&"reload": read.reloading,
		&"sprint": read.sprinting and read.closing >= r.closing,
		&"shoot": read.shooting,
		&"low_hp": read.hp_frac <= r.hp_below,
	}
	return read.dist <= r.range_m and shows.get(r.on, false)


## BossPicker: the move a seen trigger asks for, now, or null. Consumes the row.
func take(fight: BossFight, read: BossRead) -> BossAttack:
	var now: int = fight.now()
	for r: Row in rows:
		if r.seen < 0:
			continue
		var a: BossAttack = fight.spec.attacks.get(r.move)
		if (
			a == null
			or not BossTrackCheck.fits(fight, a, read.dist)
			or now < fight.ready_at.get(r.move, 0)
		):
			continue
		latencies.append(now - r.seen)
		fired[r.on] = fired.get(r.on, 0) + 1
		_spend(r, now)
		return a
	return null


## The trigger was answered: its cooldown starts, and the rows of the same trigger stand down (one
## answer per sighting, never a second one when the first blow ends).
func _spend(r: Row, now: int) -> void:
	for other: Row in rows:
		if other.on == r.on:
			other.seen = -1
			other.ready = now + other.cooldown


func telemetry() -> Dictionary:
	var sorted: Array[int] = latencies.duplicate()
	sorted.sort()
	var sum: int = 0
	for v: int in sorted:
		sum += v
	return {
		"instant_n": sorted.size(),
		"instant_missed": missed,
		"instant_mean_ticks": snappedf(float(sum) / float(maxi(sorted.size(), 1)), 0.1),
		"instant_p50_ticks": sorted[sorted.size() / 2] if not sorted.is_empty() else -1,
		"instant_by": fired.duplicate(),
		"instant_missed_by": missed_by.duplicate(),
	}


func write_state(out: StreamPeerBuffer) -> void:
	for r: Row in rows:
		out.put_32(r.seen)
		out.put_32(r.ready)
