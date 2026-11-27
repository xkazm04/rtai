extends ArenaGame
## n32 melee 01a: the enemy-round probe. The real arena (real ShotDraw, real StageAudio) with
## Rivet standing still and unhurt, and ONE shooter (--shooter=cop|swat|gunner: patrol_cop's
## pistol, swat's rifle, robot_gunner's cannon) pinned SHOOTER_M metres to his right, firing at
## him with its own gun. Logs every new round (`round_probe shot tick=N ...`), and with
## --stills=<dir> saves a reference frame before the first round and frames STILL_AFTER ticks
## after each of the first STILL_ROUNDS rounds (lossless, for the pixel measure). Ends at RUN_TICKS.
## tools/melee/round_clips.mjs films it (Movie Maker, 64 and 32 px/m).

const KNOWN_FLAGS: PackedStringArray = [
	"--shooter", "--ppm", "--cam-lock", "--clean", "--enemy-brain", "--seed", "--stills"
]
const RUN_TICKS: int = 840
const SHOOTERS: Dictionary[String, StringName] = {
	"cop": &"patrol_cop", "swat": &"swat", "gunner": &"robot_gunner"
}
const FROM: Vector2 = Vector2(-24, 26)
const SHOOTER_M: float = 10.0
const WARM: int = 60
## A slow round (the cannon, 11 m/s) needs a second frame to be in the crop box.
const STILL_AFTER: PackedInt32Array = [12, 30]
const STILL_ROUNDS: int = 6

var shooter: Fighter = null
var _origin: Vector2 = Vector2.ZERO
var _seen: Dictionary[Shot, bool] = {}
var _stills: RoundProbeStills = null


func _ready() -> void:
	super()
	process_priority = -1000
	session.world.set_process(false)
	session.live.viewport = null
	var args: ArenaArgs = ArenaArgs.parse()
	if args.text("--stills") != "":
		_stills = RoundProbeStills.new(self, args.text("--stills"))
	Log.info("round_probe", "shooter %s" % args.text("--shooter", "cop"))


func _process(_delta: float) -> void:
	var tick: int = session.tick()
	if tick >= WARM and shooter == null:
		_setup()
	if shooter != null:
		_pin()
	session.step()
	if shooter != null:
		_watch(tick)
	if _stills != null:
		_stills.step(tick)
	if tick >= RUN_TICKS:
		Log.info("round_probe", "done tick=%d" % tick)
		get_tree().quit(0)


func _setup() -> void:
	var arena: CombatArena = session.stage.arena
	arena.hostiles.clear()
	# the dev arena's roster keeps the shared rifle; the street's production roster fires each
	# archetype's own gun (n31 lever 5), so the probe turns that switch on.
	arena.squad_ai.pit.roster.own_weapons = true
	session.stage.pit.standing.clear()
	session.stage.pit.points.clear()
	arena.rivet.hp = 100000.0
	arena.rivet.max_hp = arena.rivet.hp
	_origin = session.plan.base + FROM
	arena.rivet.pos = _origin
	arena.rivet.facing = Vector2.RIGHT
	var key: String = ArenaArgs.parse().text("--shooter", "cop")
	shooter = arena.squad_ai.spawn_member(arena, _origin + Vector2(SHOOTER_M, 0.0), SHOOTERS[key])
	shooter.facing = Vector2.LEFT
	Log.info("round_probe", "setup tick=%d %s weapon=%s" % [session.tick(), key, shooter.weapon])


## Rivet and the shooter hold their marks every tick; the shooter's gun is its own.
func _pin() -> void:
	var arena: CombatArena = session.stage.arena
	arena.rivet.pos = _origin
	arena.rivet.hp = arena.rivet.max_hp
	shooter.pos = _origin + Vector2(SHOOTER_M, 0.0)
	var mind: SquadMind = arena.squad_ai.mind_for(shooter)
	if mind != null:
		mind.agent.pos = shooter.pos


func _watch(tick: int) -> void:
	for s: Shot in session.stage.arena.shots:
		if s.from_rivet or _seen.has(s):
			continue
		_seen[s] = true
		Log.info("round_probe", "shot tick=%d size=%s weapon=%s" % [tick, s.size, s.weapon])
		if _stills != null and _seen.size() <= STILL_ROUNDS:
			for after: int in STILL_AFTER:
				_stills.want(tick + after)
