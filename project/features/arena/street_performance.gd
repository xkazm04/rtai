class_name StreetPerformance
extends Node
## One additive acting pass per street. Restore the unmodified drawing before live rigs
## step again. Never restore a dead actor: the death side still needs the last drawn pose.

const FLAG: String = "--acting-n42"
const LEADS: Array[StringName] = [&"patrol_cop", &"contractor", &"robot_thug", &"robot_gunner"]
const OTHERS: Array[StringName] = [&"riot_cop", &"swat", &"rocket_trooper", &"shield_robot"]

var host: ArenaRigs
var arena: GauntletCombat
var shape: bool
var timing: bool
var _drawn: Dictionary[Fighter, StreetPerformancePose] = {}


class Restore:
	extends Node
	var acting: StreetPerformance

	func _process(_delta: float) -> void:
		acting.restore()


static func attach(drawer: RigHost, stage: CombatArena) -> void:
	if not LaunchArgs.on(FLAG) or not stage is GauntletCombat or not drawer is ArenaRigs:
		return
	var pass_now: StreetPerformance = StreetPerformance.new()
	pass_now.host = drawer as ArenaRigs
	pass_now.arena = stage as GauntletCombat
	pass_now.shape = LaunchArgs.value(FLAG) != "timing"
	pass_now.timing = LaunchArgs.value(FLAG) != "shape"
	if pass_now.shape:
		StreetParts.prepare()
		StreetStand.prepare()
	pass_now.process_priority = drawer.rigs.process_priority + 3
	var restore_pass: Restore = Restore.new()
	restore_pass.acting = pass_now
	restore_pass.process_priority = RigTickOrder.RIG_PRIORITY
	pass_now.add_child(restore_pass)
	drawer.add_child(pass_now)


func regular() -> bool:
	return GauntletCombat.regular_wave(arena)


func takes(h: Fighter) -> bool:
	return actor(h, arena)


static func actor(h: Fighter, stage: CombatArena) -> bool:
	if not h.alive() or h.brain_owned or h.kind != Fighter.Kind.GUARD:
		return false
	if stage.squad_ai == null or not stage.squad_ai.owns(h):
		return false
	return h.archetype in LEADS or h.archetype in OTHERS or NewFoes.is_kind(h.archetype)


## Also used where a whole sheet is selected before its normal placement.
static func showing(h: Fighter, stage: CombatArena, study: String) -> bool:
	if not LaunchArgs.on(FLAG):
		return false
	var mode: String = LaunchArgs.value(FLAG)
	return (
		(mode == "on" or mode == study) and GauntletCombat.regular_wave(stage) and actor(h, stage)
	)


static func quiet(h: Fighter, stage: CombatArena) -> bool:
	return showing(h, stage, "timing") and MotionPolicy.reduced()


func restore() -> void:
	for h: Fighter in _drawn:
		if h.alive():
			_drawn[h].restore()


func _process(_delta: float) -> void:
	var ordinary: bool = regular()
	var calm: bool = MotionPolicy.reduced()
	for h: Fighter in _drawn.keys():
		if not ordinary or not h.alive() or not arena.hostiles.has(h):
			@warning_ignore("return_value_discarded")
			_drawn.erase(h)
	for h: Fighter in arena.hostiles:
		if not ordinary or not takes(h):
			continue
		var beat: StreetPerformancePose = _drawn.get(h)
		if beat == null:
			beat = StreetPerformancePose.new()
			_drawn[h] = beat
		beat.read(h, arena, calm)
		if not _busy(h):
			_draw_body(beat, h)


func _busy(h: Fighter) -> bool:
	if host.hidden.has(h.id) or host.gone.has(h.id):
		return true
	if arena.duel != null and arena.duel.stance != null and arena.duel.stance.broken(h.id):
		return true
	return arena.squad_ai.gaits.close.striking(h.id)


func _draw_body(beat: StreetPerformancePose, h: Fighter) -> void:
	var rig: CutRig = host.robots.rig_for(h.id)
	var card: Sprite2D
	if rig != null:
		card = RobotDeaths.card_of(rig)
	else:
		rig = host.rigs.rig_for(h.id)
		if rig != null and StreetWalkerCards.hides_parts(rig) and not StreetWalkerFall.down(rig):
			card = rig.head_card
		if rig == null:
			card = host._cast.card_for(h.id)
			if card == null or not card.visible:
				card = host.wave_cards.card_for(h.id)
	if card != null and card.is_visible_in_tree() and card.texture != null:
		if card.has_meta(SquadCarPose.CELL):
			var cover: Sprite2D = card.get_meta(SquadCarPose.CELL)
			if cover.is_visible_in_tree():
				return
		beat.draw_card(card, shape, timing)
	elif rig != null and rig.is_visible_in_tree() and ViewMode.shared().is_flat():
		beat.draw_rig(rig, shape, timing)


## Spare and fresh rigs are built at the origin. Plant at the new world mark
## before the first gait step or the two feet walk in from the old origin.
static func start_flat_robot(rig: CutRig, h: Fighter, stage: CombatArena) -> void:
	if not LaunchArgs.on(FLAG) or LaunchArgs.value(FLAG) == "timing":
		return
	if not ViewMode.shared().is_flat() or not GauntletCombat.regular_wave(stage):
		return
	if not h.alive() or h.brain_owned or h.kind != Fighter.Kind.GUARD:
		return
	if h.archetype not in [&"robot_thug", &"robot_gunner", &"shield_robot", &"sentry_turret"]:
		return
	var toes: Vector2 = rig.fwd() * rig.plan.foot_fwd * CutRig.SC
	for side: int in 2:
		rig.sides[side].plant(rig.hip_world(side) + toes)
	# The first draw can precede the first 60 Hz update.
	RigGait.step(rig, 0.0)
	RigPose.step(rig)
