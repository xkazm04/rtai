class_name SoulWatch
extends RefCounted
## n45 souls-feel: follows every press of a soul key to its end and says what came of it.

const SOULS: Array[StringName] = [
	&"deploy_kerf",
	&"deploy_ohm",
	&"deploy_dent",
	&"deploy_tonnage",
	&"stomp",
	&"stomp_wave",
	&"dent_blast"
]
## A press that has shown nothing after this long has done nothing.
const SOON: int = 60


class Press:
	extends RefCounted
	var tick: int = 0
	var form: StringName = &""
	var foe: Fighter = null
	var foe_m: float = 0.0
	var clock: int = 0
	var out: StringName = &""
	var went: int = -1
	var struck: int = -1
	var refusals: int = 0
	var hits: int = 0
	var kills: int = 0
	var hit_foe: bool = false
	var foe_gone: bool = false
	var note: String = ""


var done: Array[Press] = []
var _open: Array[Press] = []
var _stage: ArenaStage
var _hand: SoulHand


func _init(stage: ArenaStage, hand: SoulHand) -> void:
	_stage = stage
	_hand = hand
	@warning_ignore("return_value_discarded")
	stage.arena.wounded.connect(_wounded)
	@warning_ignore("return_value_discarded")
	stage.arena.kill_landed.connect(_killed)


## Before the tick is played: what the deploy looks like as the key goes down is read after it.
func step() -> void:
	var ghost: GhostDeploy = _stage.pilot.ghosts.deploy
	if _hand.pressed != &"":
		_open.append(_begin(ghost))
	for p: Press in _open.duplicate():
		_follow(p, ghost)


func _begin(ghost: GhostDeploy) -> Press:
	var p: Press = Press.new()
	p.tick = _stage.tick
	p.form = _hand.pressed
	p.foe = _hand.target
	p.foe_m = p.foe.pos.distance_to(_stage.arena.rivet.pos)
	p.clock = ghost.cooldowns.get(p.form, 0)
	p.refusals = ghost.refusals - int(ghost.refused_form == p.form and _refused_now(ghost, p))
	return p


func _refused_now(ghost: GhostDeploy, _p: Press) -> bool:
	return ghost.last_refusal != &"" and ghost.start_tick != _stage.tick


func _follow(p: Press, ghost: GhostDeploy) -> void:
	if p.went < 0:
		# a press once refused stays refused: the soul of a second press is not the first one's
		if p.out == &"" and ghost.start_tick >= p.tick and ghost.form == p.form:
			p.went = ghost.start_tick
			p.out = &"went"
		elif p.out == &"" and ghost.refusals > p.refusals and ghost.refused_form == p.form:
			p.out = StringName("refused:%s" % ghost.last_refusal)
			p.note = "%s %d left" % [ghost.form, ghost.ticks_left]
	elif p.struck < 0:
		if ghost.strike.release_tick >= p.went and ghost.strike.release_form == p.form:
			p.struck = ghost.strike.release_tick
			p.foe_gone = not p.foe.alive() and not p.hit_foe
	var age: int = _stage.tick - p.tick
	if p.went < 0 and age > SOON or p.went >= 0 and _stage.tick - p.went > 75:
		if p.out == &"":
			p.out = &"silent"
		_open.erase(p)
		done.append(p)


func _wounded(foe: Fighter, weapon: StringName) -> void:
	_hit(foe, weapon, false)


func _killed(foe: Fighter, weapon: StringName, _d: Vector2, _at: Vector2, _k: StringName) -> void:
	_hit(foe, weapon, true)


func _hit(foe: Fighter, weapon: StringName, killed: bool) -> void:
	if weapon not in SOULS:
		return
	for p: Press in _open:
		if p.went >= 0 and p.form == _stage.pilot.ghosts.deploy.strike.release_form:
			p.hits += 1
			p.kills += int(killed)
			p.hit_foe = p.hit_foe or foe == p.foe
