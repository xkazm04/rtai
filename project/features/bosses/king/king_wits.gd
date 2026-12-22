class_name KingWits
extends RefCounted
## n37: what the King does with his head on foot (--boss-brain): his rhythm (KingRhythm: strings
## and breaths), his memory (KingMemory: what worked comes back) and the reactions each phase
## owns (king.json phases.<id>.brain.reactions: the car answers with the car's rows, never with
## a plate jab from the throne). KingMoves calls watch() every tick and idle() between blows.

var rhythm: KingRhythm = KingRhythm.new()
var memory: KingMemory = KingMemory.new()
var lead: KingLead = KingLead.new()  # he aims where a circling Rivet will be
## n38 gap 4: a parried or rolled blow leaves him open; a stream of hits is broken out of.
var stagger: KingStagger = KingStagger.new()
var shrug: KingShrug = KingShrug.new()
## How the blow he is recovering from was met (KingMemory's outcome; &"" before any): the view
## shows a parried plate knocked aside.
var met: StringName = &""
var swaps: int = 0
var _base: Dictionary = {}
var _was_state: BossFight.State = BossFight.State.IDLE
var _was_t: int = 0
var _blocked: int = 0
var _freed: bool = false
var _swapped: Array[BossReactions.Row] = []
## The movement block whose gap a breath stretched, and the gap it had.
var _stretched: Dictionary = {}
var _gap: float = 0.0


func _init(d: KingDuel = null) -> void:
	if d != null:
		_base = d.rhythm
		memory = KingMemory.new(d.memory)
		lead = KingLead.new(d.aim)
		stagger = KingStagger.new(BossAttack.opt_object(d.defence, "stagger"))
		shrug = KingShrug.new(BossAttack.opt_object(d.defence, "shrug"))


## A phase begins: its rhythm over the fight's, and its own reactions.
func enter(f: BossFight, row: Dictionary) -> void:
	var breaths: int = rhythm.breaths
	rhythm = KingRhythm.new(_base)
	rhythm.breaths = breaths  # the fight's count, for the telemetry
	rhythm.set_from(BossAttack.opt_object(row, "rhythm"))
	_stretched = {}
	_swapped = []
	lead.hook(f)
	if f.brain != null and f.spec.brain.has("reactions"):
		var was: BossReactions = f.brain.reactions
		f.brain.reactions = BossReactions.new(f.spec.brain)
		f.brain.reactions.latencies = was.latencies  # the fight's telemetry runs on
		f.brain.reactions.fired = was.fired
		f.brain.reactions.missed = was.missed


## Every tick, before the fight's own step: a tell that began, a blow that ended.
func watch(f: BossFight) -> void:
	var a: BossAttack = f.attack
	var brain: BossBrain = f.brain
	if f.state == BossFight.State.WINDUP and f.t == 1:
		rhythm.blow()
		_relax(f)
		_blocked = brain.blocked if brain != null else 0  # n38: the blow's blocks are counted from here
	if f.state == BossFight.State.RECOVER and f.t == 1 and a != null:
		var parried: bool = _was_state == BossFight.State.ACTIVE and _was_t < a.active
		var blocked: bool = brain != null and brain.blocked > _blocked
		met = KingMemory.outcome(f.landed, parried, blocked)
		memory.mind = BossMind.of(f)
		memory.note(f.spec, a, met)
		if met == KingMemory.LANDED or met == KingMemory.BLOCKED:
			rhythm.landed()  # n38: he presses on a Rivet who did not parry or dodge
		_adapt(brain)
	stagger.tick(f, met, f.was_met and not f.landed)
	var km: KingMoves = f.moves as KingMoves
	if km != null and km.car_at != Vector2.INF:  # on foot
		@warning_ignore("return_value_discarded")
		shrug.tick(f, stagger.reeling())
	_freed = _freed or (f.state == BossFight.State.IDLE and _was_state != BossFight.State.IDLE)
	_was_state = f.state
	_was_t = f.t


## What Rivet keeps beating he stops feeding him (king.json memory.swap): while the row `from`
## is remembered under `below`, the reactions that threw it throw `to` instead (a parried jab
## answers the next wind-up with the slam, which no parry takes), and back once it has faded.
func _adapt(brain: BossBrain) -> void:
	var swap: Dictionary = memory.swap
	if brain == null or swap.is_empty():
		return
	var from: StringName = StringName(str(swap.get("from", "")))
	var to: StringName = StringName(str(swap.get("to", "")))
	var beaten: bool = memory.factor(from) <= BossAttack.opt(swap, "below", 0.0)
	for r: BossReactions.Row in brain.reactions.rows:
		if r.move == (from if beaten else to) and (beaten or _swapped.has(r)):
			r.move = to if beaten else from
			if beaten:
				_swapped.append(r)
				swaps += 1
			else:
				_swapped.erase(r)


## Between blows on foot. True when he spent the tick breathing (he moved himself).
func idle(f: BossFight, brain: BossBrain, stride: KingStride) -> bool:
	var read: BossRead = brain.seen
	if _freed:  # his first free tick after a blow (a daze may have eaten the state's tick 1)
		_freed = false
		if rhythm.ends(read.hp_frac < rhythm.press_hp):
			brain.chain_from = &""  # the string is over: nothing chains off its last blow
			_stretch(f)
	if not rhythm.breathing():
		_relax(f)
		return false
	var to: Vector2 = read.rel / read.dist if read.dist > 0.01 else f.body.facing
	brain.mover.face(f, brain, to)
	var side: float = 1.0 if rhythm.breaths % 2 == 0 else -1.0
	var step: Vector2 = rhythm.step_dir(to, read.dist, side) * rhythm.breath_mps
	f.body.pos = stride.carry(f.body.pos, f.body.pos + step * SimClock.TICK_DT, INF)
	return true


## The breath is a longer gap on this phase's own movement block (KingDuel.enter hands the fight
## a copy), so openings and reactions, which skip the gap, still fire.
func _stretch(f: BossFight) -> void:
	if rhythm.left <= 0:
		return
	_stretched = f.spec.brain
	_gap = BossAttack.opt(_stretched, "gap_s", 0.0)
	_stretched["gap_s"] = float(rhythm.left) * SimClock.TICK_DT


func _relax(f: BossFight) -> void:
	if not _stretched.is_empty() and is_same(_stretched, f.spec.brain):
		_stretched["gap_s"] = _gap
	_stretched = {}


func telemetry() -> Dictionary:
	return {
		"breaths": rhythm.breaths,
		"memory": memory.tally.duplicate(),
		"swaps": swaps,
		"led": lead.led,
		"staggers": stagger.staggers,
		"overcommits": stagger.overcommits,
		"breakouts": shrug.breakouts,
	}


func write_state(out: StreamPeerBuffer) -> void:
	rhythm.write_state(out)
	memory.write_state(out)
	out.put_32(_blocked)
	out.put_32(int(_freed))
	stagger.write_state(out)
	shrug.write_state(out)
