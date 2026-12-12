class_name KingDuel
extends RefCounted
## King under `--boss-brain` (data/tables/king.json, docs/bosses/king.md "The duel"): the hp and
## stance retuned for Rivet's duel kit, the rows each phase picks from, the movement block the
## engine's mover reads in each phase, the gang each phase calls, and the phase he steps down off
## the throne at (the court: it is a brawl, not a wait). With the flag off nothing here is read:
## KingMoves.bind arms it only under the flag, so bosses.json's King is the fight, unchanged.

const PATH: String = "res://data/tables/king.json"
const SCHEMA: String = "gtai.king/1"

static var _shared: KingDuel = null

var hp: float = 0.0
var stance: Dictionary = {}
## The id of the phase King leaves the car at.
var step_down: StringName = &""
## The throne-car's turn between attacks (radians per tick) and the row that spins it round.
var turn: float = 0.0
var spin: StringName = &""
## n37: the row that lurches the car at somebody beside it, nose or tail first (&"" = none).
var shunt: StringName = &""
## n37: the `car` block itself (KingCarDrive reads its drive numbers; without them it is inert).
var car: Dictionary = {}
## n37: his rhythm and his memory on foot (KingWits); empty = none.
var rhythm: Dictionary = {}
var memory: Dictionary = {}
## n37: his sidestep and cut-off (KingSteps); empty = none.
var steps: Dictionary = {}
## n38: a tell tracks Rivet until its lock (KingTrack, king.json aim.track); empty = locked at once.
var track: Dictionary = {}
## n38 gap 4: his stagger after a parried or rolled blow, his break-out (KingStagger, KingShrug).
var defence: Dictionary = {}
## n37: how he aims at a circling Rivet (KingLead); empty = as the rows say.
var aim: Dictionary = {}
## n37: the share of Rivet's blade shove he takes on foot, and his throne-car (Fighter.shove_k).
var shove_foot: float = 1.0
var shove_car: float = 1.0
## The turn keys of bosses.json's brain block (BossTurn), laid over the on foot phases' blocks (the
## throne-car keeps its own `car.turn_dps`), and the phase he is on foot from.
var foot_turn: Dictionary = {}
var foot_from: int = 0
## n37: his mass on foot (KingStride: accel_mps2, brake_mps2, arrive_floor_mps); empty = none.
var stride: Dictionary = {}
## Per phase id: {attacks, brain, adds?} as king.json writes them.
var phases: Dictionary[StringName, Dictionary] = {}


static func shipped() -> KingDuel:
	if _shared == null:
		_shared = from_table(DataTable.open(PATH, SCHEMA))
	return _shared


static func from_table(t: DataTable) -> KingDuel:
	var d: KingDuel = KingDuel.new()
	d.hp = t.num(t.raw, "hp")
	d.stance = t.object(t.raw, "stance")
	d.step_down = StringName(t.text(t.raw, "step_down"))
	d.car = t.object(t.raw, "car")
	d.turn = deg_to_rad(t.num(d.car, "turn_dps")) * SimClock.TICK_DT
	d.spin = StringName(t.text(d.car, "spin"))
	d.shunt = StringName(str(d.car.get("shunt", "")))
	d.stride = BossAttack.opt_object(t.raw, "stride")
	d.track = BossAttack.opt_object(BossAttack.opt_object(t.raw, "aim"), "track")
	d.defence = BossAttack.opt_object(t.raw, "defence")
	d.rhythm = BossAttack.opt_object(t.raw, "rhythm")
	d.memory = BossAttack.opt_object(t.raw, "memory")
	d.steps = BossAttack.opt_object(t.raw, "steps")
	d.aim = BossAttack.opt_object(t.raw, "aim")
	d.shove_foot = BossAttack.opt(d.stride, "shove_k", 1.0)
	d.shove_car = BossAttack.opt(d.car, "shove_k", 1.0)
	var rows: Dictionary = t.object(t.raw, "phases")
	for k: Variant in rows.keys():
		var row: Dictionary = t.object(rows, str(k))
		d.phases[StringName(str(k))] = {
			"attacks": t.array(row, "attacks"),
			"brain": t.object(row, "brain"),
			"adds": BossAttack.opt_object(row, "adds"),
			"rhythm": BossAttack.opt_object(row, "rhythm"),
		}
	if not t.ok():
		Log.warn("bosses", "king.json: %s" % ", ".join(t.errors()))
	return d


## Retunes `f`'s own spec (BossSpec.shipped builds one per fight) and body for the duel. Returns
## the index of the phase King steps down at.
func apply(f: BossFight) -> int:
	var s: BossSpec = f.spec
	s.hp = hp
	f.body.max_hp = hp
	f.body.hp = hp
	s.stance = stance
	var foot: int = s.phases.size() - 1
	foot_turn = {}
	for k: String in ["turn_dps", "face_deg"]:
		if s.brain.has(k):
			foot_turn[k] = s.brain[k]
	for i: int in s.phases.size():
		var p: BossSpec.Phase = s.phases[i]
		if p.id == step_down:
			foot = i
		var row: Dictionary = phases.get(p.id, {})
		if row.is_empty():
			continue
		p.attacks.clear()
		for a: Variant in row["attacks"]:
			if s.attacks.has(StringName(str(a))):
				p.attacks.append(StringName(str(a)))
		var adds: Dictionary = row["adds"]
		if not adds.is_empty():
			p.adds_count = roundi(BossAttack.opt(adds, "count", 0.0))
			p.adds_every = BossAttack.ticks(BossAttack.opt(adds, "every_s", 0.0))
			p.adds_max = roundi(BossAttack.opt(adds, "max_total", 0.0))
	foot_from = foot
	return foot


## The movement block of phase `index` (the engine's mover reads f.spec.brain).
func enter(f: BossFight, index: int) -> void:
	var row: Dictionary = phases.get(f.spec.phases[index].id, {})
	if not row.is_empty():
		var shared: Dictionary = row["brain"]
		var block: Dictionary = shared.duplicate()  # the fight's own copy (a breath stretches its gap)
		if index >= foot_from and not foot_turn.is_empty():
			block.merge(foot_turn)
		f.spec.brain = block
