extends "res://dev/foes_n33/tell_studio.gd"
## The n33 tell studio for the new kinds. Each stands alone (its first attack waits for the
## squad's attack token, which the studio's parked wave would hold) and its cell is read off its
## own card (FoeTellPlate); everything else is the studio as the cast uses it.


func _ready() -> void:
	_plate = FoeTellPlate.new()
	await super._ready()


func _one(label: String, id: StringName, dist: float) -> void:
	_arena.squad_ai.clear_wave()
	_arena.shots.clear()
	await super._one(label, id, dist)


## The studio holds a melee kind's first swing for the idle still by setting the agent's
## cooldown; the cast's swing counts it down, a new kind's brain does not read it, so here it is
## counted down for them (a squad member with a cooldown is offered no attack token).
func _step() -> void:
	for h: Fighter in _arena.hostiles:
		if h.alive() and NewFoes.is_kind(h.archetype) and _arena.squad_ai.minds.has(h.id):
			var e: EnemyAgent = _arena.squad_ai.minds[h.id].agent
			e.cooldown = maxi(0, e.cooldown - 1)
	await super._step()
