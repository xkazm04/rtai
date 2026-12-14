class_name PlayWatchRules
extends RefCounted
## n40 tooling, the play-pass (dev only): what a player would notice in a bot-played fight, from
## positions and timers alone. Fed one sample a sim tick (PlayWatch reads the CombatArena); keeps
## episodes, not frames:
## - idle_in_reach: a foe within REACH_M of Rivet that neither moves, tells, swings, shoots nor is
##   hurt for IDLE_TICKS while Rivet loses no health;
## - still_out_of_reach: a foe out of reach that stands as still for STUCK_TICKS, farther
##   than FAR_M or pressed to a wall (at_wall: a solid within WALL_M of its body);
## - quiet: no fight for QUIET_TICKS (nobody hurt, no tell, swing or shot, nobody arrives or
##   falls; foes walking about do not count).

const REACH_M: float = 1.6
const FAR_M: float = 3.0
const STILL_M: float = 0.15
const WALL_M: float = 0.35
const IDLE_TICKS: int = 180
const STUCK_TICKS: int = 300
const QUIET_TICKS: int = 600
const MAX_EPISODES: int = 200


class Foe:
	var id: int = 0
	var kind: String = ""
	var pos: Vector2 = Vector2.ZERO
	var radius: float = 0.45
	var hp: float = 1.0
	var busy: bool = false


class Track:
	var anchor: Vector2 = Vector2.ZERO
	var since: int = 0
	var hp: float = 0.0
	var last_hp: float = 0.0
	var episode: Dictionary = {}


## The walls' boxes (at_wall), set once by the watcher: walls do not move in a fight.
var solids: Array[Rect2] = []
var episodes: Array[Dictionary] = []
## The longest stretch seen of each kind, an episode or not (how near the fight came to one).
var longest: Dictionary[String, int] = {"idle_in_reach": 0, "still_out_of_reach": 0, "quiet": 0}
var ticks: int = 0
var dropped: int = 0
var _tracks: Dictionary[int, Track] = {}
var _quiet_since: int = -1
var _quiet: Dictionary = {}
var _rivet_hp: float = -1.0
var _alive: int = -1
var _first: int = -1


## One sim tick. `shots`: rounds in flight.
func step(tick: int, rivet: Vector2, rivet_hp: float, foes: Array[Foe], shots: int) -> void:
	if _first < 0:
		_first = tick
		_quiet_since = tick
	ticks = tick - _first + 1
	var hurt: bool = _rivet_hp >= 0.0 and rivet_hp < _rivet_hp
	var arrived: bool = foes.size() != _alive
	var active: bool = hurt or shots > 0 or arrived  # a walk or Rivet's own regen is not the fight
	_rivet_hp = rivet_hp
	_alive = foes.size()
	var seen: Dictionary[int, bool] = {}
	for foe: Foe in foes:
		seen[foe.id] = true
		if _watch(tick, foe, rivet, hurt):
			active = true
	for id: int in _tracks.keys():
		if not seen.has(id):
			@warning_ignore("return_value_discarded")
			_tracks.erase(id)
	_quiet_watch(tick, active and rivet_hp > 0.0, foes.size())


## True when the foe fought this tick (told, swung, shot or was hurt); a step only ends a stillness.
func _watch(tick: int, foe: Foe, rivet: Vector2, hurt: bool) -> bool:
	var t: Track = _tracks.get(foe.id, null)
	if t == null:
		t = Track.new()
		t.anchor = foe.pos
		t.since = tick
		t.hp = foe.hp
		t.last_hp = foe.hp
		_tracks[foe.id] = t
		return true
	var fought: bool = foe.busy or foe.hp < t.last_hp
	t.last_hp = foe.hp
	var gap: float = foe.pos.distance_to(rivet) - foe.radius - 0.45
	var acted: bool = fought or foe.pos.distance_to(t.anchor) > STILL_M or foe.hp < t.hp
	if acted or (hurt and gap <= REACH_M):
		t.anchor = foe.pos
		t.since = tick
		t.hp = foe.hp
		t.episode = {}
		return fought
	var still: int = tick - t.since
	var near: String = "idle_in_reach" if gap <= REACH_M else "still_out_of_reach"
	longest[near] = maxi(longest[near], still)
	if not t.episode.is_empty():
		t.episode["ticks"] = still
		return false
	if gap <= REACH_M and still >= IDLE_TICKS:
		t.episode = _open("idle_in_reach", foe, t.since, still, gap)
	elif gap > REACH_M and still >= STUCK_TICKS:
		var walled: bool = _at_wall(foe)
		if gap > FAR_M or walled:  # between reach and FAR_M only a body pressed to a wall counts
			t.episode = _open("still_out_of_reach", foe, t.since, still, gap)
			t.episode["at_wall"] = walled
	return false


func _quiet_watch(tick: int, active: bool, alive: int) -> void:
	if active:
		_quiet_since = tick
		_quiet = {}
		return
	var still: int = tick - _quiet_since
	longest["quiet"] = maxi(longest["quiet"], still)
	if not _quiet.is_empty():
		_quiet["ticks"] = still
	elif still >= QUIET_TICKS:
		_quiet = _add({"kind": "quiet", "tick": _quiet_since, "ticks": still, "foes": alive})


func _open(kind: String, foe: Foe, since: int, still: int, gap: float) -> Dictionary:
	var gap_r: float = snappedf(gap, 0.1)
	return _add(
		{"kind": kind, "foe": foe.kind, "id": foe.id, "tick": since, "ticks": still, "gap_m": gap_r}
	)


## Past the cap the episode is counted once and kept out of the list (a loose copy still
## closes its stretch, so it is not counted again every tick).
func _add(episode: Dictionary) -> Dictionary:
	if episodes.size() >= MAX_EPISODES:
		dropped += 1
		return episode
	episodes.append(episode)
	return episode


func _at_wall(foe: Foe) -> bool:
	for box: Rect2 in solids:
		if box.grow(foe.radius + WALL_M).has_point(foe.pos):
			return true
	return false


## {kind: {count, ticks, foes: {kind: count}}} over every episode.
func summary() -> Dictionary:
	var out: Dictionary = {}
	for e: Dictionary in episodes:
		var kind: String = e["kind"]
		var row: Dictionary = out.get(kind, {"count": 0, "ticks": 0, "foes": {}})
		var count: int = row["count"]
		var total: int = row["ticks"]
		var length: int = e.get("ticks", 0)
		row["count"] = count + 1
		row["ticks"] = total + length
		var who: String = e.get("foe", "")
		if not who.is_empty():
			var foes: Dictionary = row["foes"]
			var seen: int = foes.get(who, 0)
			foes[who] = seen + 1
		out[kind] = row
	return out
