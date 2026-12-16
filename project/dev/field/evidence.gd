class_name FieldEvidence
extends RefCounted
## Distinct named facts, with the original acquisition order for the debrief.
## Decisions can require all sources, or a quorum of independent sources.

var _order: Array[StringName] = []


func record(fact: StringName) -> void:
	if not fact.is_empty() and fact not in _order:
		_order.append(fact)


func has(fact: StringName) -> bool:
	return fact in _order


func supports(sources: Array[StringName], minimum: int = -1) -> bool:
	var found: int = 0
	for fact: StringName in _order:
		if fact in sources:
			found += 1
	var needed: int = sources.size() if minimum == -1 else minimum
	return needed > 0 and found >= needed


func facts() -> Array[StringName]:
	return _order.duplicate()
