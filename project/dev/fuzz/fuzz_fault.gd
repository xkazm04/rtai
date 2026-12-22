class_name FuzzFault
extends RefCounted
## One broken rule: which, on what, when. Two faults are the same bug when their signatures match;
## the shrinker keeps a tape only while it still breaks with the same one.

var rule: StringName
## What broke it, by kind and not by id ("contractor", "rivet", "file.gd:120").
var subject: String
var tick: int
var detail: String


func _init(p_rule: StringName, p_subject: String, p_tick: int, p_detail: String) -> void:
	rule = p_rule
	subject = p_subject
	tick = p_tick
	detail = p_detail


func signature() -> String:
	return "%s:%s" % [rule, subject]


func to_dict() -> Dictionary:
	return {"rule": String(rule), "subject": subject, "tick": tick, "detail": detail}
