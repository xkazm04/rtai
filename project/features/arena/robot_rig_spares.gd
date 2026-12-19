class_name RobotRigSpares
extends RefCounted
## d40 frames: a robot wave arrives without building its first rig on the arrival frame.
## ArenaRobotRigs built each robot's CutRig (ThugPlan, FoeLooks) the first frame the robot stood
## in the arena: 11-18 ms on that frame (gauntlet seed 1: the pouncer at wave 2 with the night on,
## the war machine at wave 5 with it off), on top of the street's step to the next block. FightWarm
## names the kinds the next wave will bring (BossIntel.next_kinds) and the kinds standing; for a
## machine kind among them one spare rig is built, hidden, one a frame, between waves (nobody
## alive) and not within QUIET frames of that kind's last take, and the arrival takes it. The
## spare is the same build as the arrival's (the same plan, the same variant; place and facing
## are set on the take), moved to the end of the host's children as a fresh add_child would be:
## the print is the same.

## Frames after a take or a build of a kind before its next spare is built (a wave's burst).
const QUIET: int = 120

## Kinds FightWarm says are coming or standing (cleared at each fight's attach).
static var wanted: Dictionary[StringName, bool] = {}
static var _machines: Dictionary[StringName, bool] = {}
static var _loaded: bool = false

## Spares built and taken (tests, the journal).
var built: int = 0
var taken: int = 0
var _spare: Dictionary[StringName, CutRig] = {}
var _last: Dictionary[StringName, int] = {}
var _frame: int = 0


## A new fight's view: the last fight's kinds are not coming.
func _init() -> void:
	wanted.clear()


## FightWarm's hook: `kind` is coming (a machine kind gets a spare).
static func want(kind: StringName) -> void:
	if is_machine(kind):
		wanted[kind] = true


## True for an enemies.json kind drawn on a robot rig (machine, or a robot body).
static func is_machine(kind: StringName) -> bool:
	if not _loaded:
		_loaded = true
		for row: Dictionary in FightWarm._table(FightWarm.ENEMIES).get("archetypes", []):
			if row.get("machine", false) == true or str(row.get("body", "")) == "robot":
				_machines[StringName(str(row.get("id", "")))] = true
	return _machines.has(kind)


## The robot rig of `kind` under `host`, as ArenaRobotRigs has always built it.
static func build(host: Node, kind: StringName) -> CutRig:
	var rig: CutRig = CutRig.new()
	host.add_child(rig)
	rig.setup(FoeLooks.robot_plan(kind, ThugPlan.build(), rig), RigVariant.rivet())
	return rig


## Each frame (ArenaRobotRigs._process): at most one spare built, for a wanted kind without one,
## and only while nobody stands alive in `arena` (between waves, under the pick card: a build
## mid-fight moved the 11-30 ms frame into the fight instead of off it).
func step(host: Node, arena: CombatArena = null) -> void:
	_frame += 1
	if arena != null and not quiet(arena):
		return
	for kind: StringName in wanted:
		if _spare.has(kind) or _frame - _last.get(kind, -QUIET) < QUIET:
			continue
		var rig: CutRig = build(host, kind)
		rig.visible = false
		_spare[kind] = rig
		_last[kind] = _frame
		built += 1
		return


## True while no hostile of `arena` is alive.
static func quiet(arena: CombatArena) -> bool:
	for h: Fighter in arena.hostiles:
		if h.alive():
			return false
	return true


## The spare of `kind` made the newest child of `host` and shown, or null (then build one).
func take(host: Node, kind: StringName) -> CutRig:
	var rig: CutRig = _spare.get(kind, null)
	_last[kind] = _frame
	if rig == null or not is_instance_valid(rig):
		return null
	@warning_ignore("return_value_discarded")
	_spare.erase(kind)
	host.move_child(rig, -1)
	rig.visible = true
	taken += 1
	return rig
