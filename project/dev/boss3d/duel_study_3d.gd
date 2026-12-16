extends Node
## Six deterministic input policies. The non-pilot runs isolate choices before the first defeat.
const PROFILES: Array[StringName] = [&"still", &"chase", &"strike", &"circle", &"retreat", &"pilot"]
const FILE: String = "res://../build/boss3d/study.json"


func _ready() -> void:
	var rows: Array[Dictionary] = []
	for boss: StringName in DuelScore3D.catalog():
		for profile: StringName in PROFILES:
			rows.append(_run(boss, profile))
	var result: Dictionary = {"schema": "gtai.boss3d_study/1", "rows": rows}
	var file: FileAccess = FileAccess.open(FILE, FileAccess.WRITE)
	get_tree().quit(0 if file and file.store_string(JSON.stringify(result)) else 1)


func _run(boss: StringName, profile: StringName) -> Dictionary:
	var d := DuelState3D.new(boss)
	d.approach = d.ARRIVAL
	var moves: Array[StringName] = []
	var times: Array[int] = []
	var samples: Array[Array] = []
	var reasons: Array[StringName] = []
	var events: Dictionary[StringName, int] = {}
	var repeats: int = 0
	var steps: int = 0
	while steps < (10800 if profile == &"pilot" else 1800) and not d.ended():
		_input_for(d, profile)
		steps += 1
		if &"tell" in d.cues:
			if not moves.is_empty() and moves.back() == d.move.id:
				repeats += 1
			moves.append(d.move.id)
			times.append(steps)
			reasons.append(d.brain.reason)
		for cue: StringName in d.cues:
			events[cue] = events.get(cue, 0) + 1
		if steps % 3 == 0 or d.ended() or not d.cues.is_empty():
			samples.append(_sample(d, steps))
	return {
		"boss": boss,
		"profile": profile,
		"hp": d.hp,
		"hull": d.hull,
		"phase": d.phase,
		"moves": moves,
		"why": reasons,
		"at": times,
		"repeats": repeats,
		"hits": events.get(&"hurt", 0),
		"samples": samples,
		"radius": d.score.radius,
		"returns": d.returns,
		"events": events,
		"steps": steps
	}


func _input_for(d: DuelState3D, profile: StringName) -> void:
	if profile == &"pilot":
		DuelPilot3D.step(d)
		return
	var stick := Vector2.ZERO
	var buttons: int = 0
	if d.tick >= d.INTRO:
		var aim: Vector2 = d.player.direction_to(d.boss)
		match profile:
			&"chase", &"strike":
				stick = aim
				buttons = d.STRIKE if profile == &"strike" else 0
			&"circle":
				stick = (aim.orthogonal() + aim * clampf(d.distance() - 5., -1., 1.)).normalized()
			&"retreat":
				stick = -aim
	d.step(stick, buttons)


# Positions in centimetres. The client draws only recorded geometry and poses.
func _sample(d: DuelState3D, step: int) -> Array:
	var action: StringName = &"jump" if d.air else &""
	if d.hurt > 26:
		action = &"hurt"
	elif d.dodge:
		action = &"dodge"
	elif d.burst:
		action = &"slam" if d.slam else &"ohm"
	elif d.parry:
		action = &"guard"
	elif d.swing:
		action = &"strike"
	var state: StringName = &"aim" if d.left > DuelThreat3D.lock_time(d.move.id) else &"locked"
	if d.tick < d.INTRO:
		state = &"arrival"
	elif d.ended():
		state = &"end"
	elif d.broken:
		state = &"stagger"
	elif -d.left > DuelThreat3D.last(d.move.id):
		state = &"recovery"
	elif d.left <= 0:
		state = &"live"
	var zone: Array[int] = []
	if state in [&"aim", &"locked", &"live"]:
		zone = _zone(d)
	return [
		step,
		roundi(d.player.x * 100),
		roundi(d.player.y * 100),
		roundi(d.boss.x * 100),
		roundi(d.boss.y * 100),
		d.hp,
		d.hull,
		action,
		state,
		zone,
		roundi(d.height() * 100)
	]


func _zone(d: DuelState3D) -> Array[int]:
	var p: DuelPattern3D = d.pattern
	var points: Array[int] = [roundi(d.move.reach * 100)]
	var t: int = maxi(0, -d.left)
	match d.move.id:
		&"drop":
			_add(points, d.target)
		&"sort":
			for i: int in 3:
				if t <= i * p.INTERVAL:
					_add(points, p.marks[i])
		&"sweep":
			for at: int in range(t, p.SWING + 1):
				_add(points, p.sweep_at(at))
		&"clamp":
			for i: int in 2:
				_add(points, p.clamp_at(i, t))
				_add(points, p.clamp_at(i, p.CLOSE))
		&"vent":
			_add(points, p.origin + p.forward * p.THROAT)
			_add(points, p.vent_tip())
		&"pulse":
			points.append(roundi(d.wave() * 100) if d.left <= 0 else 0)
		&"rush":
			_add(points, d.boss)
			_add(points, d.destination())
	return points


func _add(points: Array[int], point: Vector2) -> void:
	points.append(roundi(point.x * 100))
	points.append(roundi(point.y * 100))
