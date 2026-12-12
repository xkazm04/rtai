extends "res://dev/gauntlet/gauntlet.gd"
## n39 impact (dev only): a crowded street take for the before | after pair. The real gauntlet
## (seed, bot, wheel input, wave 1's cops) plus a mob of robots dropped round Rivet at tick 2 and
## again at SECOND_TICK, through the squad AI (real brains, real hits): robots unlock at wave 6 in
## real play, 80 s in, and a Movie Maker take that long is 18 minutes a side. The same seed gives
## the same fight with --impact off and on (the layer is view only).
## Windowed with --pick-view only (the film view steps in _physics_process; headless runs the
## plain batch): Godot --write-movie ... res://dev/n39_impact/street_take.tscn -- --seed=1
## --bot=average --pick-view [--impact=on], as the lane's journal shows.

const SECOND_TICK: int = 620
const FIRST: Array[Vector3] = [
	Vector3(5.0, -2.0, 0),
	Vector3(6.5, 1.5, 0),
	Vector3(8.0, -0.5, 1),
	Vector3(-5.0, 1.0, 0),
	Vector3(-6.5, -1.5, 2),
	Vector3(9.5, 2.0, 1),
]
const SECOND: Array[Vector3] = [
	Vector3(6.0, 0.0, 0),
	Vector3(-6.0, 0.5, 0),
	Vector3(7.5, -2.0, 1),
	Vector3(-7.5, 2.0, 0),
	Vector3(9.0, 1.0, 2),
]
const KINDS: Array[StringName] = [&"robot_thug", &"robot_gunner", &"shield_robot"]


func _physics_process(_delta: float) -> void:
	if session == null:  # headless: the gauntlet ran as a batch in _ready, nothing to stage
		return
	var tick: int = session.tick()
	if tick == 2:
		_drop(FIRST)
	elif tick == SECOND_TICK:
		_drop(SECOND)
	super._physics_process(SimClock.TICK_DT)


## Each row: an offset from Rivet (x, y metres) and the kind (z, an index into KINDS).
func _drop(rows: Array[Vector3]) -> void:
	var arena: CombatArena = session.stage.arena
	for row: Vector3 in rows:
		var off: Vector2 = Vector2(row.x, row.y)
		var h: Fighter = arena.squad_ai.spawn_member(
			arena, arena.rivet.pos + off, KINDS[int(row.z)]
		)
		h.facing = -off.normalized()
	Log.info(
		"gauntlet",
		(
			"street take: %d dropped at tick %d, %d hostiles"
			% [rows.size(), arena.tick, arena.hostiles.size()]
		)
	)
