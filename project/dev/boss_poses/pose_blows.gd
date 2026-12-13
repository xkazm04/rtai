class_name PoseBlows
extends RefCounted
## The pose meter's list of blows (dev/boss_poses/pose_meter.gd): those a filmed take's probe saw
## (tools/bosses/take.mjs, gtai.boss-take/1), each in the phase it was thrown in, else every row of
## the boss's phase pools.


class Blow:
	var id: StringName = &""
	var phase: int = 0
	## The fight's state at each of the three cells (facing 0): a blow that was dropped shows here.
	var states: Array[int] = []

	func row() -> Dictionary:
		return {"id": String(id), "phase": phase, "states": states}


## The blows to measure, sorted by id: those a take's probe saw, else the phase pools' rows.
static func of(spec: BossSpec, probe: String) -> Array[Blow]:
	var seen: Dictionary[String, int] = {}
	if probe != "":
		_seen_in_take(spec, probe, seen)
	else:
		for p: int in spec.phases.size():
			for id: StringName in spec.phases[p].attacks:
				if not seen.has(String(id)):
					seen[String(id)] = p
	var ids: Array[String] = seen.keys()
	ids.sort()
	var out: Array[Blow] = []
	for id: String in ids:
		if spec.attacks.has(StringName(id)):
			var b: Blow = Blow.new()
			b.id = StringName(id)
			b.phase = seen[id]
			out.append(b)
	return out


static func _seen_in_take(spec: BossSpec, probe: String, seen: Dictionary[String, int]) -> void:
	var json: JSON = JSON.new()
	if json.parse(FileAccess.get_file_as_string(probe)) != OK or not json.data is Dictionary:
		Log.error("poses", "cannot read %s" % probe)
		return
	var doc: Dictionary = json.data
	var rows: Array = doc.get("rows", [])
	for r: Dictionary in rows:
		var id: String = str(r.get("attack", ""))
		var state: int = roundi(float(str(r.get("state", 0))))
		if state == BossFight.State.WINDUP and id != "" and not seen.has(id):
			seen[id] = spec.phase_for(float(str(r.get("hp", spec.hp))) / spec.hp)
