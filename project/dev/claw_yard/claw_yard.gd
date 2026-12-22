extends "res://dev/gauntlet/gauntlet.gd"
## n43 claw: one staged case after another on the real gauntlet street (dev only).
##   node tools/film/take.mjs claw_yard --unit=tick --from=60 --seconds=16 --out=<mp4>
##     -- --pick-view --yard=finish --kinds=patrol_cop,robot_thug --claw-n43=on
## --yard=finish|rake|chain|parry, or play: the real waves and the bot (--bot-style=duel), nothing
## staged, the trace follows whoever he finishes; --kinds=<archetypes, cycled>; --octs=<0..7,
## cycled: 0 right, 2 toward the camera>; --dist=<m>; --crowd=<n> stands n more foes behind the
## first; --walk=1 walks on after the blow; --pitch=55|70; --trace=<abs csv>; --zoom-ppm=<n>.

const KNOWN: PackedStringArray = [
	"--seed",
	"--bot",
	"--pick",
	"--waves",
	"--result",
	"--pick-view",
	"--wave-timeout",
	"--yard",
	"--kinds",
	"--octs",
	"--dist",
	"--crowd",
	"--walk",
	"--pitch",
	"--trace",
	"--zoom-ppm",
	"--cases",
]
const OWN_FIRST: int = 7
const FIRST_TICK: int = 60
const CASE_TICKS: int = 110
## Ticks into a case: the foe breaks, the first press.
const BREAK_AT: int = 6
const PRESS_AT: int = 24

var _yard: String = "finish"
var _kinds: PackedStringArray = ["patrol_cop"]
var _octs: PackedStringArray = ["0", "1", "2", "3", "4", "5", "6", "7"]
var _dist: float = 1.7
var _crowd: int = 0
var _walk: bool = false
var _pitch: int = 70
var _cases: int = 8
var _trace_path: String = ""
var _trace: ClawYardTrace = null
var _foe: Fighter = null
var _last: int = -1
var _home: Vector2 = Vector2.ZERO


func _invalid_arg(args: ArenaArgs) -> String:
	args.values["--bot"] = args.text("--bot", "average")
	var rest: ArenaArgs = ArenaArgs.new()
	for flag: String in args.values:
		var own: int = KNOWN.find(flag)
		if own < OWN_FIRST:
			rest.values[flag] = args.values[flag]
	_yard = args.text("--yard", "finish")
	_kinds = args.text("--kinds", "patrol_cop").split(",")
	_octs = args.text("--octs", "0,1,2,3,4,5,6,7").split(",")
	_dist = args.text("--dist", "1.7").to_float()
	_crowd = args.text("--crowd", "0").to_int()
	_walk = args.text("--walk", "0") == "1"
	_pitch = args.text("--pitch", "70").to_int()
	_cases = args.text("--cases", str(_octs.size())).to_int()
	_trace_path = args.text("--trace")
	camera_ppm = args.text("--zoom-ppm", "64").to_float()
	return super._invalid_arg(rest)


func _bot() -> GauntletPilot:
	return super._bot() if _yard == "play" else ClawYardPilot.new() as GauntletPilot


func _run_headless() -> void:
	_open_view(true)


func _open_view(_film: bool) -> void:
	if _yard != "play":
		waves._composer = FoeLabComposer.make(session.world.context().rng, "pouncer")
		(waves._composer as FoeLabComposer).roster.assign([&"patrol_cop"])
	super._open_view(true)
	if _pitch == 55:
		ViewMode.select("tilt")
	if not _trace_path.is_empty():
		_trace = ClawYardTrace.open(_trace_path, session.stage.arena, cast)
		add_child(_trace)


func _physics_process(_frame: float) -> void:
	if session != null and session.tick() != _last and _yard != "play":
		_last = session.tick()
		_stage_tick(_last)
	super._physics_process(0.0)  # the base steps the session, not the frame


func _stage_tick(tick: int) -> void:
	var arena: GauntletCombat = session.stage.arena
	arena._ordinary = true  # the lab's encounter id is not the gauntlet's
	arena.wave_live = true
	for h: Fighter in arena.hostiles:  # the wave's own man waits far off, so the wave stays live
		if h != _foe and h.alive() and not h.has_meta(&"yard"):
			h.pos = arena.rivet.pos + Vector2(16.0, 0.0)
			StanceBreak.hold(arena, h, 4)
	if tick < FIRST_TICK:
		return
	var n: int = (tick - FIRST_TICK) / CASE_TICKS
	if n >= _cases:
		get_tree().quit(0)
		return
	_case_tick(arena, n, (tick - FIRST_TICK) % CASE_TICKS)


func _case_tick(arena: CombatArena, n: int, t: int) -> void:
	var me: ClawYardPilot = pilot as ClawYardPilot
	var dir: Vector2 = Vector2.from_angle(_octs[n % _octs.size()].to_int() * PI / 4.0)
	if t == 0:
		_begin(arena, n, dir)
	me.aim = dir
	me.melee = false
	me.guard = false
	me.move = Vector2.ZERO
	if view != null:
		view.focus = _home
	match _yard:
		"parry":
			_parry(arena, me, t)
		"chain":
			_calm(arena, t, false)
			me.melee = t >= PRESS_AT and t < PRESS_AT + 40 and t % 3 == 0
		"rake":
			_calm(arena, t, false)
			me.melee = t >= PRESS_AT and t < PRESS_AT + 60 and t % 3 == 0
		_:
			_calm(arena, t, true)
			me.melee = t == PRESS_AT
			if _walk and t > PRESS_AT + 8 and t < PRESS_AT + 50:
				me.move = dir.rotated(PI * 0.5)


func _begin(arena: CombatArena, n: int, dir: Vector2) -> void:
	for h: Fighter in arena.hostiles.duplicate():
		if h.has_meta(&"yard") and h.alive():
			_retire(arena, h)
	_home = Vector2(8.0 + n * 5.0, 0.0)
	arena.rivet.pos = _home
	arena.rivet.hp = arena.rivet.max_hp
	_foe = _stand(arena, _home + dir * _dist, StringName(_kinds[n % _kinds.size()]), -dir)
	for i: int in _crowd:
		var off: Vector2 = dir.rotated((i - (_crowd - 1) * 0.5) * 0.9) * (_dist + 1.6)
		@warning_ignore("return_value_discarded")
		_stand(arena, _home + off, StringName(_kinds[n % _kinds.size()]), -dir)
	Log.info(
		"yard",
		"case %d tick %d oct %s %s" % [n, arena.tick, _octs[n % _octs.size()], _foe.archetype]
	)


func _retire(arena: CombatArena, h: Fighter) -> void:
	@warning_ignore("return_value_discarded")
	arena.squad_ai.minds.erase(h.id)
	@warning_ignore("return_value_discarded")
	arena.squad_ai._wave.erase(h)
	arena.hostiles.erase(h)


func _stand(arena: CombatArena, at: Vector2, kind: StringName, face: Vector2) -> Fighter:
	var h: Fighter = arena.squad_ai.spawn_member(arena, at, kind)
	h.pos = at  # the spawn scatters
	h.facing = face
	h.set_meta(&"yard", at)
	return h


## Everyone of the case stands where he was put; `broken`: the first one's stance is gone.
func _calm(arena: CombatArena, t: int, broken: bool) -> void:
	for h: Fighter in arena.hostiles:
		if not h.has_meta(&"yard") or not h.alive():
			continue
		if broken and h == _foe and t == BREAK_AT:
			@warning_ignore("return_value_discarded")
			StanceBreak.take(arena, h, 1000.0)
		if not arena.duel.stance.broken(h.id):
			StanceBreak.hold(arena, h, 3)


## The first foe fights: the guard goes up as his blow is due, then the answer is pressed.
func _parry(arena: CombatArena, me: ClawYardPilot, _t: int) -> void:
	if not _foe.alive():
		return
	me.aim = arena.rivet.pos.direction_to(_foe.pos)
	var tell: StanceTell = StanceTell.of(arena, _foe)
	me.guard = tell != null and tell.left <= 4
	me.melee = arena.duel.stance.broken(_foe.id) and arena.tick % 4 == 0
