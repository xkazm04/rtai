class_name FootHuntTally
extends RefCounted
## n45 foot-hunt (dev): what the officers on foot who have Rivet in sight do, ten times a second,
## those of the city sim and those of the fight pocket alike. Reads, never steers.
##   idle    at least two of them are within NEAR_M and see him or saw him SEEN_TICKS ago, nobody is
##           at him (AT_HIM_M), and in PAST looks (3 s) none came COME_M nearer or moved PLACE_M;
##           by cause
##   heap    two of them less than half a metre apart (pair seconds; FootHuntMarks), by kind: s the
##           city's, p the pocket's
##   wait    two or more see him, none nearer than WAIT_M, the pocket shut
##   away    one who sees him faces more than 60 degrees off him; `away_run` those at a run
##   cooled  the wanted level fell though a round was fired at him within SEEN_TICKS

const EVERY: int = 6
const DT: float = 0.1
const NEAR_M: float = 25.0
const AT_HIM_M: float = 5.0
const SEEN_TICKS: int = 120
const PAST: int = 30
const COME_M: float = 2.0
const PLACE_M: float = 3.0
const WAIT_M: float = 10.0
const RUN_MPS: float = 2.0

var city: CitySystem = null
var stage: RoamStage = null
var heat: CityHeat = null
var watch: bool = false
var lines: PackedStringArray = []
var marks: FootHuntMarks = FootHuntMarks.new()
var idle: Dictionary[String, float] = {}
var idle_longest: float = 0.0
var wait_s: float = 0.0
var away_s: float = 0.0
var away_run_s: float = 0.0
var sees_s: float = 0.0
var hunted_s: float = 0.0
var near_s: float = 0.0
var pocket_s: float = 0.0
var first_at_him: float = -1.0
var cooled: int = 0
var fell: int = 0
var hp_lost: float = 0.0
var _idle_now: float = 0.0
var _past: Dictionary[String, PackedVector2Array] = {}
var _seen_at: Dictionary[String, int] = {}
var _level: int = 0
var _deaths: int = 0


func find(world: World) -> void:
	for sys: WorldSystem in world.loop()._systems:
		city = sys as CitySystem if sys is CitySystem else city
		stage = sys as RoamStage if sys is RoamStage else stage
		heat = sys as CityHeat if sys is CityHeat else heat
	@warning_ignore("return_value_discarded")
	stage.arena.damaged.connect(_on_damaged)


func _on_damaged(h: Fighter, amount: float, _w: StringName, _at: Vector2, _k: float) -> void:
	hp_lost += amount if h == stage.arena.rivet else 0.0


func see(tick: int) -> void:
	var snap: PackedFloat64Array = city.sim.snapshot()
	marks.guns(stage, snap, tick)
	var lv: int = heat.meter.level
	if lv < _level and _deaths == stage.deaths:
		fell += 1
		cooled += 1 if tick - marks.fired_at <= SEEN_TICKS else 0
	_level = lv
	_deaths = stage.deaths
	if tick % EVERY != 0:
		return
	if lv < 1 or not stage.arena.rivet.alive():
		_idle_now = 0.0
		return
	hunted_s += DT
	pocket_s += DT if stage.pocket.open else 0.0
	_look(_officers(snap), tick)


## Every standing officer within NEAR_M: [name, place, heading, speed].
func _officers(snap: PackedFloat64Array) -> Array[Array]:
	var out: Array[Array] = []
	var at: Vector2 = stage.arena.rivet.pos
	for r: int in range(0, snap.size() - SimConst.SNAP_STRIDE + 1, SimConst.SNAP_STRIDE):
		if snap[r] >= SimConst.SNAP_PROJ_BASE:
			break
		var up: bool = not int(snap[r + 2]) in [SimConst.M_DEAD, SimConst.M_DOWN]
		var p: Vector2 = Vector2(snap[r + 4], snap[r + 5])
		if int(snap[r + 1]) == SimConst.K_COP and up and p.distance_to(at) <= NEAR_M:
			out.append(["s%d" % int(snap[r]), p, Vector2(snap[r + 6], snap[r + 7]), snap[r + 8]])
	for h: Fighter in stage.pocket.members():
		if h.alive() and h.pos.distance_to(at) <= NEAR_M:
			var was: PackedVector2Array = _past.get("p%d" % h.id, PackedVector2Array())
			var v: float = h.pos.distance_to(was[-1]) / DT if not was.is_empty() else 0.0
			out.append(["p%d" % h.id, h.pos, h.facing, v])
	return out


func _look(men: Array[Array], tick: int) -> void:
	var at: Vector2 = stage.arena.rivet.pos
	var still: bool = true
	var nearest: float = INF
	var who: Array[Array] = []
	var past: Dictionary[String, PackedVector2Array] = {}
	for m: Array in men:
		var id: String = m[0]
		var p: Vector2 = m[1]
		var way: PackedVector2Array = _past.get(id, PackedVector2Array())
		if not way.is_empty() and way[-1].distance_to(p) > PLACE_M:
			way = PackedVector2Array()
		var sees: bool = city.sim.sight(p.x, p.y, at.x, at.y)
		_seen_at[id] = tick if sees else _seen_at.get(id, -10000)
		if tick - _seen_at[id] <= SEEN_TICKS:
			who.append(m)
			nearest = minf(nearest, p.distance_to(at))
			still = still and way.size() >= PAST and not _moves(way[0], p, at)
			if sees:
				_facing(m, at)
		@warning_ignore("return_value_discarded")
		way.append(p)
		past[id] = way.slice(maxi(0, way.size() - PAST))
	_past = past
	marks.pairs(who)
	near_s += DT if who.size() >= 2 else 0.0
	var waits: bool = who.size() >= 2 and nearest > WAIT_M and not stage.pocket.open
	wait_s += DT if waits else 0.0
	if nearest <= AT_HIM_M and first_at_him < 0.0:
		first_at_him = hunted_s
	var idles: bool = who.size() >= 2 and still and nearest > AT_HIM_M
	_idle_now = _idle_now + DT if idles else 0.0
	idle_longest = maxf(idle_longest, _idle_now)
	if idles:
		var why: String = _cause(at)
		idle[why] = idle.get(why, 0.0) + DT
	if watch and tick % 30 == 0:
		_line(tick, who, nearest, idles)


static func _moves(was: Vector2, p: Vector2, at: Vector2) -> bool:
	return was.distance_to(at) - p.distance_to(at) >= COME_M or was.distance_to(p) >= PLACE_M


func _facing(m: Array, at: Vector2) -> void:
	var p: Vector2 = m[1]
	var face: Vector2 = m[2]
	var v: float = m[3]
	sees_s += DT
	if face.normalized().dot((at - p).normalized()) < 0.5:
		away_s += DT if v <= RUN_MPS else 0.0
		away_run_s += DT if v > RUN_MPS else 0.0


## Why nobody comes: they fight him from the pocket; the ladder has called them off; the point they
## were sent to is not where he is; none of these.
func _cause(at: Vector2) -> String:
	if stage.pocket.open:
		return "pocket"
	if city.sim.flow_stats()[SimConst.FS_ENGAGED] == 0:
		return "called_off"
	return "old_point" if heat.last_seen.distance_to(at) > 3.0 else "other"


func _line(tick: int, who: Array[Array], nearest: float, idles: bool) -> void:
	var where: String = "pocket" if stage.pocket.open else "-"
	var text: String = "%.1f lv%d %s" % [tick / 60.0, _level, where]
	text += (
		" point %.1f near %.1f%s hp %.0f |"
		% [
			heat.last_seen.distance_to(stage.arena.rivet.pos),
			nearest,
			" IDLE" if idles else "",
			stage.arena.rivet.hp
		]
	)
	for m: Array in who:
		var p: Vector2 = m[1]
		text += " %s %.1f v%.1f" % [m[0], p.distance_to(stage.arena.rivet.pos), m[3]]
	@warning_ignore("return_value_discarded")
	lines.append(text)


func to_dict() -> Dictionary:
	var out: Dictionary = {"idle": {}, "falls": stage.deaths, "kills": stage.arena.kills}
	for why: String in idle:
		out["idle"][why] = snappedf(idle[why], 0.1)
	for k: String in [
		"idle_longest",
		"wait_s",
		"away_s",
		"away_run_s",
		"sees_s",
		"hunted_s",
		"near_s",
		"pocket_s",
		"first_at_him",
		"hp_lost"
	]:
		var v: float = get(k)
		out[k] = snappedf(v, 0.1)
	out.merge({"cooled": cooled, "fell": fell, "rounds": marks.rounds, "heap_by": marks.heap_by})
	out.merge({"heap_s": snappedf(marks.heap_s, 0.1), "heaps": marks.heaps.size()})
	if watch:
		out["watch"] = lines
	return out
