class_name FinaleCue
extends RefCounted
## A visual decision made once while the last visible card and the fighter still agree.
## weapon is the resolved source (including a fire patch), not the name of its drawing row.

const HUMANS: Array[StringName] = [
	&"patrol_cop", &"contractor", &"riot_cop", &"swat", &"rocket_trooper"
]
const MACHINES: Array[StringName] = [
	&"robot_thug",
	&"robot_gunner",
	&"shield_robot",
	&"sentry_turret",
	&"pouncer",
	&"winch",
	&"lobber",
	&"snapper"
]

var victim: int
var actor: StringName
var weapon: StringName
var family: StringName
var machine: bool
var fixed: bool
var carried: bool
var origin: Vector2
var facing: Vector2
var forward: Vector2
var side: float
var velocity: Vector2
var at_tick: int
var hold: FinaleHold  ## n43 claw: this body is held and thrown


static func family_of(source: StringName) -> StringName:
	match source:
		&"pistol", &"machine_pistol", &"assault-rifle", &"assault_rifle", &"gloria", &"gatling":
			return &"impact"
		&"hand_cannon", &"rocket_launcher", &"mini_nuke":
			return &"heavy"
		&"claw":
			return &"claw"
		&"katana", &"plasma_sword", &"chainsaw":
			return &"blade"
		&"electro_gun", &"electro_baton", &"claw_shock":
			return &"electric"
		&"burn", &"molotov", &"flamethrower":
			return &"fire"
		&"plasma_rifle", &"ray_gun", &"homing_shard":
			return &"energy"
	return &""


## n44: a robot under Tonnage's press goes flat on its own fall sheet; without it the press only
## squeezed the standing frame. A human's press death is KillCrushFx, a bolted sentry keeps its own.
static func pressed(e: KillEvent) -> bool:
	if e.weapon != &"stomp" or e.archetype == &"sentry_turret":
		return false
	return MACHINES.has(e.archetype) and KillCrushFx.falls()


static func capture(e: KillEvent, speed: Vector2, tick: int) -> FinaleCue:
	var family_id: StringName = family_of(e.weapon)
	if pressed(e):
		family_id = &"crush"
	if family_id == &"" or not (HUMANS.has(e.archetype) or MACHINES.has(e.archetype)):
		return null
	var cue: FinaleCue = FinaleCue.new()
	cue.victim = e.victim_id
	cue.actor = e.archetype
	cue.weapon = e.weapon
	cue.family = family_id
	cue.machine = MACHINES.has(e.archetype)
	cue.fixed = e.archetype == &"sentry_turret"
	cue.facing = e.facing.normalized()
	cue.forward = e.dir.normalized()
	if cue.forward.is_zero_approx():
		cue.forward = -cue.facing if not cue.facing.is_zero_approx() else Vector2.RIGHT
	cue.side = signf(cue.forward.x)
	if absf(cue.forward.x) < 0.1:
		cue.side = -1.0 if cue.facing.x > 0 else 1.0
	cue.velocity = Vector2.ZERO if cue.fixed else speed
	cue.carried = cue.velocity.length() > 0.8
	cue.origin = e.at * SimConst.PX_PER_M
	cue.at_tick = tick
	return cue


func name_of() -> StringName:
	var body: String = "machine" if machine else "human"
	var variant: String = "carry" if carried else "plant"
	return StringName("%s_%s_%s" % [body, family, "mount" if fixed else variant])
