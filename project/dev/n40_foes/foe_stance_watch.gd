class_name FoeStanceWatch
extends RefCounted
## n40 foes: what the stance book did to the four street kinds in a lab run, by kind. Counts the
## parries, breaks and finishers the book reported, the weapon that killed each, and the card pose
## a broken one showed on every tick of its break (so a body that ignores the break shows up as a
## tell or walk pose here). Dev only; reads, never steers.

var parried: Dictionary[String, int] = {}
var broke: Dictionary[String, int] = {}
var finished: Dictionary[String, int] = {}
var killed_by: Dictionary[String, int] = {}
var broken_pose: Dictionary[String, int] = {}
var _wired: bool = false
var _last: Dictionary[int, String] = {}


func observe(arena: CombatArena) -> void:
	if not DuelParry.on(arena):
		return
	if not _wired:
		_wire(arena)
	for h: Fighter in arena.hostiles:
		if not NewFoes.is_kind(h.archetype) or not h.alive():
			continue
		if arena.duel.stance.broken(h.id):
			var brain: NewFoeBrain = NewFoes.brain_for(arena, h)
			var pose: String = String(brain.pose) if brain != null else "none"
			_add(broken_pose, "%s:%s" % [h.archetype, pose])


func row() -> Dictionary:
	return {
		"parried": parried,
		"broke": broke,
		"finished": finished,
		"killed_by": killed_by,
		"broken_pose": broken_pose,
	}


func _wire(arena: CombatArena) -> void:
	_wired = true
	var tally: StanceTally = arena.duel.stance.tally
	@warning_ignore("return_value_discarded")
	tally.parried.connect(func(f: Fighter) -> void: _kind_add(parried, f))
	@warning_ignore("return_value_discarded")
	tally.broke.connect(func(f: Fighter) -> void: _kind_add(broke, f))
	@warning_ignore("return_value_discarded")
	tally.finished.connect(func(f: Fighter, _at: Vector2) -> void: _kind_add(finished, f))
	@warning_ignore("return_value_discarded")
	arena.damaged.connect(
		func(v: Fighter, _amount: float, weapon: StringName, _at: Vector2, _k: float) -> void:
			if NewFoes.is_kind(v.archetype) and not v.alive() and not _last.has(v.id):
				_last[v.id] = String(weapon)
				_add(killed_by, "%s:%s" % [v.archetype, weapon])
	)


func _kind_add(d: Dictionary[String, int], f: Fighter) -> void:
	if NewFoes.is_kind(f.archetype):
		_add(d, String(f.archetype))


static func _add(d: Dictionary[String, int], key: String) -> void:
	d[key] = d.get(key, 0) + 1
