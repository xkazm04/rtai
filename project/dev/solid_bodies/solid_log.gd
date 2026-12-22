extends RefCounted
## n44 solid: per tick of a fight, how close the nearest living enemy stands to Rivet against the
## two bodies' sizes, whether he gets where the stick sends him, and what hit him.

const NEAR_M: float = 14.0
const TOUCH_M: float = 0.02
## Less than this inside a body nobody sees.
const SEEN_M: float = 0.05
## He is held when the stick asks for a walk and this share of the asked way is not made...
const HELD_K: float = 0.2
## ...and nobody could call it a wall: the free floor ahead of him is at least this long.
const AHEAD_M: float = 0.3
## An enemy that is on his other side within this many ticks, having been inside him: walked
## through.
const THROUGH_TICKS: int = 20
const RIVET_M: float = 0.6  # the sim's Rivet for walls, rounds and blows (combat.json)

var _stage: ArenaStage
var _arena: CombatArena
var _was: Vector2
var _fight: int = 0
var _inside: Dictionary[String, int] = {"contact": 0, "size": 0, "drawn": 0, "deep": 0}
var _by_kind: Dictionary[String, int] = {}
var _run: int = 0
var _rolling: int = 0
var _why: String = ""
var _stays: Array[String] = []
var _hold: String = ""
var _hold_from: Vector2
var _holds: Array[String] = []
var _longest_inside: int = 0
var _held: int = 0
var _held_all: int = 0
var _longest_held: int = 0
var _held_at: int = 0
var _hits: int = 0
var _hp: float = 0.0
var _walled: int = 0
var _through: int = 0
var _entered: Dictionary[int, Array] = {}  # foe -> [tick, the way he lay from Rivet]
var _asked: float = 0.0
var _made: float = 0.0
var _foe_step: float = 0.0
var _foe_was: Dictionary[int, Vector2] = {}


func watch(stage: ArenaStage) -> void:
	_stage = stage
	_arena = stage.arena
	_was = _arena.rivet.pos
	@warning_ignore("return_value_discarded")
	_arena.damaged.connect(_damaged)


func _damaged(who: Fighter, amount: float, _weapon: StringName, _at: Vector2, _k: float) -> void:
	if who == _arena.rivet:
		_hits += 1
		_hp += amount


func observe() -> void:
	var r: Fighter = _arena.rivet
	var near: bool = false
	var got: Dictionary[String, bool] = {}
	var worst: String = ""
	for h: Fighter in _arena.hostiles:
		if not h.alive():
			continue
		var out: Vector2 = h.pos - r.pos
		var d: float = out.length()
		near = near or d <= NEAR_M
		var fx: FighterFx = _arena.areas.effect(h) if _arena.areas != null else null
		if h.brain_owned or (fx != null and fx.down_ticks > 0):
			continue  # a boss, or a man on the ground
		if _foe_was.has(h.id):
			_foe_step = maxf(_foe_step, _foe_was[h.id].distance_to(h.pos))
		_foe_was[h.id] = h.pos
		var body: float = 0.5 if h.machine else 0.35
		_pass(h, out, d < body + 0.42)
		if d < body + 0.42 - TOUCH_M:
			worst = String(h.archetype)
		_mark(got, h, d - body)
	if near and r.alive():
		_fight += 1
		if not r.exposed:  # a roll goes through bodies; what counts is where it lets him go
			_rolling += int(got.has("drawn"))
			got.clear()
			worst = ""
		for k: String in got:
			_inside[k] += 1
		if worst != "":
			_by_kind[worst] = _by_kind.get(worst, 0) + 1
	if got.has("drawn") and _run == 0:
		_why = _story(r)
	if not got.has("drawn") and _run > 4:
		_stays.append("%s, %d ticks" % [_why, _run])
	_run = _run + 1 if got.has("drawn") else 0
	_longest_inside = maxi(_longest_inside, _run)
	_note_way(r)
	_was = r.pos


## Which of the measures `h` breaks, `over` metres past his own half width.
func _mark(got: Dictionary[String, bool], h: Fighter, over: float) -> void:
	var body: float = 0.5 if h.machine else 0.35
	var limits: Dictionary[String, float] = {
		"contact": 0.42 - TOUCH_M,
		"size": RIVET_M - TOUCH_M,
		"drawn": SolidRules.shared().reach(h) - body - SEEN_M,
		"deep": 0.15,
	}
	for k: String in limits:
		if over < limits[k]:
			got[k] = true


## Is he where the stick sent him? `pilot.motion` is what his own legs asked for this tick.
func _note_way(r: Fighter) -> void:
	var want: Vector2 = _stage.pilot.motion.velocity() * SimClock.TICK_DT
	var made: float = (r.pos - _was).dot(want.normalized())
	if _stage.walls.push_out(r.pos, r.radius_m).distance_to(r.pos) > 0.2:
		_walled += 1
	if want.length() < 0.03 or not r.alive():
		_held = 0
		return
	_asked += want.length()
	_made += made
	var ahead: Vector2 = r.pos + want.normalized() * AHEAD_M
	var open: bool = _stage.walls.push_out(ahead, r.radius_m).distance_to(ahead) < 0.05
	open = open and _stage.pilot.motion.cover.spot == null
	if made > want.length() * HELD_K or not open:
		if _held > 20:
			_holds.append("%s, %d ticks, %.2f m on" % [_hold, _held, _hold_from.distance_to(r.pos)])
		_held = 0
		return
	_held += 1
	if _held == 10:
		_hold = _pin_story(r, want)
		_hold_from = r.pos
	_held_all += 1
	if _held > _longest_held:
		_longest_held = _held
		_held_at = _arena.tick


## How a stay inside a body began: who, how deep, and what each of the two was doing.
func _story(r: Fighter) -> String:
	for h: Fighter in _arena.hostiles:
		var gap: float = h.pos.distance_to(r.pos)
		if not h.alive() or h.brain_owned or gap >= SolidRules.shared().reach(h) - SEEN_M:
			continue
		var fx: FighterFx = _arena.areas.effect(h) if _arena.areas != null else null
		var new: NewFoeBrain = NewFoes.brain_for(_arena, h)
		var doing: Array = [
			fx.rise_ticks if fx != null else -1,
			new.phase if new != null else -1,
			PlayerMotion.Phase.keys()[_stage.pilot.motion.phase],
			_stage.pilot.melee.busy(),
			_stage.pilot.ghosts.forms.form_id(),
		]
		return "tick %d %s at %.2f m %s" % [_arena.tick, h.archetype, gap, doing]
	return "?"


## Who stands at him while he gets nowhere, and what his legs and arms were doing.
func _pin_story(r: Fighter, want: Vector2) -> String:
	var at_him: Array[String] = []
	for h: Fighter in _arena.hostiles:
		var over: float = h.pos.distance_to(r.pos) - SolidRules.shared().reach(h)
		if h.alive() and over < 0.05:
			var way: float = want.normalized().dot((h.pos - r.pos).normalized())
			at_him.append("%s %+.2f" % [h.archetype, way])
	var phase: String = PlayerMotion.Phase.keys()[_stage.pilot.motion.phase]
	var busy: Array = [phase, _stage.pilot.melee.busy(), r.exposed]
	return (
		"tick %d at %s asks %.2f m, touching %s %s"
		% [_arena.tick, r.pos, want.length(), at_him, busy]
	)


func _pass(h: Fighter, out: Vector2, touching: bool) -> void:
	if not touching:
		if _entered.has(h.id):
			var row: Array = _entered[h.id]
			var from: Vector2 = row[1]
			var since: int = row[0]
			if _arena.tick - since <= THROUGH_TICKS and out.dot(from) < 0.0:
				_through += 1
		@warning_ignore("return_value_discarded")
		_entered.erase(h.id)
	elif not _entered.has(h.id):
		_entered[h.id] = [_arena.tick, out]


func to_dict() -> Dictionary:
	var f: float = maxf(1.0, _fight)
	return {
		"minutes": snappedf(_fight * SimClock.TICK_DT / 60.0, 0.01),
		"fight": _fight,
		"in_contact": snappedf(_inside["contact"] / f, 0.0001),
		"in_size": snappedf(_inside["size"] / f, 0.0001),
		"in_drawn": snappedf(_inside["drawn"] / f, 0.0001),
		"roll_through": snappedf(_rolling / f, 0.0001),
		"in_deep": snappedf(_inside["deep"] / f, 0.0001),
		"longest_inside": _longest_inside,
		"through": _through,
		"longest_held": _longest_held,
		"held_at": _held_at,
		"held": snappedf(_held_all / f, 0.0001),
		"way_made": snappedf(_made / maxf(0.01, _asked), 0.001),
		"walled": _walled,
		"hits": _hits,
		"hp": snappedf(_hp, 0.1),
		"foe_step": snappedf(_foe_step, 0.01),
		"stays": _stays,
		"holds": _holds,
		"by_kind": _by_kind,
	}
