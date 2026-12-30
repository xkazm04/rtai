class_name TorqueDuel
extends RefCounted
## The duel layer of Torque's idle step (--boss-brain only), kept out of TorqueMoves: the breath
## and the step-in out of it (TorquePhrase, TorqueFootwork), and the phrase's opener chosen on
## what he has read of Rivet (TorqueRead). Static: the state lives on the moves.

const READ: StringName = &"read"


## Every tick, every state: the vent is his breath (he comes out of it attacking), a blow of
## Rivet's blade that lands counts against the breath, and the ward goes up or down.
static func watch(m: TorqueMoves, f: BossFight) -> void:
	var venting: bool = m.heat.state == TorqueHeat.State.VENT
	if venting:
		m.phrase.press()
	if f.body.hurt_tick > m.hurt_seen and f.brain != null and f.brain.seen.swinging:
		m.phrase.struck()  # a blade's blow; a round is the ward's business
	m.hurt_seen = f.body.hurt_tick
	if f.brain != null:
		m.ward.step(f, f.brain.seen, m.phrase.rebuffed or m.hopping(), venting)
	m.reel.step(f)
	m.shove.tell_step(f)
	@warning_ignore("return_value_discarded")
	TorqueVentWalk.step(m, f)


## The breath and the step-in out of it (true = his feet were moved here this tick). n40 duel:
## first the point-blank shove from his guard (TorqueShove; true = its tell began).
static func breathes(m: TorqueMoves, f: BossFight, brain: BossBrain) -> bool:
	var read: BossRead = brain.seen
	if m.shove.step(f, m.ward, read):
		return true
	var was: bool = m.phrase.breathing()
	var from: Vector2 = f.body.pos
	m.phrase.step(m.phrase.in_duel(brain), read.opening != &"")
	if m.phrase.breathing():  # rebuffed he holds his ground (Rivet's reach), else he breaks off
		var far: float = m.tuning.breath_keep_m
		m.feet.prowl(f, brain, m.phrase.side, minf(read.dist, far) if m.phrase.rebuffed else far)
		m.pin.hold(f, from)
		return true
	var dash: Dictionary = BossAttack.opt_object(f.spec.brain, "dash")
	var dash_m: float = BossAttack.opt(dash, "when_m", INF)
	if was and read.opening == &"" and m.feet.begin_step(read.dist, m.keep_m, dash_m) > 0:
		m.heat.add(m.tuning.heat_per_dash, f.phase)
	if m.feet.stepping():
		m.feet.step_in(f, brain, m.keep_m)
		m.pin.hold(f, from)
		return true
	return false


## A phrase is about to begin and he has a read: he starts its first blow himself (true = a tell
## began this tick; the picker stands down). One try per phrase, on the first tick a row is ready.
static func opens(m: TorqueMoves, f: BossFight, brain: BossBrain) -> bool:
	if m.phrase.blows != 0 or m.opened_at == m.phrase.phrases:
		return false
	if brain.mover.dashing() or f.t < BossPicker.gap(f):
		return false
	var ready: Array[StringName] = m.way.open_rows(ready_rows(f, brain.seen.dist))
	if ready.is_empty():
		return false
	m.opened_at = m.phrase.phrases
	var id: StringName = m.mind.opener(ready)
	if id == &"":
		return false
	var a: BossAttack = f.spec.attacks[id]
	brain.why = READ
	brain.picks[READ] = (brain.picks[READ] if brain.picks.has(READ) else 0) + 1
	brain.chain_from = &""
	var target: Vector2 = f.body.pos + brain.seen.rel
	f.begin(a, target + brain.seen.vel * (a.lead * SimClock.TICK_DT))
	f.locked = a.lead > 0
	return true


## The phase's rows whose band holds Rivet and whose cooldown is over (as the picker counts them).
static func ready_rows(f: BossFight, dist: float) -> Array[StringName]:
	var out: Array[StringName] = []
	for id: StringName in f.spec.phases[f.phase].attacks:
		var a: BossAttack = f.spec.attacks.get(id)
		if a != null and a.fits(dist) and f.now() >= f.ready_at.get(id, 0):
			out.append(id)
	return out


## How Rivet met the blow that just recovered: TorqueRead's answer id, or &"".
static func answer_of(f: BossFight, parried: bool, blocked: bool) -> StringName:
	if parried:
		return TorqueRead.PARRY
	if blocked:
		return TorqueRead.BLOCK
	return TorqueRead.ROLL if f.was_met else &""
