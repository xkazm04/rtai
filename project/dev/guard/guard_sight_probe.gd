extends Node
## wk 04 AI-16: quest 1 played through the bound input (as scenario_quest1_input) with
## `--city-cover` forced on, counting guard tells and bursts started while
## StageCells.first_solid blocks the guard's line to Rivet (the bar: 0), and logging the
## guards every LOG_TICKS (position, blocked by the route map, line clear by first_solid).
## Usage: godot --headless --path project res://dev/guard/guard_sight_probe.tscn
##   -- --out=<abs .json> [--cover=on|off] [--ticks=90000]

const KNOWN_FLAGS: PackedStringArray = ["--out", "--cover", "--ticks"]
const LOG_TICKS: int = 1800

var _blocked_starts: int = 0
var _starts: int = 0
var _was: Dictionary[int, bool] = {}
var _hp: float = -1.0
var _damage: float = 0.0


func _ready() -> void:
	var a: ArenaArgs = ArenaArgs.parse()
	for flag: String in a.values:
		if not KNOWN_FLAGS.has(flag):
			printerr("guard_sight_probe: unknown argument %s" % flag)
			get_tree().quit(2)
			return
	var out: String = a.text("--out")
	if not out.is_absolute_path():
		printerr("guard_sight_probe: needs --out=<abs .json>")
		get_tree().quit(2)
		return
	StageCover.mode = StringName(a.text("--cover", "on"))
	_run.call_deferred(out, int(a.number("--ticks", 90000.0)))


func _run(out: String, cap: int) -> void:
	var game: Quest1Game = (load("res://boot/quest1.tscn") as PackedScene).instantiate()
	game.save_path = ""
	game.settings_path = ""
	get_tree().root.add_child(game)
	game.boot()
	game.card.start_button.pressed.emit()
	var s: Quest1Session = game.session
	s.world.set_process(false)
	var driver: CollectCallInputDriver = CollectCallInputDriver.new(s.stage, s.system)
	var rows: Array[Dictionary] = []
	while not driver.done() and s.tick() < cap:
		driver.act()
		s.step()
		_count(s.stage)
		if s.tick() % LOG_TICKS == 0:
			rows.append(_row(s))
	var result: Dictionary = {
		"schema": "gtai.guard-sight/1",
		"cover": String(StageCover.mode),
		"paid": s.paid(),
		"tick": s.tick(),
		"beat": s.beat_id(),
		"starts": _starts,
		"starts_blocked": _blocked_starts,
		"rivet_hp": s.stage.arena.rivet.hp,
		"rivet_damage": snappedf(_damage, 0.01),
		"rows": rows,
	}
	var f: FileAccess = FileAccess.open(out, FileAccess.WRITE)
	var ok: bool = f.store_string(JSON.stringify(result, " ", false) + "\n")
	f.close()
	game.free()
	get_tree().quit(0 if ok else 1)


## A start = a guard's tell or burst going from idle to on this tick.
func _count(stage: CollectCallStage) -> void:
	var rivet: Vector2 = stage.arena.rivet.pos
	if _hp >= 0.0:
		_damage += maxf(0.0, _hp - stage.arena.rivet.hp)
	_hp = stage.arena.rivet.hp
	for g: Fighter in stage.arena.hostiles:
		var busy: bool = g.alive() and (g.tell_left > 0 or g.burst_left > 0)
		if busy and not _was.get(g.id, false):
			_starts += 1
			if stage.cells != null and stage.cells.first_solid(g.pos, rivet) != Vector2.INF:
				_blocked_starts += 1
		_was[g.id] = busy


func _row(s: Quest1Session) -> Dictionary:
	var stage: CollectCallStage = s.stage
	var guards: Array[String] = []
	for g: Fighter in stage.arena.hostiles:
		if not g.alive():
			continue
		var line: bool = (
			stage.cells == null
			or stage.cells.first_solid(g.pos, stage.arena.rivet.pos) == Vector2.INF
		)
		var blocked: bool = g.pursuit != null and g.pursuit.blocked()
		guards.append(
			(
				"%d (%.1f,%.1f) d%.1f %s%s"
				% [
					g.id,
					g.pos.x,
					g.pos.y,
					g.pos.distance_to(stage.arena.rivet.pos),
					"sees" if line else "wall",
					" routing" if blocked else ""
				]
			)
		)
	return {
		"tick": s.tick(),
		"beat": s.beat_id(),
		"rivet": "%.1f,%.1f" % [stage.arena.rivet.pos.x, stage.arena.rivet.pos.y],
		"hp": stage.arena.rivet.hp,
		"guards": guards
	}
