class_name SquadAside
extends RefCounted
## n43 hunters: while the only foe left is a winch, the squad's memory and playbook are put aside
## and he fights by the rules before n43: every hook reads `tactics.memory` and `tactics.playbook`
## as null, as with the flag off. Alone against a Rivet who keeps away he threw his hook and
## missed for 47 seconds (kite bot, seed 43022). They come back with the next foe. Part of
## `--hunters-plans`: with no playbook nothing is put aside.

const KIND: StringName = &"winch"

var _memory: SquadMemory = null
var _playbook: SquadPlaybook = null


func note(pit: EnemyPit) -> void:
	var tactics: SquadTactics = pit.tactics
	var alone: bool = _alone(pit)
	if alone and tactics.playbook != null:
		_memory = tactics.memory
		_playbook = tactics.playbook
		tactics.memory = null
		tactics.playbook = null
	elif not alone and _memory != null:
		_memory.forget()
		tactics.memory = _memory
		tactics.playbook = _playbook
		_memory = null
		_playbook = null


static func _alone(pit: EnemyPit) -> bool:
	var men: int = 0
	var winches: int = 0
	for e: EnemyAgent in pit.agents:
		men += int(e.alive())
		winches += int(e.alive() and e.arch.id == KIND)
	return men == 1 and winches == 1
