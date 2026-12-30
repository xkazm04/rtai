extends "res://dev/solid_bodies/solid_lab.gd"
## n45 stumble: Rivet walks through four patrol cops who stand still, each looking another way: at
## him, up the street, down the street, away from him. The same walk with the flag off and on.
## One line at the end: how far the boot a man stands on travels over the ground while it is down.
## --lab-side=<m>: how far off his line they stand (default 0.25, alternating); --lab-out=<file>:
## the boot lines also go there; --lab-rival: the wound cells instead of the stumble's drawings.

const SIDE_FLAG: String = "--lab-side"
const OUT_FLAG: String = "--lab-out"
## The way that lost: the wound's own thrown-back cells (HumanReact stagger) played on the shove.
const RIVAL_WAY: String = "--lab-rival"
## Rivet stands still; each man is met by a thrown body (ClawThrow._reel) from another side.
const THROWN: String = "--lab-thrown"
const THROWN_TICK: int = 20
const LOOKS: Array[Vector2] = [Vector2.LEFT, Vector2.UP, Vector2.DOWN, Vector2.RIGHT]
const FIRST_M: float = 3.0
const APART_M: float = 3.4
const WALK_TICKS: int = 170

var _side: float = 0.25
var _out: String = ""
var _rival: bool = false
var _thrown: bool = false
var _homes: Array[Vector2] = []
var _boots: Dictionary[int, Vector2] = {}
var _beats: Dictionary[int, int] = {}
var _slid: Dictionary[int, float] = {}
var _went: Dictionary[int, Vector2] = {}
var _hurt: Dictionary[int, bool] = {}


func _invalid_arg(args: ArenaArgs) -> String:
	_side = args.text(SIDE_FLAG, "0.25").to_float()
	args.values[LAB_FLAG] = "walk_man"
	_out = args.text(OUT_FLAG)
	_rival = args.has(RIVAL_WAY)
	_thrown = args.has(THROWN)
	for own: String in [SIDE_FLAG, OUT_FLAG, RIVAL_WAY, THROWN]:
		@warning_ignore("return_value_discarded")
		args.values.erase(own)
	return super._invalid_arg(args)


func hold(stage: ArenaStage, tick: int) -> void:
	var arena: CombatArena = stage.arena
	if arena.hostiles.size() < LOOKS.size():
		return
	if _start < 0:
		_line_up(arena, tick)
	for i: int in arena.hostiles.size():
		var foe: Fighter = arena.hostiles[i]
		if i >= LOOKS.size():  # the rest of the wave is not in the picture
			foe.pos = _origin + Vector2(60.0, 0.0)
			continue
		if _thrown and tick >= _start + THROWN_TICK:
			if tick == _start + THROWN_TICK:
				var body: ClawThrow = ClawThrow.new()
				body.line = LOOKS[i].rotated(PI * 0.75)
				body._reel(arena, foe)
			_went[i] = foe.pos - _homes[i]
			continue
		foe.pos = _homes[i] + arena.solid.shoved.get(foe.id, Vector2.ZERO)
		foe.facing = LOOKS[i]
		foe.swing_left = 0
		foe.tell_left = 0
		foe.burst_left = 0
		foe.cooldown = 60
		_went[i] = foe.pos - _homes[i]
		var mind: SquadMind = arena.squad_ai.mind_for(foe)
		mind.agent.vel = Vector2.ZERO
		mind.agent.pos = foe.pos
		mind.agent.token = false
		if mind.agent.state == EnemyAgent.State.WINDUP:
			mind.agent.enter(EnemyAgent.State.ENGAGE)
	if tick == _stick.from + WALK_TICKS:
		_report(arena)
		waves.done = true


func _line_up(arena: CombatArena, tick: int) -> void:
	_start = tick
	_stick.from = tick + LEAD_TICKS
	_origin = Vector2(arena.rivet.pos.x + 6.0, 0.0)
	arena.rivet.pos = _origin
	if _thrown:
		_stick.go = Vector2.ZERO
	for i: int in LOOKS.size():
		var off: float = _side if i % 2 == 0 else -_side
		_homes.append(_origin + Vector2(FIRST_M + APART_M * i * (0.6 if _thrown else 1.0), off))


func _report(arena: CombatArena) -> void:
	var lines: Array[String] = []
	for i: int in LOOKS.size():
		var line: String = "looks %s, went %s, planted boot slid %.1f cm"
		var slid: float = _slid.get(arena.hostiles[i].id, 0.0) * 100.0
		lines.append(line % [LOOKS[i], _went[i].snapped(Vector2.ONE * 0.01), slid])
		Log.info("stumble", lines[i])
	if not _out.is_empty():
		var file: FileAccess = FileAccess.open(_out, FileAccess.WRITE)
		if file == null or not file.store_string("\n".join(lines) + "\n"):
			Log.error("stumble", "cannot write %s" % _out)


func _process(_delta: float) -> void:
	if cast != null and _start >= 0 and not waves.done:
		if _rival:
			_wound()
		_measure_boots()
	super._process(SimClock.TICK_DT)


func _wound() -> void:
	for i: int in LOOKS.size():
		var foe: Fighter = session.stage.arena.hostiles[i]
		var rig: CutRig = cast.rigs.rig_for(foe.id)
		var way: Vector2 = _went.get(i, Vector2.ZERO)
		if rig != null and way.length() > StumbleView.LEAST_M and not _hurt.has(foe.id):
			_hurt[foe.id] = true
			HumanReact.on(rig).play(rig, &"stagger", way, cast.react.pipe.table)


## The drawn sole nearest the ground point it had last frame: with the flag on the stumble's boot,
## else the walk card's own registered sole. A new drawing is a new step, not a slide.
func _measure_boots() -> void:
	var view: StumbleView = cast.find_child("StumbleView", true, false) as StumbleView
	for i: int in LOOKS.size():
		var foe: Fighter = session.stage.arena.hostiles[i]
		var rig: CutRig = cast.rigs.rig_for(foe.id)
		if rig == null or rig.head_card == null:
			continue
		var card: Sprite2D = rig.head_card
		var step: StreetStumble = view.stumbling(foe.id) if view != null else null
		var beat: int = 100 + card.frame + card.vframes * 100 if step == null else step.beat
		var sole: Vector2 = step.shoe if step != null else card.global_position
		if step == null and card.has_meta(FoeFootprint.SOLE):
			var mark: Vector2 = card.get_meta(FoeFootprint.SOLE)
			sole = card.global_transform * mark
		if _beats.get(foe.id, -1) == beat and _boots.has(foe.id):
			var by: float = _boots[foe.id].distance_to(sole) / SimConst.PX_PER_M
			_slid[foe.id] = _slid.get(foe.id, 0.0) + by
		_boots[foe.id] = sole
		_beats[foe.id] = beat
