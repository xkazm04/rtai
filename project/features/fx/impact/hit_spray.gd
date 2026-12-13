class_name HitSpray
extends RefCounted
## n39 impact: a hit that costs a robot hp throws sparks off the struck plate, by the weight of the
## weapon (fx_impact.json robot_hit_light / robot_hit / robot_hit_heavy; robot_kill when it kills):
## a round glances back toward the shooter, a blade's sparks follow the cut through. A hit that
## costs Rivet hp answers the same way at his chest (rivet_hit): he is a robot too. Listens to
## CombatArena.damaged (after the hp moved); the spot is the robot as drawn (SparkBody) when a card
## is drawn for it, else the body's chest above its feet. View only. Humans bleed: not here.

signal sprayed(kind: StringName, at: Vector2, dir: Vector2)

const LIGHT: StringName = &"robot_hit_light"
const PLAIN: StringName = &"robot_hit"
const HEAVY: StringName = &"robot_hit_heavy"
const KILL: StringName = &"robot_kill"
const KILL_BLADE: StringName = &"robot_kill_blade"
const RIVET: StringName = &"rivet_hit"
const RIVET_HARD: StringName = &"rivet_hit_hard"
## A hit that costs Rivet this share of his hp or more is a hard one (FeelCam shakes from here).
const HARD_SHARE: float = 0.15
const CLAW: StringName = &"claw"
## A body sprays at most once per this many ticks (the gatling and the saw land every few).
const GAP_TICKS: int = 5

var arena: CombatArena
var table: ImpactTable
var body: SparkBody = SparkBody.new()
## The robot the last spray came off (null: Rivet): the layer seats the burst on its drawn plate.
var struck: Fighter = null
var _last: Dictionary[int, int] = {}


static func attach(p_arena: CombatArena, p_table: ImpactTable) -> HitSpray:
	var s: HitSpray = HitSpray.new()
	s.arena = p_arena
	s.table = p_table
	@warning_ignore("return_value_discarded")
	p_arena.damaged.connect(s._on_damaged)
	return s


## The row a surviving hit by `weapon` on a robot asks for (&"" = none: fire does not spark).
static func kind_of(weapon: StringName) -> StringName:
	var cls: StringName = RobotHitJolt.shipped().class_of(weapon)
	if cls == &"burn":
		return &""
	if weapon == CLAW:
		return PLAIN
	if cls in [&"blade", &"blunt", &"heavy", &"blast"]:
		return HEAVY
	return LIGHT if cls in [&"light", &"shock"] else PLAIN


## kind_of, moved by what the hit did (the hit's whole factor `k`, as the damage number reads it):
## a resisted hit (a shield, armour of the wrong type) only glances; an effective one bites a
## tier harder.
static func tier(weapon: StringName, k: float) -> StringName:
	var kind: StringName = kind_of(weapon)
	if kind == &"":
		return kind
	match RobotHitJolt.shipped().read(k):
		RobotHitJolt.RESISTED:
			return LIGHT
		RobotHitJolt.EFFECTIVE:
			return HEAVY if kind != LIGHT else PLAIN
	return kind


## The row a killing hit by `weapon` on a robot asks for: one answer bigger than any surviving hit,
## so the last blow never reads smaller than the ones before it. Fire and blasts have their own.
static func kill_of(weapon: StringName) -> StringName:
	var cls: StringName = RobotHitJolt.shipped().class_of(weapon)
	if cls in [&"burn", &"blast"]:
		return &""
	return KILL_BLADE if follows(weapon) else KILL


## A machine, or an act boss (every boss is a robot: sparks, never red).
static func robot(v: Fighter) -> bool:
	return v.machine or v.kind == Fighter.Kind.BOSS


## True when a blade or a fist dealt it: its sparks follow the blow; a round's glance back.
static func follows(weapon: StringName) -> bool:
	return RobotHitJolt.shipped().melee_class.has(weapon)


func _on_damaged(v: Fighter, amount: float, weapon: StringName, _at: Vector2, k: float) -> void:
	var mine: bool = v == arena.rivet
	if not (mine or robot(v)):
		return
	var kind: StringName = tier(weapon, k) if v.alive() else kill_of(weapon)
	if mine:
		kind = RIVET_HARD if amount >= HARD_SHARE * v.max_hp else RIVET
	var row: ImpactTable.Row = table.rows.get(kind)
	if row == null or arena.tick - _last.get(v.id, -GAP_TICKS) < GAP_TICKS:
		return
	_last[v.id] = arena.tick
	var dir: Vector2 = arena.hit_dir.normalized()
	if dir == Vector2.ZERO:
		dir = arena.rivet.pos.direction_to(v.pos) if not mine else -v.facing
	var drawn: Vector3 = Vector3.ZERO if mine else body.locate(v, arena.rivet.pos)
	var at: Vector2 = RivetBeatPose.struck_at(v, dir) if mine else v.pos  # n39 rivet: his side
	if drawn.z > 0.0:  # the chest of the card on screen: the row's lift is already in it
		at = Vector2(drawn.x, drawn.y + row.lift_m)
	struck = null if mine else v
	sprayed.emit(kind, at, dir if mine or follows(weapon) else -dir)
