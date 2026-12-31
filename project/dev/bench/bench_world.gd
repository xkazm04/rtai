extends World
## The free-roam World for the city's bench (dev/bench/city_frames.gd): headless it opens the whole
## view all the same, so every node's _process and _draw runs with no window. On time_systems() the
## sim's systems are timed one by one: a SystemMark stands before each and after the last. Marks
## write no state, so the state hash is the game's own.

var marks: Array[SystemMark] = []


func _draws() -> bool:
	return true


## Puts the marks in, once every system is registered.
func time_systems() -> void:
	var out: Array[WorldSystem] = []
	for system: WorldSystem in _loop._systems:
		var script: Script = system.get_script()
		out.append(_mark(script.resource_path.get_file()))
		out.append(system)
	out.append(_mark(""))
	_loop._systems = out


## Each system's mean and worst step in microseconds since the marks went in, and the worst's tick.
func system_rows() -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	for m: SystemMark in marks.slice(0, -1):
		var n: float = maxf(m.steps, 1.0)
		var mean: float = snappedf(m.sum_us / n, 0.1)
		rows.append(
			{"system": m.label, "mean_us": mean, "max_us": m.max_us, "max_tick": m.max_tick}
		)
	return rows


func _mark(label: String) -> SystemMark:
	var m: SystemMark = SystemMark.new()
	m.label = label
	if not marks.is_empty():
		m.before = marks[-1]
	marks.append(m)
	return m


class SystemMark:
	extends WorldSystem
	var label: String = ""
	var before: SystemMark = null
	var at_us: int = 0
	var sum_us: int = 0
	var max_us: int = 0
	var max_tick: int = 0
	var steps: int = 0

	func setup(_ctx: WorldContext) -> void:
		pass

	func step(tick: int, _input: TickInput) -> void:
		at_us = Time.get_ticks_usec()
		if before != null:
			var took: int = at_us - before.at_us
			before.sum_us += took
			if took > before.max_us:
				before.max_us = took
				before.max_tick = tick
			before.steps += 1
