class_name RangeLog
extends RefCounted
## UX-11 (dev only): the shooting range's machine-readable read-out for area 03,
## `gtai.range-log/1` (range_log.schema.json). RangeDummies hands every settled post here once a
## tick: a hit row from the same fields the post's plate shows (damage, weapon, type, side, the
## effective / normal / poor read, lethal), a kill row with the engagement's time to kill and hit
## count, and a summary per weapon, kind and side (kills, TTK median and min, hits per kill, DPS,
## the reads). Written to `--range-log=<abs.json>`, from the pause row "Save log" and on exit.

const SCHEMA: String = "gtai.range-log/1"
const RATINGS: Dictionary[int, String] = {
	TypeHint.EFFECTIVE: "effective", TypeHint.NORMAL: "normal", TypeHint.POOR: "poor"
}

var seed_value: int = 0
var flags: PackedStringArray = []
var posts: Array[Dictionary] = []
var hits: Array[Dictionary] = []
var kills: Array[Dictionary] = []
## Lives stood per post (a respawned dummy is a new life).
var _lives: Dictionary[RangePost, int] = {}
var _seen: Dictionary[RangePost, int] = {}


func add_post(post: RangePost, max_hp: float) -> void:
	posts.append(
		{
			"kind": String(post.kind),
			"at": [post.at.x, post.at.y],
			"max_hp": max_hp,
			"rear": post.rear
		}
	)


## One settled tick of `post`: a hit row when it was struck this tick, a kill row when it died.
func observe(post: RangePost, tick: int, died: bool, rivet_at: Vector2, k: float = 1.0) -> void:
	if post.fighter == null:
		return
	if _seen.get(post) != post.fighter.get_instance_id():
		_seen[post] = post.fighter.get_instance_id()
		_lives[post] = (_lives[post] if _lives.has(post) else 0) + 1
	var life: int = _lives[post]
	var side: String = "rear" if post.last_bearing < 0.0 else "front"
	if post.struck_tick == tick:
		var row: Dictionary = _hit(post, tick, life, side, rivet_at)
		row["k"] = snappedf(k, 0.001)
		hits.append(row)
	if died:
		kills.append(_kill(post, tick, life, side))


func _hit(post: RangePost, tick: int, life: int, side: String, rivet_at: Vector2) -> Dictionary:
	return {
		"tick": tick,
		"kind": String(post.kind),
		"life": life,
		"weapon": String(post.last_weapon),
		"type": String(post.last_type),
		"side": side,
		"bearing": snappedf(post.last_bearing, 0.01),
		"distance_m": snappedf(post.fighter.pos.distance_to(rivet_at), 0.01),
		"amount": snappedf(post.last_damage, 0.001),
		"rating": RATINGS.get(post.last_rating, "normal"),
		"lethal": post.last_lethal,
	}


func _kill(post: RangePost, tick: int, life: int, side: String) -> Dictionary:
	return {
		"kind": String(post.kind),
		"life": life,
		"weapon": String(post.last_weapon),
		"side": side,
		"first_hit_tick": post.life_first_hit,
		"death_tick": tick,
		"ttk_s": snappedf(post.last_ttk_s, 0.01),
		"hits": post.last_kill_hits,
		"damage": snappedf(post.fighter.max_hp, 0.001),
	}


## One row per weapon, kind and side that has kills.
func summary() -> Array[Dictionary]:
	var groups: Dictionary[String, Array] = {}
	for k: Dictionary in kills:
		var key: String = "%s|%s|%s" % [k["weapon"], k["kind"], k["side"]]
		if not groups.has(key):
			groups[key] = []
		groups[key].append(k)
	var out: Array[Dictionary] = []
	for key: String in groups:
		out.append(_row(key.split("|"), groups[key]))
	return out


func _row(parts: PackedStringArray, group: Array) -> Dictionary:
	var ttks: Array[float] = []
	var hit_n: int = 0
	var damage: float = 0.0
	for k: Dictionary in group:
		var t: float = k["ttk_s"]
		ttks.append(t)
		var n: int = k["hits"]
		hit_n += n
		var d: float = k["damage"]
		damage += d
	ttks.sort()
	var total_s: float = 0.0
	for t: float in ttks:
		total_s += t
	var ratings: Dictionary = {"effective": 0, "normal": 0, "poor": 0}
	for h: Dictionary in hits:
		if h["weapon"] == parts[0] and h["kind"] == parts[1] and h["side"] == parts[2]:
			var r: String = h["rating"]
			var c: int = ratings[r]
			ratings[r] = c + 1
	return {
		"weapon": parts[0],
		"kind": parts[1],
		"side": parts[2],
		"kills": group.size(),
		"ttk_s_median": median(ttks),
		"ttk_s_min": ttks[0],
		"hits_per_kill": snappedf(float(hit_n) / group.size(), 0.01),
		"dps": snappedf(damage / total_s, 0.01) if total_s > 0.0 else 0.0,
		"ratings": ratings,
	}


static func median(values: Array[float]) -> float:
	if values.is_empty():
		return 0.0
	var n: int = values.size()
	return values[n / 2] if n % 2 == 1 else (values[n / 2 - 1] + values[n / 2]) * 0.5


func to_dict() -> Dictionary:
	return {
		"schema": SCHEMA,
		"seed": seed_value,
		"flags": Array(flags),
		"posts": posts,
		"hits": hits,
		"kills": kills,
		"summary": summary(),
	}


func write(path: String) -> Error:
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return FileAccess.get_open_error()
	var ok: bool = f.store_string(JSON.stringify(to_dict(), "  ", true) + "\n")
	f.close()
	return OK if ok else ERR_FILE_CANT_WRITE


## write() to `path` and one log line saying what went there.
func save(path: String) -> void:
	if write(path) == OK:
		Log.info("range", "range log: %d hits, %d kills -> %s" % [hits.size(), kills.size(), path])
