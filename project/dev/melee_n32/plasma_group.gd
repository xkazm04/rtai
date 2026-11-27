extends ArenaGame
## n32 melee 02a: hits per swing of the plasma sword on a group of four standing dummies at 1.6 m,
## spread across +-80 deg in front of Rivet (facing 0). --swings (20) first swings, one per press,
## counting each dummy once per swing and the damage the swing dealt; prints one PLASMA_GROUP line
## (and writes --result). With --melee-sweep the drawn sweep's sector, without it the old cone.
## Headless. Dummies as in sweep_clip: pinned, gun cold, unkillable.

const KNOWN_FLAGS: PackedStringArray = [
	"--swings", "--melee-sweep", "--plasma-wide", "--result", "--blade"
]
const DUMMY: StringName = &"patrol_cop"
const FROM: Vector2 = Vector2(-24, 26)
const DEGS: Array[float] = [-80.0, -27.0, 27.0, 80.0]
const REACH_M: float = 1.6
const WARM: int = 60
const GAP: int = 8
const TAIL: int = 20

var swings: int = 20
var blade: StringName = &"plasma_sword"
var _dummies: Array[Fighter] = []
var _offsets: Array[Vector2] = []
var _origin: Vector2 = Vector2.ZERO
var _pressed: int = 0
var _idle: int = 0
var _busy_ticks: int = 0
var _hit: Dictionary = {}
var _per_swing: Array[int] = []
var _damage: float = 0.0
var _result: String = ""
var _full: float = 0.0


func _ready() -> void:
	super()
	process_priority = -1000
	session.world.set_process(false)
	session.live.viewport = null
	var args: ArenaArgs = ArenaArgs.parse()
	swings = int(args.number("--swings", 20.0))
	blade = StringName(args.text("--blade", "plasma_sword"))
	_result = args.text("--result", "")


func _process(_delta: float) -> void:
	var tick: int = session.tick()
	if tick < WARM:
		if tick == 2:
			_arm()
		if tick == 3:
			OpeningFilmPad.scroll(session.live)
		session.step()
		return
	if _dummies.is_empty():
		_setup()
	var melee: PlayerMelee = session.pilot.melee
	var press: bool = _wants_press(melee)
	if melee.busy():
		_busy_ticks += 1
	_pin()
	OpeningFilmPad.sticks(Vector2.ZERO, Vector2.RIGHT)
	OpeningFilmPad.button(&"fire", 1.0 if press else 0.0)
	session.step()
	_lost()
	if press and _pressed > 1:
		_close_swing()
	if _pressed >= swings and not melee.busy() and _idle > TAIL:
		_close_swing()
		_finish()


func _wants_press(melee: PlayerMelee) -> bool:
	if melee.busy():
		_idle = 0
		return false
	_idle += 1
	var wait: int = melee.combo.table.combo_window_ticks + GAP
	if _pressed >= swings or (_pressed > 0 and _idle <= wait):
		return false
	_pressed += 1
	_idle = 0
	return true


func _close_swing() -> void:
	_per_swing.append(_hit.size())
	_hit.clear()


func _finish() -> void:
	var total: int = 0
	for n: int in _per_swing:
		total += n
	var secs: float = float(_busy_ticks) * SimClock.TICK_DT
	var line: Dictionary = {
		"blade": String(blade),
		"sweep": MeleeSweep.on,
		"swings": _per_swing.size(),
		"hits_per_swing": float(total) / maxf(1.0, float(_per_swing.size())),
		"per_swing": _per_swing,
		"damage": _damage,
		"swing_s": secs,
		"dps": _damage / maxf(secs, 0.001),
	}
	var text: String = JSON.stringify(line)
	Log.info("plasma_group", "PLASMA_GROUP " + text)
	if _result != "":
		var f: FileAccess = FileAccess.open(_result, FileAccess.WRITE)
		if f != null:
			@warning_ignore("return_value_discarded")
			f.store_string(text)
	get_tree().quit(0)


func _arm() -> void:
	var ids: Array[StringName] = [blade]
	for hook: ArenaHook in session.stage.hooks:
		if hook is ArenaArsenal:
			@warning_ignore("return_value_discarded")
			(hook as ArenaArsenal).arm(ids, false)


func _setup() -> void:
	var arena: CombatArena = session.stage.arena
	arena.hostiles.clear()
	session.stage.pit.standing.clear()
	session.stage.pit.points.clear()
	arena.rivet.hp = 100000.0
	arena.rivet.max_hp = arena.rivet.hp
	_origin = session.plan.base + FROM
	arena.rivet.pos = _origin
	arena.rivet.facing = Vector2.RIGHT
	for deg: float in DEGS:
		_offsets.append(Vector2.from_angle(deg_to_rad(deg)) * REACH_M)
	for off: Vector2 in _offsets:
		var d: Fighter = arena.squad_ai.spawn_member(arena, _origin + off, DUMMY)
		d.max_hp = 1000000.0
		d.hp = d.max_hp
		d.facing = -off.normalized()
		session.stage.pit.standing.append(d)
		_dummies.append(d)


## Counts the dummies that lost hp this tick against the hp _pin left them (and the damage).
func _lost() -> void:
	for d: Fighter in _dummies:
		var drop: float = _full - d.hp
		if drop > 0.0:
			_damage += drop
			_hit[d.get_instance_id()] = true


func _pin() -> void:
	var arena: CombatArena = session.stage.arena
	for i: int in _dummies.size():
		var d: Fighter = _dummies[i]
		d.pos = _origin + _offsets[i]
		d.hp = d.max_hp
		_full = d.max_hp
		d.cooldown = 100
		var mind: SquadMind = arena.squad_ai.mind_for(d)
		if mind != null:
			mind.agent.pos = d.pos
			mind.agent.facing = d.facing
			mind.agent.cooldown = 100
