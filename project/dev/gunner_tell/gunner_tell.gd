extends Node
## n45 gunner tell (dev): the robot gunner alone on a gauntlet block, the camera nailed down. Five
## times he walks up to one mark (that is scripted) and plants and fires his salvo there by his own
## brain: at a Rivet south, south-east, east, north-east and north of him, so all five drawn
## facings show. Rivet does not answer and is not hurt. `--tell-crowd=1` puts three other foes
## round him, `--tell-pitch=55` is the camera of a boss fight. One log line an event, with ticks.
## Usage: node tools/dev/run.mjs project/dev/gunner_tell/gunner_tell.tscn --windowed
## --gunner-tell-n45=on

const KNOWN_FLAGS: PackedStringArray = [
	"--tell-seed", "--tell-zoom", "--tell-pitch", "--tell-crowd", "--tell-dist", "--tell-gun"
]
const FROM: int = 30
const AFTER: int = 45
const LONGEST: int = 420
const WALK: int = 70
const PACE_M: float = 0.032
const AT_RIVET: Array[Vector2] = [
	Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(1, -1), Vector2(0, -1)
]
const CROWD: Dictionary[StringName, Vector2] = {
	&"patrol_cop": Vector2(-3.0, 1.2),
	&"contractor": Vector2(-2.6, -1.8),
	&"riot_cop": Vector2(2.4, 1.9)
}

var session: GauntletSession
var view: GauntletView
var gunner: Fighter
var _args: ArenaArgs
var _cast: ArenaRigs = ArenaRigs.new()
var _mark: Vector2
var _near: Dictionary[Fighter, Vector2] = {}
var _said: String = ""
var _turn: int = 0
var _since: int = FROM


func _ready() -> void:
	_args = ArenaArgs.parse()
	var run: GauntletRun = GauntletRun.new()
	run.seed = _args.text("--tell-seed", "1").to_int()
	session = GauntletSession.open_street(Events, Data, run, InputSource.new())
	var block: GauntletSegment = session.street.current()
	_mark = _open_ground(block)
	var rivet: Fighter = session.stage.arena.rivet
	rivet.max_hp = 1.0e6
	rivet.hp = rivet.max_hp
	if _args.text("--tell-gun", "1") != "0":
		var armed: bool = session.bonuses.apply({"kind": "weapon", "ref": &"machine_pistol"})
		assert(armed)
	add_child(session.world)
	view = GauntletView.new(session.street)
	view.px_per_m = _args.number("--tell-zoom", SimConst.PX_PER_M)
	view.focus = _mark
	view.bind(session.stage, CollectCallWorld.new(session.stage), null)
	add_child(view)
	view.hud_view.visible = false
	add_child(_cast)
	if not _cast.attach(session.stage, view, session.world.context()):
		Log.error("gunner_tell", "rigs did not attach")
	if _cast.ghost_view != null:
		_cast.ghost_view.hud.visible = false
	_cast_all()
	process_priority = -1000


## The first spot of the block from which he sees all five places Rivet will stand in.
func _open_ground(block: GauntletSegment) -> Vector2:
	var map: GuardRouteMap = session.stage.arena.guard_map
	var dist: float = _args.number("--tell-dist", 4.0)
	for x: int in range(6, int(block.length_m) - 6):
		for y: int in range(-4, 5):
			var at: Vector2 = Vector2(block.start_x + x, y * 0.5)
			var open: bool = true
			for way: Vector2 in AT_RIVET:
				var rivet: Vector2 = at + way.normalized() * dist
				open = open and map.sight_line(at, rivet) and map.region().has_point(rivet)
				open = open and map.clear_line(at, at - way.normalized() * PACE_M * WALK)
			if open:
				Log.info("gunner_tell", "mark %s of block %s" % [at, block.id])
				return at
	Log.error("gunner_tell", "no open ground in this block")
	return Vector2(block.start_x + block.length_m * 0.42, 0.4)


func _cast_all() -> void:
	gunner = _spawn(FoeGunnerCardView.ID, _mark)
	if _args.text("--tell-crowd", "0") != "0":
		for kind: StringName in CROWD:
			_near[_spawn(kind, _mark + CROWD[kind])] = _mark + CROWD[kind]
	if _args.text("--tell-pitch") == "55":
		ViewMode.shared().set_pitch(55.0)
		ViewMode.shared().art = "p55"


func _spawn(kind: StringName, at: Vector2) -> Fighter:
	var arena: CombatArena = session.stage.arena
	var foe: Fighter = arena.squad_ai.spawn_member(arena, at, kind)
	foe.pos = at
	return foe


## Before the world's tick: who stands where. What he does from the mark on is his own brain's.
func _process(_delta: float) -> void:
	var arena: CombatArena = session.stage.arena
	var mind: SquadMind = arena.squad_ai.mind_for(gunner)
	_next_turn(arena.tick, mind.agent.shot_tick)
	var into: int = arena.tick - _since
	var way: Vector2 = AT_RIVET[_turn].normalized()
	arena.rivet.pos = _mark + way * _args.number("--tell-dist", 4.0)
	arena.rivet.hp = arena.rivet.max_hp
	gunner.hp = gunner.max_hp
	if into < WALK:
		gunner.cooldown = maxi(WALK - into, 2)
		_place(gunner, mind, _mark - way * PACE_M * maxi(WALK - into, 0))
		gunner.facing = way
		mind.agent.facing = way
	for foe: Fighter in _near:
		_place(foe, arena.squad_ai.mind_for(foe), _near[foe])
		foe.cooldown = 60
		foe.hp = foe.max_hp
	_say(_turn, mind)


## The salvo is out and he has let go of the cannon (or he never fired): the next facing.
func _next_turn(tick: int, shot: int) -> void:
	var spent: bool = shot > _since and gunner.burst_left == 0 and tick - shot > AFTER
	if not spent and tick - _since < LONGEST or _turn == AT_RIVET.size() - 1:
		return
	if not spent:
		Log.warn("gunner_tell", "facing %d never fired" % _turn)
	_turn += 1
	_since = tick


func _place(foe: Fighter, mind: SquadMind, at: Vector2) -> void:
	foe.pos = at
	mind.agent.pos = at
	mind.agent.vel = Vector2.ZERO


func _say(turn: int, mind: SquadMind) -> void:
	var tick: int = session.stage.arena.tick
	var now: String = "walks"
	if gunner.tell_left > 0:
		now = "winds up"
	elif mind.agent.shot_tick == tick:
		now = "shell %d" % (5 - gunner.burst_left)
	elif mind.agent.shot_tick >= 0 and tick - mind.agent.shot_tick < 8:
		return
	if now != _said:
		_said = now
		Log.info("gunner_tell", "facing %d tick %d %s" % [turn, tick, now])
