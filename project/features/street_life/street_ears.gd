class_name StreetEars
extends RefCounted
## What the street hears (n43 street), world px: each round's muzzle and each blast of a fight's
## arena, each landed blow, and in the city the pedestrians the sim has already sent running and
## its own rounds. Reads only; the sim never learns that somebody listened.

const PX: float = SimConst.PX_PER_M
const MAX_BANGS: int = 6

var bangs: PackedVector2Array = PackedVector2Array()
## Living foes, for how long the danger lasts.
var threats: PackedVector2Array = PackedVector2Array()
var _arena: CombatArena = null
var _seen: Dictionary[int, bool] = {}
var _blasts: int = 0
var _landed: PackedVector2Array = PackedVector2Array()


func listen(arena: CombatArena) -> void:
	if arena == _arena or arena == null:
		return
	_arena = arena
	_seen.clear()
	@warning_ignore("return_value_discarded")
	arena.struck.connect(_on_struck)


func _on_struck(victim: Fighter, _dir: Vector2, _lethal: bool, _weapon: StringName) -> void:
	@warning_ignore("return_value_discarded")
	_landed.append(victim.pos * PX)


## Gathers this frame's bangs from the arena and, in the city, from the sim's last snapshot.
func gather(snap: PackedFloat64Array, near: Vector2, wanted: bool) -> void:
	bangs = _landed.duplicate()
	_landed.clear()
	threats.clear()
	if _arena != null:
		_fight()
	if not snap.is_empty():
		_city(snap, near, wanted)
	if bangs.size() > MAX_BANGS:
		bangs = bangs.slice(0, MAX_BANGS)


func _fight() -> void:
	var now: Dictionary[int, bool] = {}
	for s: Shot in _arena.shots:
		var id: int = s.get_instance_id()
		now[id] = true
		if not _seen.has(id):
			@warning_ignore("return_value_discarded")
			bangs.append((s.origin if s.origin != Vector2.ZERO else s.pos) * PX)
	_seen = now
	if _arena.areas != null:
		for i: int in range(_blasts, _arena.areas.blasts.size()):
			var b: Vector3 = _arena.areas.blasts[i]
			@warning_ignore("return_value_discarded")
			bangs.append(Vector2(b.x, b.y) * PX)
		_blasts = _arena.areas.blasts.size()
	for h: Fighter in _arena.hostiles:
		if h.alive():
			@warning_ignore("return_value_discarded")
			threats.append(h.pos * PX)


## A pedestrian running from something is news of it; so is a round in the air. Once Rivet is
## `wanted`, every officer on his feet is a fight about to start.
func _city(snap: PackedFloat64Array, near: Vector2, wanted: bool) -> void:
	var r: int = 0
	var n: int = snap.size()
	while r + SimConst.SNAP_STRIDE <= n and snap[r] < SimConst.SNAP_PROJ_BASE:
		if int(snap[r + 1]) == SimConst.K_PED and int(snap[r + 2]) == SimConst.M_FLEE:
			_news(Vector2(snap[r + 4], snap[r + 5]) * PX, near)
		elif wanted and int(snap[r + 1]) == SimConst.K_COP and _armed(int(snap[r + 2])):
			@warning_ignore("return_value_discarded")
			threats.append(Vector2(snap[r + 4], snap[r + 5]) * PX)
		r += SimConst.SNAP_STRIDE
	while r + SimConst.SNAP_PROJ_STRIDE <= n:
		_news(Vector2(snap[r + 1], snap[r + 2]) * PX, near)
		r += SimConst.SNAP_PROJ_STRIDE


static func _armed(mode: int) -> bool:
	return mode != SimConst.M_DEAD and mode != SimConst.M_DOWN


func _news(at: Vector2, near: Vector2) -> void:
	if bangs.size() < MAX_BANGS and at.distance_squared_to(near) < 1.0e6:
		@warning_ignore("return_value_discarded")
		bangs.append(at)
