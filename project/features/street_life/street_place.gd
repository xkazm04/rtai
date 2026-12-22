class_name StreetPlace
extends RefCounted
## One front with the pavement before it (n43 street): its openings, the people who belong to it,
## the faces behind its glass and its alarm. World px. Built once by a plan, stepped by StreetLife,
## drawn by StreetWallArt (the wall) and StreetCast (the people).

const PX: float = SimConst.PX_PER_M
const MAX_FACES: int = 5
## Whose head card shows a face over a sill (the punk's and the jogger's are cut too low).
const CAST: PackedStringArray = ["suit", "elder", "hat", "hood", "cap", "shopper", "worker"]


class Prop:
	extends RefCounted
	var art: String
	var foot: Vector2
	var scale: float = 1.0


var key: int
var centre: Vector2
## Where feet may stand.
var strip: Rect2
## The pavement south of the road: its front faces away, nothing of the wall is drawn.
var south: bool = false
var shutters: Array[Rect2] = []
var doors: Array[Rect2] = []
var awnings: Array[Rect2] = []
var faces: Array[StreetFace] = []
var people: Array[StreetPerson] = []
var props: Array[Prop] = []
var flock: StreetFlock = null
## A steaming grate in the pavement, or NOWHERE.
var vent: Vector2 = StreetEnv.NOWHERE
var alarm: StreetAlarm
## How far the awnings are out, 0..1.
var awning_k: float = 1.0
## The wall needs drawing again.
var dirty: bool = true
## True on the tick the alarm took hold (papers fly).
var struck: bool = false
## Spans nobody walks through: props, fixtures.
var fixed: Array[Vector2] = []

var _loop0: int
var _t: StreetLifeTable
var _taken: Array[Vector2] = []
var _ways: Array[Vector2] = []


func _init(table: StreetLifeTable, p_key: int, at: Vector2, feet: Rect2) -> void:
	_t = table
	key = p_key
	centre = at
	strip = feet
	alarm = StreetAlarm.new(table, StreetEnv.unit(key, 1))
	_loop0 = int(StreetEnv.unit(key, 2) * 5000.0)


## Keeps an x span (world px) clear of people: a payphone, a lamp, a doorway.
func block(x: float, half: float) -> void:
	fixed.append(Vector2(x - half, x + half))
	_taken.append(fixed[-1])


## Adds the wall's openings (already in world px) and somebody behind some of the glass.
func open_wall(kind: StringName, r: Rect2) -> void:
	match kind:
		&"window":
			shutters.append(r)
			_face(r, false)
		&"door", &"gate":
			doors.append(r)
			shutters.append(r)
		&"pane":
			_face(r, true)


func _face(r: Rect2, upper: bool) -> void:
	var k: int = key * 31 + int(r.position.x) * 7 + int(r.position.y)
	if faces.size() < MAX_FACES and StreetEnv.unit(k, 21) < (0.55 if upper else 0.4):
		var who: String = CAST[int(StreetEnv.unit(k, 22) * CAST.size())]
		faces.append(StreetFace.new(r, who, k, upper))


## Puts scene `s` on the pavement at a free spot (or at `at_x`); false when there is no room.
func stage(s: StreetLifeTable.Scene, salt: int, at_x: float = INF) -> bool:
	var half: float = s.half_m * PX
	var x: float = at_x if at_x != INF else slot(half, salt)
	if x == INF:
		return false
	_taken.append(Vector2(x - half, x + half))
	var sheltered: bool = s.shelter and not south
	for i: int in s.roles.size():
		var role: StreetLifeTable.Role = s.roles[i]
		var home: Vector2 = Vector2(x + role.at.x * PX, strip.position.y + role.at.y * strip.size.y)
		var k: int = key * 17 + salt * 101 + i
		if south:  # nobody turns his back to the camera to face a front we cannot see
			home.y = strip.end.y - role.at.y * strip.size.y
		join(StreetPerson.new(_t, role, home.clamp(strip.position, strip.end), strip, k))
		people[-1].sheltered = sheltered
		if i > 0 and people[-1].who == people[-2].who:
			people[-1].who = role.who[(role.who.find(people[-1].who) + 1) % role.who.size()]
	if sheltered:
		awnings.append(Rect2(x - half, strip.position.y - 50.0, half * 2.0, 17.0))
	if s.prop != &"":
		var p: Prop = Prop.new()
		p.art = String(s.prop)
		p.foot = Vector2(x - 0.55 * PX, strip.position.y + minf(strip.size.y, 0.9 * PX))
		props.append(p)
	return true


## Nobody looks out of the glass right behind somebody's head.
func join(p: StreetPerson) -> void:
	p.door = exit_near(p.pos)
	people.append(p)
	for f: StreetFace in faces.duplicate():
		if not f.upper and absf(f.rect.get_center().x - p.pos.x) < 28.0:
			faces.erase(f)


## Doors of `other`, a front in the same row, that somebody from here could reach in `far` px.
func lend_doors(other: StreetPlace, far: float) -> void:
	for d: Rect2 in other.doors:
		var foot: Vector2 = Vector2(d.get_center().x, d.end.y + 1.0)
		if absf(foot.x - centre.x) < far and not _ways.has(foot):
			_ways.append(foot)


func has_exit() -> bool:
	return south or not doors.is_empty() or not _ways.is_empty()


## The nearest way in from `at`: a drawn door, or on the south side the wall we look over.
func exit_near(at: Vector2) -> Vector2:
	if south:
		var side: float = 40.0 * (StreetEnv.unit(int(at.x), 3) - 0.5)
		return Vector2(at.x + side, strip.end.y + 4.0)
	lend_doors(self, INF)
	var best: Vector2 = StreetEnv.NOWHERE
	for foot: Vector2 in _ways:
		if best == StreetEnv.NOWHERE or absf(foot.x - at.x) < absf(best.x - at.x):
			best = foot
	return best


## The middle of a free stretch `half` px to either side, picked by `salt`; INF when full.
func slot(half: float, salt: int) -> float:
	var room: float = strip.size.x - half * 2.0
	if room < 0.0:
		return INF
	for n: int in 10:
		var x: float = strip.position.x + half + room * StreetEnv.unit(key + n * 977, salt + 40)
		var free: bool = true
		for t: Vector2 in _taken:
			free = free and (x + half < t.x or x - half > t.y)
		if free:
			return x
	return INF


func hear(tick: int, at: Vector2) -> void:
	var d: float = at.distance_to(centre) / PX
	if d <= _t.num(&"hear_m"):
		alarm.hear(tick, at, d)


func step(env: StreetEnv) -> void:
	var was: StreetAlarm.Phase = alarm.phase
	var was_shut: float = alarm.shut
	alarm.step(env.tick)
	struck = was != alarm.phase and alarm.phase == StreetAlarm.Phase.FLEE
	dirty = dirty or alarm.shut != was_shut or alarm.rattle > 0
	for p: StreetPerson in people:
		var before: float = p.seen
		p.step(env, alarm, env.tick + _loop0)
		dirty = dirty or p.seen != before
	if flock != null:
		flock.step(env, alarm)
	for f: StreetFace in faces:
		dirty = f.step(env, alarm) or dirty
	var out: float = 1.0 if alarm.calm() else 0.0
	awning_k = move_toward(awning_k, out, 1.0 / 40.0 if out > 0.0 else 1.0 / 16.0)


## True while somebody is going through `door`.
func open_at(door: Rect2) -> bool:
	for p: StreetPerson in people:
		if p.seen > 0.0 and p.seen < 1.0 and absf(p.pos.x - door.get_center().x) < door.size.x:
			return true
	return false
