extends Node2D
## n45 servo-duel (dev; runs without a window): fights against Servo with the boss bot, one seed
## after the other in one engine, one sim tick a frame, and every tick what his rig drew (LookRig).
## One JSON: a row a tick, the blows that met Rivet, and the sim's hash each second.
## Usage: node tools/dev/run.mjs servo_look --fixed-fps=60 -- --boss=servo --look-out=<abs .json>
##   [--look-seeds=1,2] [--look-seconds=60] [the arena's boss and bot flags]

const KNOWN_FLAGS: PackedStringArray = ["--look-out", "--look-seeds", "--look-seconds"]
const SCHEMA: String = "gtai.servo-look/1"

var _args: ArenaArgs
var _seeds: PackedStringArray = []
var _runs: Array[Dictionary] = []
var _s: ArenaSession = null
var _boss: BossHook = null
var _rig: LookRig = null
var _rows: Array[Array] = []
var _course: PackedStringArray = []
var _tick: int = 0


func _ready() -> void:
	_args = ArenaArgs.parse()
	_seeds = _args.text("--look-seeds", "1").split(",")
	_open.call_deferred()


func _open() -> void:
	RunMemory.restore({})
	_s = ArenaSession.open(Events, Data, _seeds[_runs.size()].to_int())
	for h: ArenaHook in _s.stage.hooks:
		if h is BossHook:
			_boss = h
	_s.world.loop().set_input(BossBot.new(_s.stage, _s.actions))
	_rig = LookRig.new()
	_rig.px = Ink.PX_PER_M
	_rig.fight = _boss.fight
	_rig.stance = _boss.stance
	_rig.rack = (_boss.fight.moves as ServoMoves).swarm.rack
	add_child(_rig)
	_rows = []
	_course = []
	_tick = 0


func _process(_delta: float) -> void:
	if _s == null:
		return
	if _rig.drawn > 0:
		_note()
	if _tick % SimClock.TICK_RATE == 0:
		@warning_ignore("return_value_discarded")
		_course.append(_s.world.loop().state_hash())
	var most: int = roundi(_args.number("--look-seconds", 60.0) * SimClock.TICK_RATE)
	if _tick >= most or (_boss.defeated_tick >= 0 and _boss.defeated_tick < _tick - 60):
		_close()
		return
	_tick += 1
	_s.step()
	_rig.pose(_tick)


## tick, state, blow, t, phase, body x y, Rivet x y, drawn body x y, facing, left pad x y,
## right pad x y, left foot x y t, right foot x y t, lift, hurt, dealt, in a box, scale.
func _note() -> void:
	var f: BossFight = _boss.fight
	var r: Fighter = _s.stage.arena.rivet
	var row: Array = [_tick, f.state, String(f.attack.id) if f.attack != null else "", f.t, f.phase]
	for v: Vector2 in [f.body.pos, r.pos, _rig.body_at] as Array[Vector2]:
		row.append_array([_cm(v.x), _cm(v.y)])
	row.append(snappedf(rad_to_deg(_rig.face.angle()), 0.1))
	for v: Vector2 in _rig.pads_at:
		row.append_array([_cm(v.x), _cm(v.y)])
	for i: int in 2:
		row.append_array([_cm(_rig.legs.pos[i].x), _cm(_rig.legs.pos[i].y), _rig.legs.t[i]])
	row.append_array([snappedf(_rig.hover.level, 0.01), int(f.body.hurt_tick == f.now())])
	row.append_array(
		[snappedf(_boss.dealt, 0.1), int(_boxed(f.body.pos)), snappedf(_rig._k, 0.001)]
	)
	_rows.append(row)


func _boxed(at: Vector2) -> bool:
	for b: Rect2 in _s.stage.walls.boxes:
		if b.grow(0.6).has_point(at):
			return true
	return false


static func _cm(v: float) -> float:
	return snappedf(v, 0.01)


func _close() -> void:
	var run: Dictionary = {"seed": _seeds[_runs.size()].to_int(), "ticks": _tick}
	run["won"] = _boss.defeated_tick >= 0
	run["deaths"] = _s.stage.deaths
	run["told"] = _boss.telemetry()
	run["course"] = _course
	run["rows"] = _rows
	_runs.append(run)
	Log.info("servo-look", "seed %d: %d ticks, won %s" % [run["seed"], _tick, run["won"]])
	_s.close()
	_s = null
	_rig.queue_free()
	if _runs.size() < _seeds.size():
		_open.call_deferred()
		return
	var out: Dictionary = {"schema": SCHEMA, "runs": _runs}
	var file: FileAccess = FileAccess.open(_args.text("--look-out"), FileAccess.WRITE)
	var ok: bool = file != null and file.store_string(JSON.stringify(out))
	get_tree().quit(0 if ok else 1)
