extends RefCounted
## n33 foes: gtai.foes-tracks/1, the dot-clip input. Rivet and every foe sampled every STEP ticks;
## props are the street's static blocking rects (ArenaStage.walls.boxes, every segment seen).

const SCHEMA: String = "gtai.foes-tracks/1"
const STEP: int = 6

var rivet: Array = []
var _props: Dictionary[Rect2, bool] = {}


func observe(stage: ArenaStage) -> void:
	var tick: int = stage.arena.tick
	if tick % STEP != 0:
		return
	var at: Vector2 = stage.arena.rivet.pos
	rivet.append([tick, snappedf(at.x, 0.01), snappedf(at.y, 0.01)])
	for box: Rect2 in stage.walls.boxes:
		_props[box] = true


## `foes`: [{uid, kind, spawn, death, s}] already built by the tally.
func to_dict(run: GauntletRun, foes: Array) -> Dictionary:
	var props: Array = []
	for box: Rect2 in _props:
		var c: Vector2 = box.get_center()
		props.append(
			[
				snappedf(c.x, 0.01),
				snappedf(c.y, 0.01),
				snappedf(box.size.x, 0.01),
				snappedf(box.size.y, 0.01)
			]
		)
	return {
		"schema": SCHEMA,
		"seed": run.seed,
		"profile": String(run.profile),
		"tick_hz": SimClock.TICK_RATE,
		"step": STEP,
		"props": props,
		"rivet": rivet,
		"foes": foes,
	}
