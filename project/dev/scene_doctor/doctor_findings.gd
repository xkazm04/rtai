class_name DoctorFindings
extends RefCounted
## The list the rules write to. The same kind at the same place, or with the same bodies, is one.

const SAME_PLACE_M: float = 3.0

var all: Array[DoctorFinding] = []
## New since the last still was taken.
var fresh: Array[DoctorFinding] = []
## How often each rule had something to look at.
var looks: Dictionary[StringName, int] = {}
## Bodies in the picture whose drawing could not be read (no glide can be found on them).
var unread: Dictionary[String, int] = {}


func looked(rule: StringName, n: int = 1) -> void:
	looks[rule] = looks.get(rule, 0) + n


## Writes a fault down; the finding it became or joined.
func report(
	rule: StringName, who: Array[DoctorThing], what: String, bad: float, tick: int
) -> DoctorFinding:
	var names: PackedStringArray = []
	var at: Vector2 = Vector2.ZERO
	for t: DoctorThing in who:
		@warning_ignore("return_value_discarded")
		names.append(t.id)
		at += t.pos / who.size()
	names.sort()
	var f: DoctorFinding = _known(rule, "+".join(names), at)
	if f == null:
		f = DoctorFinding.new()
		f.rule = rule
		f.key = "+".join(names)
		f.place = at
		f.tick = tick
		f.what = what
		f.radius_m = 3.6 if who[0].kind == DoctorThing.CAR else 1.6
		all.append(f)
		fresh.append(f)
	elif tick > f.last_tick:
		f.times += 1
	f.last_tick = tick
	f.bad = maxi(f.bad, clampi(roundi(bad), 1, 100))
	return f


## It was no fault after all.
func withdraw(f: DoctorFinding) -> void:
	f.times -= 1
	if f.times <= 0:
		all.erase(f)
		fresh.erase(f)


func worst_first() -> Array[DoctorFinding]:
	var out: Array[DoctorFinding] = all.duplicate()
	out.sort_custom(
		func(a: DoctorFinding, b: DoctorFinding) -> bool:
			return a.bad > b.bad or (a.bad == b.bad and a.tick < b.tick)
	)
	return out


func _known(rule: StringName, key: String, at: Vector2) -> DoctorFinding:
	for f: DoctorFinding in all:
		if f.rule == rule and (f.key == key or f.place.distance_to(at) < SAME_PLACE_M):
			return f
	return null
