class_name HeatLadder
extends RefCounted
## wk 02 CL-15/CL-16: heat ladder v2 for the city sandbox (`--heat-ladder=on`; off = n18's +1
## level per witnessed tick and the flat drain). Witnessed crimes add points (heat.json
## `ladder.crimes`); the level is the highest `level_at` the points reach (HeatMeter.set_level
## stays the one writer). Out of sight a level drains in `drain_s[level]` seconds, so level 3
## cools slower than level 1; when it drains the points fall to that level's threshold.
## With the search zone (`--heat-zone=on`, HeatZone) the drain runs at `inside_k` of its rate
## while Rivet is inside the zone. Ticks only (SIM-01); no randomness.

const FLAG: String = "--heat-ladder"
## Drain progress units per tick out of the zone (inside: inside_k of this).
const RATE: int = 100

static var mode: StringName = &""  # tests: &"on" / &"off" overrides the flag

var points: int = 0
var crimes: Dictionary = {}
var level_at: Array[int] = []
var drain_ticks: Array[int] = [0]
var search_r_m: Array[float] = [0.0]
var inside_k: float = 1.0
var _progress: int = 0


static func on() -> bool:
	return mode == &"on" if mode != &"" else LaunchArgs.value(FLAG) == "on"


static func shipped(path: String = HeatMeter.TABLE) -> HeatLadder:
	var ladder: HeatLadder = HeatLadder.new()
	var t: DataTable = DataTable.open(path, HeatMeter.SCHEMA)
	var row: Dictionary = t.object(t.raw, "ladder")
	ladder.crimes = t.object(row, "crimes")
	for v: Variant in t.array(row, "level_at"):
		ladder.level_at.append(GtsvContainer.as_int(v))
	ladder.drain_ticks = [0]
	for seconds: float in t.array(row, "drain_s"):
		ladder.drain_ticks.append(ceili(seconds * SimClock.TICK_RATE))
	ladder.search_r_m = [0.0]
	for metres: float in t.array(row, "search_r_m"):
		ladder.search_r_m.append(metres)
	ladder.inside_k = t.num(row, "inside_k")
	if not t.ok():
		Log.error("heat", str(t.errors()))
	return ladder


## The level `pts` points reach (0 below the first threshold).
func level_for(pts: int) -> int:
	var lv: int = 0
	for i: int in level_at.size():
		if pts >= level_at[i]:
			lv = i + 1
	return lv


## A witnessed crime: its points, and the level they reach (never lowered here).
func report(meter: HeatMeter, crime: StringName) -> void:
	var add: int = GtsvContainer.as_int(crimes.get(String(crime), 0))
	if add <= 0:
		return
	points += add
	var lv: int = mini(level_for(points), meter.max_level)
	if lv > meter.level:
		meter.set_level(lv)
		_progress = 0


## One tick: seen resets the drain; unseen it runs (at inside_k inside the search zone).
func step(meter: HeatMeter, seen: bool, inside_zone: bool) -> void:
	meter.dropped = false
	if meter.level == 0 or seen:
		_progress = 0
		return
	_progress += roundi(RATE * inside_k) if inside_zone else RATE
	var need: int = drain_ticks[mini(meter.level, drain_ticks.size() - 1)] * RATE
	if _progress < need:
		return
	_progress = 0
	meter.set_level(meter.level - 1)
	meter.dropped = true
	points = level_at[meter.level - 1] if meter.level > 0 else 0


## The search radius at `level` (m).
func radius(level: int) -> float:
	return search_r_m[clampi(level, 0, search_r_m.size() - 1)]


## Seconds out of sight and out of the zone until heat is 0 from `level`.
func seconds_to_cool(level: int) -> float:
	var total: int = 0
	for lv: int in range(1, level + 1):
		total += drain_ticks[mini(lv, drain_ticks.size() - 1)]
	return total * SimClock.TICK_DT


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(points)
	out.put_32(_progress)
