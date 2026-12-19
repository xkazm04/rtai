class_name GhostPilot
extends RefCounted
## Number keys aim individual ghosts. RB selects a ghost for LB. Release to strike. Mastery adds
## T to enter or exit the selected form, using the four stages and their shared Madness meter.

## Rivet's walk while a transformation plays (the body is rebuilding; data-free on purpose: one
## value, judged in the clip).
const MORPH_MOVE_K: float = 0.25

var powers: SoulPowers
var forms: GhostForms
var hauler: HaulerStage
var dent: DentStage
var kerf: KerfStage
var ohm: OhmStage
## n15 hero h-4: Dent's arm jab, a melee press with no car seized (ghost_attacks.json dent.jab).
var jab: DentJab = DentJab.new()
var transforms: int = 0
var deploy: GhostDeploy
var transform_unlocked: bool
## n39: defence pays the souls (a perfect parry or dodge; nothing with the flag off).
var answer: SoulAnswer = SoulAnswer.new()


func _init(table: PowerTable, form_table: GhostFormTable) -> void:
	transform_unlocked = form_table.transform_unlocked
	powers = SoulPowers.new(table)
	forms = GhostForms.new(form_table, powers)
	hauler = HaulerStage.new(table)
	hauler.share(powers)
	dent = DentStage.new(table)
	dent.share(powers)
	kerf = KerfStage.new(table)
	kerf.share(powers)
	deploy = GhostDeploy.new(kerf.attacks, hauler.form)
	ohm = OhmStage.new(table)
	ohm.share(powers)
	var ohm_form: GhostFormDef = form_table.forms.get(OhmStage.GHOST)
	if ohm_form != null:
		ohm.set_electrodes(ohm_form.anchor(&"electrode_l"), ohm_form.anchor(&"electrode_r"))


static func shipped() -> GhostPilot:
	var pilot: GhostPilot = GhostPilot.new(PowerTable.load_default(), GhostFormTable.load_default())
	# These pre-existing fight and movement recordings explicitly request a mastered form.
	var args: ArenaArgs = ArenaArgs.parse()
	if args.text("--film-form") != "" or args.text("--sweep-form") != "":
		pilot.transform_unlocked = true
	if (
		args.text("--bot") == "boss"
		and (args.text("--ghost") != "" or args.text("--servo-ghost") != "")
	):
		pilot.transform_unlocked = true
	return pilot


## True while `id` is the settled form (its attacks may fire).
func settled_in(id: StringName) -> bool:
	return forms.settled() and forms.current() == id


## One tick. Returns the move to use instead of `move_by` (metres this tick).
func drive(
	stage: CollectCallStage,
	c: PlayerCommand,
	actions: PlayerActions,
	press: bool,
	free: bool = true
) -> Vector2:
	var move_by: Vector2 = stage.intent.move_by
	if free and stage.arena.rivet.alive():
		_select(stage, c, actions)
	deploy.dump.stage_now = stage
	if deploy.dump.kerf.chain.relay.left > 0:
		deploy.dump.kerf.chain.relay.view_input = c
	deploy.step(stage, c, actions, forms)
	answer.step(self)
	if not free:
		return move_by
	powers.tick()
	forms.tick()
	var formed: bool = forms.settled() and forms.current() != GhostForms.BASE
	if formed:
		deploy.dump.dread.watch(stage.arena)  # n39: humans run from a full form's strike too
	var tonnage: bool = settled_in(HaulerStage.GHOST)
	move_by = hauler.drive(stage, false, press and tonnage, move_by)
	var in_dent: bool = settled_in(DentStage.GHOST)
	# read before the drive: the press that blows a seized car is not also a jab
	var hands_free: bool = in_dent and dent.car == null
	var seize: bool = in_dent and c.was_pressed(actions, &"fire")
	dent.drive(stage, seize, press and in_dent, stage.arena.rivet.facing, c.aim_m)
	if not in_dent or dent.car != null:
		jab.cancel()
	jab.step(stage, press and hands_free, stage.arena.rivet.facing)
	if in_dent:
		stage.intent.fire_at = Vector2.INF  # Dent's hands are on the car, not on the gun
	if dent.riding():
		move_by = Vector2.ZERO  # he rides the car (DentStage puts him on its roof)
	move_by = kerf.drive(stage, false, press and settled_in(KerfStage.GHOST), c.aim, move_by)
	ohm.drive(stage, false, press and settled_in(OhmStage.GHOST), c.aim)
	if formed:
		deploy.dump.dread.react(deploy, stage.arena.rivet.pos, [] as Array[Fighter])
	var walk: float = stage.arena.tuning.rivet["walk_mps"]
	return move_by * _move_k(walk)


func _select(stage: CollectCallStage, c: PlayerCommand, actions: PlayerActions) -> void:
	var can_enter: bool = (
		c.was_pressed(actions, &"power_hauler")
		and deploy.phase == GhostDeploy.Phase.IDLE
		and not c.is_held(actions, &"ghost_deploy")
		and GhostNumberKeys.pressed(c, actions, forms) == &""
	)
	var all_forms: bool = transform_unlocked or forms.table.story_transform and stage._quest != null
	if can_enter and forms.press_transform(all_forms) == SoulPowers.OK:
		transforms += 1
	elif c.was_pressed(actions, &"power_gearbox"):
		@warning_ignore("return_value_discarded")
		forms.press_next(all_forms)


## True when a form's attacks own the melee press this tick (the pilot skips the claw): Tonnage,
## Dent, Kerf (the blink), Ohm (the bolt), or a transformation (no claw mid-morph).
func owns_melee() -> bool:
	if not forms.settled() or hauler.owns_melee() or settled_in(DentStage.GHOST):
		return true
	return settled_in(KerfStage.GHOST) or settled_in(OhmStage.GHOST)


## The settled light form's speed against Rivet's walk (Tonnage drives its own momentum).
func _move_k(walk_mps: float) -> float:
	if not forms.settled():
		return MORPH_MOVE_K
	var f: GhostFormDef = forms.def()
	if f == null or f.id == HaulerStage.GHOST:
		return 1.0
	return f.top_mps / maxf(0.1, walk_mps)


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(hash(String(forms.from_id) + ">" + String(forms.to_id) + ":" + String(forms.phase)))
	out.put_32(forms.history.size())
	out.put_float(powers.madness)
	hauler.write_state(out)
	dent.write_state(out)
	kerf.write_state(out)
	ohm.write_state(out)
	jab.write_state(out)
	deploy.write_state(out)
	answer.write_state(self, out)
