class_name FoeLabTally
extends RefCounted
## What happened in a lab run, counted from the fighters themselves once a tick: every tell a new
## kind began, every stagger it was put in, every time Rivet lost hp and how much, the ticks he
## spent on a hook, and when each new kind died.

const LINE_RAD: float = 0.5

var tells: Dictionary[String, int] = {}
var staggers: int = 0
var hits: int = 0
var hp_lost: float = 0.0
var hooked_ticks: int = 0
var kill_ticks: Array[int] = []
var first_tick: int = -1
var last_tick: int = -1
## Rivet's hp lost per weapon id (CombatArena.damaged), so a run says who hurt him.
var by: Dictionary[String, float] = {}
## Where they stood: ticks a winch had a melee line and ticks it stood behind it (within
## LINE_RAD of its bearing); ticks a lobber lived and ticks Rivet had no line of sight to it.
var ground: Dictionary[String, int] = {"line": 0, "behind": 0, "lobber": 0, "hidden": 0}
var _hp: float = -1.0
var _wired: bool = false
var _phase: Dictionary[int, int] = {}
var _alive: Dictionary[int, bool] = {}


func observe(arena: CombatArena) -> void:
	var rivet: Fighter = arena.rivet
	if not _wired:
		_wired = true
		@warning_ignore("return_value_discarded")
		arena.damaged.connect(
			func(v: Fighter, amount: float, weapon: StringName, _at: Vector2, _k: float) -> void:
				_note(v, amount, weapon, rivet)
		)
	if _hp >= 0.0 and rivet.hp < _hp - 0.001:
		hits += 1
		hp_lost += _hp - rivet.hp
	_hp = rivet.hp
	for h: Fighter in arena.hostiles:
		if not NewFoes.is_kind(h.archetype):
			continue
		if first_tick < 0:
			first_tick = arena.tick
		last_tick = arena.tick
		if not h.alive():
			if _alive.get(h.id, true):
				kill_ticks.append(arena.tick - first_tick)
			_alive[h.id] = false
			continue
		_alive[h.id] = true
		var brain: NewFoeBrain = NewFoes.brain_for(arena, h)
		if brain == null:
			continue
		var before: int = _phase.get(h.id, NewFoeBrain.P_STALK)
		_phase[h.id] = brain.phase
		if brain.phase != before:
			_enter(h, brain)
		if brain is WinchBrain and (brain as WinchBrain).latched:
			hooked_ticks += 1
		_stand(arena, h, brain)


func _stand(arena: CombatArena, h: Fighter, brain: NewFoeBrain) -> void:
	var pit: EnemyPit = arena.squad_ai.pit
	var e: EnemyAgent = arena.squad_ai.minds[h.id].agent
	if brain is LobberBrain:
		ground["lobber"] += 1
		ground["hidden"] += int(not arena.guard_map.sight_line(h.pos, arena.rivet.pos))
		return
	var spot: Vector2 = Vector2.INF
	if brain is WinchBrain:
		spot = NewFoeGround.behind_line(e, pit, brain.row)
	if spot.is_finite():
		var off: float = (h.pos - pit.rivet_pos).angle_to(spot - pit.rivet_pos)
		ground["line"] += 1
		ground["behind"] += int(absf(off) < LINE_RAD)


func _note(victim: Fighter, amount: float, weapon: StringName, rivet: Fighter) -> void:
	if victim == rivet and amount > 0.0:
		var before: float = by.get(String(weapon), 0.0)
		by[String(weapon)] = snappedf(before + amount, 0.1)


func _enter(h: Fighter, brain: NewFoeBrain) -> void:
	if brain.phase == NewFoeBrain.P_STAGGER:
		staggers += 1
	elif _winding(brain):
		var catch: bool = brain is SnapperBrain and brain.phase == SnapperBrain.P_CATCH
		var key: String = "%s:%s" % [h.archetype, "catch" if catch else String(brain.pose)]
		tells[key] = tells.get(key, 0) + 1


## True when `brain` has just entered one of its kind's wind-ups (a tell a player can read).
static func _winding(brain: NewFoeBrain) -> bool:
	if brain is PouncerBrain:
		return brain.phase in [PouncerBrain.P_CROUCH, PouncerBrain.P_RAKE]
	if brain is WinchBrain:
		return brain.phase in [WinchBrain.P_WINDUP, WinchBrain.P_PUNCH]
	if brain is SnapperBrain:  # "snapper:catch" counts the rolls it went after
		return brain.phase in [SnapperBrain.P_WIND, SnapperBrain.P_CATCH]
	return brain.phase in [LobberBrain.P_WIND, LobberBrain.P_SWAT]


func row(lab: String, answer: String, rivet: Fighter) -> Dictionary:
	var seconds: float = maxf(float(last_tick - first_tick), 1.0) * SimClock.TICK_DT
	return {
		"lab": lab,
		"answer": answer,
		"seconds": snappedf(seconds, 0.1),
		"tells": tells,
		"staggers": staggers,
		"hits_taken": hits,
		"hp_lost": snappedf(hp_lost, 0.1),
		"hp_lost_per_min": snappedf(hp_lost * 60.0 / seconds, 0.1),
		"hooked_s": snappedf(hooked_ticks * SimClock.TICK_DT, 0.1),
		"kills": kill_ticks.size(),
		"kill_s": kill_ticks.map(func(t: int) -> float: return snappedf(t * SimClock.TICK_DT, 0.1)),
		"rivet_alive": rivet.alive(),
		"by": by,
		"ground": ground,
	}


## How often each of the new kinds' cues played under `scene` (its StageAudio; windowed takes only):
## the proof a take's sound holds their tells and strikes. Empty when nothing plays sound.
static func cues(scene: Node) -> Dictionary:
	var out: Dictionary = {}
	for child: Node in scene.get_children():
		var audio: StageAudio = child as StageAudio
		if audio == null:
			continue
		for id: StringName in audio.service.played:
			if _theirs(id):
				out[String(id)] = audio.service.played[id]
		for key: StringName in audio.service.dropped:  # n40: "<id>:<why>" for one culled
			if _theirs(key):
				out[String(key)] = audio.service.dropped[key]
	return out


static func _theirs(id: StringName) -> bool:
	for prefix: String in ["foe_pounce", "foe_winch", "foe_lob", "foe_snap"]:
		if String(id).begins_with(prefix):
			return true
	return false
