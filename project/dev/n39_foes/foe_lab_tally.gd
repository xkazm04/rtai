class_name FoeLabTally
extends RefCounted
## What happened in a lab run, counted from the fighters themselves once a tick: every tell a new
## kind began, every stagger it was put in, every time Rivet lost hp and how much, the ticks he
## spent on a hook, and when each new kind died.

var tells: Dictionary[String, int] = {}
var staggers: int = 0
var hits: int = 0
var hp_lost: float = 0.0
var hooked_ticks: int = 0
var kill_ticks: Array[int] = []
var first_tick: int = -1
var last_tick: int = -1
var _hp: float = -1.0
var _phase: Dictionary[int, int] = {}
var _alive: Dictionary[int, bool] = {}


func observe(arena: CombatArena) -> void:
	var rivet: Fighter = arena.rivet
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


func _enter(h: Fighter, brain: NewFoeBrain) -> void:
	if brain.phase == NewFoeBrain.P_STAGGER:
		staggers += 1
	elif _winding(brain):
		var key: String = "%s:%s" % [h.archetype, brain.pose]
		tells[key] = tells.get(key, 0) + 1


## True when `brain` has just entered one of its kind's wind-ups (a tell a player can read).
static func _winding(brain: NewFoeBrain) -> bool:
	if brain is PouncerBrain:
		return brain.phase in [PouncerBrain.P_CROUCH, PouncerBrain.P_RAKE]
	if brain is WinchBrain:
		return brain.phase in [WinchBrain.P_WINDUP, WinchBrain.P_PUNCH]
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
	}
