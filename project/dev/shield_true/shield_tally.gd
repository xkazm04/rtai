class_name ShieldTally
extends RefCounted
## n45 shield-true (dev): every officer in the picture, how he is drawn and what he is in a fight.
## City officers are drawn by the CityCharacters given (near: the rig's own look; far: the row the
## sim writes, corrected as the shader corrects it), the pocket's by ArenaSquadLooks.

const HALF_PX: Vector2 = Vector2(640.0, 400.0)
const SAME_M: float = 0.8
const RIOT: int = ShieldTrue.RIOT


class Man:
	var at: Vector2
	var look: int
	var riot: bool
	var seen: bool
	var id: String
	## The tick this drawing of him began.
	var since: int = 0


var city: CitySystem = null
var pocket: RoamPocket = null
var people: CityCharacters = null
var ppm: float = 32.0
var men: Dictionary[String, bool] = {}
var wrong: Dictionary[String, bool] = {}
var bare: Dictionary[String, bool] = {}
var men_ticks: int = 0
var wrong_ticks: int = 0
var bare_ticks: int = 0
var most_wrong: int = 0
var far_wrong: Dictionary[String, bool] = {}
## Changes of drawing inside the picture: "6>5 hand" is a shield gone as the fight takes him over.
var changes: Dictionary[String, int] = {}
var where: PackedStringArray = []
var _was: Dictionary[String, Man] = {}
var _born: int = 0


func see(tick: int, me: Vector2) -> void:
	var now: Dictionary[String, Man] = {}
	_city_men(now)
	if pocket != null:
		for h: Fighter in pocket.members():
			_add(now, "p%d" % h.id, h.pos, ArenaSquadLooks.look(h, false, false), h.archetype)
	var half: Vector2 = HALF_PX / ppm
	half.y /= ViewMode.shared().ground_k()
	var many: int = 0
	for key: String in now:
		var m: Man = now[key]
		m.seen = absf(m.at.x - me.x) < half.x and absf(m.at.y - me.y) < half.y
		_name(key, m, now, tick)
		if m.seen:
			many += _count(key, m)
	most_wrong = maxi(most_wrong, many)
	_was = now


## The hunt of the gauntlet: the arena's own human foes.
func see_fight(arena: CombatArena) -> void:
	for h: Fighter in arena.hostiles:
		if h.brain_owned or ArenaRobotRigs.takes(h):
			continue
		var m: Man = Man.new()
		m.id = "p%d" % h.id
		m.look = ArenaSquadLooks.look(h, false, false)
		m.riot = h.archetype == &"riot_cop"
		@warning_ignore("return_value_discarded")
		_count(m.id, m)


func to_dict() -> Dictionary:
	return {
		"officers": men.size(),
		"shield_he_has_not": wrong.size(),
		"of_them_far": far_wrong.size(),
		"no_shield_he_has": bare.size(),
		"officer_s": snappedf(men_ticks / 60.0, 0.1),
		"wrong_s": snappedf(wrong_ticks / 60.0, 0.1),
		"bare_s": snappedf(bare_ticks / 60.0, 0.1),
		"most_wrong_at_once": most_wrong,
		"changes": changes,
		"where": where,
	}


func _city_men(now: Dictionary[String, Man]) -> void:
	var snap: PackedFloat64Array = city.sim.snapshot()
	var looks: PackedByteArray = city.sim.get_variants()
	var riot: PackedInt32Array = ShieldTrue.slots(looks)
	for r: int in range(0, snap.size() - SimConst.SNAP_STRIDE + 1, SimConst.SNAP_STRIDE):
		if snap[r] >= SimConst.SNAP_PROJ_BASE:
			break
		if int(snap[r + 1]) != SimConst.K_COP:
			continue
		var slot: int = int(snap[r])
		var rig: CutRig = people.rigs.rig_for(slot)
		var look: int = CitySimClips.row_of(SimConst.K_COP, looks[slot], slot)
		if rig != null:
			look = {"patrol": 5, "riot": 6, "swat": 8}[rig.variant.tag]
		elif people.shields != null and look == RIOT:
			look = RIOT if (riot[slot >> 5] >> (slot % 32)) & 1 else ShieldTrue.PATROL
		var key: String = ("s%d" if rig != null else "f%d") % slot
		_add(now, key, Vector2(snap[r + 4], snap[r + 5]), look, RoamCops.archetype(looks[slot]))


func _add(
	now: Dictionary[String, Man], key: String, at: Vector2, look: int, kind: StringName
) -> void:
	var m: Man = Man.new()
	m.at = at
	m.look = look
	m.riot = kind == &"riot_cop"
	now[key] = m


## He is the man who stood there a tick ago, whoever drew him then.
func _name(key: String, m: Man, now: Dictionary[String, Man], tick: int) -> void:
	var had: String = key if _was.has(key) and _near(_was[key], m) else ""
	if had == "":
		had = _gone_from(m, now)
	if had == "":
		_born += 1
		m.id = "m%d" % _born
		m.since = tick
		return
	var old: Man = _was[had]
	m.id = old.id
	m.since = old.since if m.look == old.look else tick
	if m.look == old.look or not (m.seen and old.seen):
		return
	var how: String = "hand" if (had[0] == "p") != (key[0] == "p") else "far"
	how = "same" if had == key else how
	var what: String = "%d>%d %s" % [old.look, m.look, how]
	changes[what] = changes.get(what, 0) + 1
	@warning_ignore("return_value_discarded")
	where.append("%d %s %s after %d ticks" % [tick, what, m.id, tick - old.since])


## The nearest of those who stood there and are drawn by nobody now.
func _gone_from(m: Man, now: Dictionary[String, Man]) -> String:
	var had: String = ""
	var best: float = SAME_M
	for k: String in _was:
		var off: float = _was[k].at.distance_to(m.at)
		if not now.has(k) and off < best:
			best = off
			had = k
	return had


static func _near(a: Man, b: Man) -> bool:
	return a.at.distance_to(b.at) < SAME_M


func _count(key: String, m: Man) -> int:
	men[m.id] = true
	men_ticks += 1
	var drawn: bool = m.look == RIOT
	if drawn and not m.riot:
		wrong[m.id] = true
		wrong_ticks += 1
		if key[0] == "f":
			far_wrong[m.id] = true
		return 1
	if m.riot and not drawn:
		bare[m.id] = true
		bare_ticks += 1
	return 0
