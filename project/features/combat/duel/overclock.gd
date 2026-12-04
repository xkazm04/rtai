class_name Overclock
extends RefCounted
## Contract stub (lane bw-clock fills it): the one authority over the live difficulty level.


func level() -> int:
	return 0


func report(_arena: CombatArena, _beat: StringName, _amount: float) -> void:
	pass


func step(_arena: CombatArena) -> void:
	pass


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(level())
