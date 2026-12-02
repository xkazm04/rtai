extends RefCounted
## n33 foes: splits each tick's drop in Rivet's HP across the foe kinds that caused it. A round or
## blast that struck Rivet names its weapon (CombatArena.struck): the weapon's kinds take it (those
## alive this tick when any are). With no struck event, the kinds that released a melee strike or
## stomp this tick take it (FoeAttacks.melee_hit and the stomp call damage() directly). Anything
## else (Rivet's own blast, a boss) is `unattributed`. A heal in the same tick hides that hit.

var unattributed: float = 0.0
## Weapon id -> archetype ids that fire it (learned at enrolment).
var kinds_of: Dictionary[StringName, Array] = {}
var _pending: Array[StringName] = []
var _hp: float = -1.0


func learn(arch: EnemyRoster.Archetype, h: Fighter) -> void:
	var ids: Array[StringName] = [arch.weapon.id, arch.production_weapon, h.weapon]
	if arch.alt_weapon != null:
		ids.append(arch.alt_weapon.id)
	for w: StringName in ids:
		if w == &"":
			continue
		var kinds: Array = kinds_of.get(w, [])
		if not kinds.has(arch.id):
			kinds.append(arch.id)
		kinds_of[w] = kinds


func note_struck(weapon: StringName) -> void:
	_pending.append(weapon)


## `strikers`: kinds with a melee release this tick; `alive`: kinds with a living member.
## Returns the kinds credited with this tick's drop (empty when none or unattributed).
func settle(
	hp: float, strikers: Array[StringName], alive: Dictionary, rows: Dictionary
) -> Array[StringName]:
	var drop: float = _hp - hp if _hp >= 0.0 else 0.0
	_hp = hp
	var weapons: Array[StringName] = _pending.duplicate()
	_pending.clear()
	if drop <= 0.0:
		return []
	var kinds: Array[StringName] = []
	for w: StringName in weapons:
		kinds.append_array(_kinds(w, alive))
	if kinds.is_empty():
		kinds = strikers
	if kinds.is_empty():
		unattributed += drop
		return []
	for k: StringName in kinds:
		rows[k].damage += drop / kinds.size()
	return kinds


func _kinds(weapon: StringName, alive: Dictionary) -> Array[StringName]:
	var all: Array = kinds_of.get(weapon, [])
	var living: Array[StringName] = []
	for k: StringName in all:
		if alive.has(k):
			living.append(k)
	if not living.is_empty():
		return living
	var out: Array[StringName] = []
	out.assign(all)
	return out
