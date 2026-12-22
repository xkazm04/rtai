extends "res://dev/gauntlet/gauntlet.gd"
## n44 solid: staged contacts on the gauntlet's street. --lab=<case> (or several, comma separated,
## headless only) places enemies who stand still, sends Rivet at them with a scripted stick, and
## logs one line: how close he came, how far he got, when he was out. LAB below is the whole list:
## [who, where round the origin (m), Rivet's start (m), the stick, the button pressed at
## PRESS_TICK].

const LAB_FLAG: String = "--lab"
const PPM_FLAG: String = "--lab-ppm"
const Rival = preload("res://dev/solid_bodies/size_rival.gd")
## The approach that lost: today's resolver with the fight's sizes.
const RIVAL_FLAG: String = "--solid-rival"
const PRESS_TICK: int = 30
const PLAY_TICKS: int = 150
const LEAD_TICKS: int = 40
const RING: String = "ring"

const LAB: Dictionary[String, Array] = {
	"walk_man": [[&"patrol_cop"], [Vector2.ZERO], Vector2(-3.0, 0.0), Vector2.RIGHT, &""],
	"walk_man_side": [[&"patrol_cop"], [Vector2(0.0, 0.3)], Vector2(-3.0, 0.0), Vector2.RIGHT, &""],
	"walk_robot": [[&"robot_thug"], [Vector2.ZERO], Vector2(-3.0, 0.0), Vector2.RIGHT, &""],
	"walk_winch": [[&"winch"], [Vector2.ZERO], Vector2(-3.0, 0.0), Vector2.RIGHT, &""],
	"walk_winch_side": [[&"winch"], [Vector2(0.0, 0.3)], Vector2(-3.0, 0.0), Vector2.RIGHT, &""],
	"sprint_man": [[&"patrol_cop"], [Vector2.ZERO], Vector2(-5.0, 0.0), Vector2.RIGHT, &"sprint"],
	"sprint_winch": [[&"winch"], [Vector2.ZERO], Vector2(-5.0, 0.0), Vector2.RIGHT, &"sprint"],
	"dash_man": [[&"patrol_cop"], [Vector2.ZERO], Vector2(-5.0, 0.0), Vector2.RIGHT, &"dash"],
	"roll_winch": [[&"winch"], [Vector2(1.5, 0.0)], Vector2(-3.0, 0.0), Vector2.RIGHT, &"roll"],
	"ring_men_walk": [[&"patrol_cop"], [], Vector2.ZERO, Vector2.LEFT, &""],
	"ring_men_roll": [[&"patrol_cop"], [], Vector2.ZERO, Vector2.LEFT, &"roll"],
	"ring_robots_walk": [[&"winch"], [], Vector2.ZERO, Vector2.LEFT, &""],
	"ring_robots_roll": [[&"winch"], [], Vector2.ZERO, Vector2.LEFT, &"roll"],
	"ring_robots_down": [[&"winch"], [], Vector2.ZERO, Vector2(0.0, -1.0), &"roll"],
}


class Stick:
	extends GauntletPilot
	var go: Vector2 = Vector2.ZERO
	var press: StringName = &""
	var from: int = 1 << 40
	var actions: PlayerActions

	func sample(tick: int) -> TickInput:
		var t: int = tick - from
		if t < 0:
			return TickInput.new()
		var held: bool = press == &"sprint" or (t >= PRESS_TICK and t < PRESS_TICK + 4)
		var bits: int = 1 << actions.bit(press) if press != &"" and held else 0
		return TickInput.new(
			bits, roundi(go.x * TickInput.AXIS_MAX), roundi(go.y * TickInput.AXIS_MAX)
		)


class Cast:
	extends FoeLabComposer

	func _init(reg: RngRegistry, rules: DataTable, rows: Array, who: Array[StringName]) -> void:
		super(reg, rules, rows)
		roster = who


static var named: String = ""

var _case: String = ""
var _stick: Stick = Stick.new()
var _origin: Vector2
var _set_out: Vector2
var _at: Array[Vector2] = []
var _start: int = -1
var _least: float = INF
var _worst_step: float = 0.0
var _was: Vector2
var _free_at: int = -1
var _foe_way: float = 0.0


func _ready() -> void:
	var args: ArenaArgs = ArenaArgs.parse()
	var cases: String = args.text(LAB_FLAG, "all")
	if DisplayServer.get_name() != "headless" or not named.is_empty():
		super._ready()
		return
	for one: String in LAB.keys() if cases == "all" else Array(cases.split(",")):
		named = one
		var run_one: Node = (load(scene_file_path) as PackedScene).instantiate()
		add_child(run_one)
		run_one.queue_free()
	named = ""
	get_tree().quit(0)


func _invalid_arg(args: ArenaArgs) -> String:
	_case = named if not named.is_empty() else args.text(LAB_FLAG)
	args.values["--bot"] = "average"
	camera_ppm = args.text(PPM_FLAG, "64").to_float()
	var rest: ArenaArgs = ArenaArgs.new()
	for flag: String in args.values:
		if flag not in [LAB_FLAG, PPM_FLAG, RIVAL_FLAG]:
			rest.values[flag] = args.values[flag]
	return super._invalid_arg(rest) if LAB.has(_case) else "%s=%s" % [LAB_FLAG, _case]


func _bot() -> GauntletPilot:
	return _stick


func _arrange(args: ArenaArgs) -> void:
	if args.has(RIVAL_FLAG):
		session.stage.arena.solid = Rival.new()
	var row: Array = LAB[_case]
	var kinds: Array = row[0]
	var spots: Array = row[1]
	var who: Array[StringName] = []
	who.assign(kinds)
	_at.assign(spots)
	if _at.is_empty():
		for i: int in 5:
			who.append(who[0])
		var r: float = 1.0 if _case.contains("men") else 1.15
		for i: int in 6:  # a half ring of five and one behind; the wall closes the rest
			_at.append(Vector2.from_angle(PI + PI * i / 5.0) * r)
	_stick.go = row[3]
	_stick.press = row[4]
	_stick.actions = session.actions
	var rules: DataTable = DataTable.open(GauntletStreet.TABLE, GauntletStreet.SCHEMA)
	var rows: DataTable = DataTable.open(EnemyRoster.TABLE, EnemyRoster.SCHEMA)
	waves._composer = Cast.new(
		session.world.context().rng, rules, rows.array(rows.raw, "archetypes"), who
	)
	_street_end()
	session.stage.hooks.append(Stand.new(self))


## Walk him to the first block's far side at once: the wave opens there.
func _street_end() -> void:
	session.stage.arena.rivet.pos = Vector2(session.street.current().end_x() + 1.0, 0.0)


class Stand:
	extends ArenaHook
	var _lab: Node

	func _init(lab: Node) -> void:
		_lab = lab

	func step(stage: ArenaStage, tick: int) -> void:
		_lab.call(&"hold", stage, tick)

	func write_state(_out: StreamPeerBuffer) -> void:
		pass


## After every tick: the cast is placed once, then stands (a stun that never ends).
func hold(stage: ArenaStage, tick: int) -> void:
	var arena: CombatArena = stage.arena
	var row: Array = LAB[_case]
	if arena.hostiles.size() < _at.size():
		return
	if _start < 0:
		_start = tick
		_stick.from = tick + LEAD_TICKS
		_origin = Vector2(arena.rivet.pos.x + 6.0, 0.0)
		if _case.begins_with(RING):
			var road: Rect2 = session.street.current().road_bounds(arena.rivet.radius_m)
			_origin.y = road.end.y
		_set_out = _origin + (row[2] if row[2] is Vector2 else Vector2.ZERO)
		arena.rivet.pos = _set_out
		_was = arena.rivet.pos
		for i: int in _at.size():
			arena.hostiles[i].pos = _origin + _at[i]
		Log.info("lab", "%s set at tick %d %s" % [_case, tick, _origin])
	for foe: Fighter in arena.hostiles:
		arena.squad_ai.mind_for(foe).stun_until = tick + 10
		foe.swing_left = 0
	_measure(arena, tick)


func _measure(arena: CombatArena, tick: int) -> void:
	var at: Vector2 = arena.rivet.pos
	var near: float = INF
	for foe: Fighter in arena.hostiles:
		near = minf(near, foe.pos.distance_to(at))
	_least = minf(_least, near)
	_worst_step = maxf(_worst_step, at.distance_to(_was))
	_was = at
	if _free_at < 0 and near > 1.4 and at.distance_to(_origin) > 1.6 and tick > _stick.from:
		_free_at = tick - _stick.from
	if tick == _stick.from + PLAY_TICKS:
		var foe: Fighter = arena.hostiles[0]
		(
			Log
			. info(
				"lab",
				(
					"%-18s least %.2f m, Rivet went %s, foe went %s, longest step %.2f, out at %d"
					% [
						_case,
						_least,
						(at - _set_out).snapped(Vector2.ONE * 0.01),
						(foe.pos - _origin - _at[0]).snapped(Vector2.ONE * 0.01),
						_worst_step,
						_free_at,
					]
				)
			)
		)
		waves.done = true
