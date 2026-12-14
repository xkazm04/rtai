class_name SoulAnswer
extends RefCounted
## n39 ghosts: defence pays the souls. A perfect parry or a perfect dodge of a round or a blow
## (Perfect, perfect.json: the one definition, the bosses' too) is paid once per gap_ticks: every
## cooling soul comes back refund_ticks sooner and the soul that rode last answers the nearest
## attacker with its own short strike (Kerf cuts, Ohm arcs, Dent shoves, Tonnage stamps).
## A held or mashed guard never opens the window, and a broken guard coming back does not
## either; ghost_n39.json answer; off with the flag.

const PARRY: StringName = &"parry"
const DODGE: StringName = &"dodge"

var enabled: bool = SoulsN39.on()
var tuning: SoulsN39 = SoulsN39.shipped()
var perfect_parries: int = 0
var perfect_dodges: int = 0
## Perfect defences that were paid (the rest fell inside the gap), answers struck, ticks refunded.
var paid: int = 0
var answers: int = 0
var answer_kills: int = 0
var refunded: int = 0
## View: the last paid defence and the last answer (tick, soul, Rivet's spot, the struck spots).
var paid_tick: int = -1
## View (round 4): the last payment began a duel hold, whose chain on the boss is its one ring.
var paid_held: bool = false
var paid_kind: StringName = &""
var answer_tick: int = -1
var answer_form: StringName = &""
var answer_from: Vector2 = Vector2.ZERO
var answer_to: PackedVector2Array = PackedVector2Array()
## n40: where the answer struck from: Rivet's spot, or the attacker's for Tonnage's far stamp.
var answer_at: Vector2 = Vector2.ZERO
## The body whose round or blow the dodge slipped (0 = unknown: a parry).
var from_id: int = 0
## n39 round 2: in a boss duel the riding soul holds the boss's open window (no strike).
var duel: SoulDuel = SoulDuel.new()
var _strikes: SoulAnswerStrike = SoulAnswerStrike.new()
## The guard's perfect parries seen so far (PerfectTiming.landed).
var _blocks: int = 0
var _roll_paid: bool = false
var _gap: int = 0


## One tick, before the arena steps: read what the guard and the roll did since the last one.
## The stage is the deploy's (TonnageDump.stage_now, set by GhostPilot.drive just before).
func step(ghosts: GhostPilot) -> void:
	if not enabled:
		return
	_gap = maxi(0, _gap - 1)
	duel.step(ghosts)
	var arena: CombatArena = ghosts.deploy.dump.stage_now.arena
	from_id = 0
	var kind: StringName = &""
	if parried(ghosts.deploy.dump.stage_now.pilot.guard):
		perfect_parries += 1
		kind = PARRY
	elif dodged(arena, Perfect.dodge(ghosts.deploy.dump.stage_now.pilot.motion)):
		perfect_dodges += 1
		kind = DODGE
	if kind != &"" and _gap == 0 and arena.rivet.alive():
		pay(ghosts, kind)


## True on the tick a block or deflect is seen that landed inside a fresh raise's window.
func parried(guard: PlayerGuard) -> bool:
	if guard == null:
		return false
	var seen: int = guard.perfect.asked().landed  # n39 rivet: Perfect is the one definition
	var perfect: bool = seen > _blocks
	_blocks = seen
	from_id = guard.perfect.foe_id if perfect else from_id
	return perfect


## True once per roll when a hostile round or a landing blow crosses Rivet's invulnerable body.
func dodged(arena: CombatArena, invulnerable: bool) -> bool:
	if not invulnerable:
		_roll_paid = false
		return false
	if _roll_paid:
		return false
	var r: Fighter = arena.rivet
	for s: Shot in arena.shots:
		if s.from_rivet:
			continue
		var before: Vector2 = s.pos - s.vel * SimClock.TICK_DT
		var near: Vector2 = Geometry2D.get_closest_point_to_segment(r.pos, before, s.pos)
		if near.distance_to(r.pos) <= r.radius_m + tuning.answer_graze_m:
			from_id = s.shooter_id
			_roll_paid = true
			return true
	for h: Fighter in arena.hostiles:
		var close: bool = h.pos.distance_to(r.pos) <= tuning.answer_blow_m
		if h.alive() and h.swing_left == 1 and close:
			from_id = h.id
			_roll_paid = true
			return true
	from_id = SoulFoes.crossing(arena) if enabled else 0  # n39: a pounce, a canister's landing
	_roll_paid = from_id != 0
	return _roll_paid


## Pays one perfect defence: the refund, then the riding soul's answer (starts the gap).
func pay(ghosts: GhostPilot, kind: StringName) -> void:
	var arena: CombatArena = ghosts.deploy.dump.stage_now.arena
	_gap = tuning.answer_gap_ticks
	paid += 1
	paid_tick = ghosts.deploy.dump.stage_now.tick
	paid_held = false
	paid_kind = kind
	var cooldowns: Dictionary[StringName, int] = ghosts.deploy.cooldowns
	for id: StringName in GhostAttacks.GHOSTS:
		if not cooldowns.has(id):
			continue
		refunded += mini(cooldowns[id], tuning.answer_refund_ticks)
		cooldowns[id] -= tuning.answer_refund_ticks
		if cooldowns[id] <= 0:
			@warning_ignore("return_value_discarded")
			cooldowns.erase(id)
	var form: StringName = riding(ghosts)
	if form != &"" and kind == PARRY and duel.begin(ghosts, tuning):
		paid_held = true
		return  # his own blow was parried: the soul holds him (SoulDuelView), it answers no add
	var foe: Fighter = _strikes.attacker(ghosts, from_id, tuning.answer_reach_m)
	if form == &"" or foe == null or PerfectStreet.duelling(arena):  # n39 rivet: see there
		return
	answers += 1
	answer_tick = paid_tick
	answer_form = form
	answer_from = arena.rivet.pos
	var before: int = arena.kills
	answer_to = _strikes.strike(ghosts, form, foe, tuning)
	answer_at = _strikes.last_at
	answer_kills += arena.kills - before


## True while a perfect defence would be paid and a soul would act on it (the view's mote).
func listening(ghosts: GhostPilot) -> bool:
	return _gap == 0 and riding(ghosts) != &""


## The soul that answers: the last one that struck, else the selected one, else the first owned.
static func riding(ghosts: GhostPilot) -> StringName:
	var forms: GhostForms = ghosts.forms
	var last: StringName = ghosts.deploy.strike.release_form
	for id: StringName in [last, forms.selected] + GhostAttacks.GHOSTS:
		if id == &"" or forms.table.form(id) == null:
			continue
		var row: GhostAttacks.DeployRow = ghosts.deploy.strike.attacks.deploy.get(id)
		if row != null and row.enabled and forms.locks.allows(forms.table, id):
			return id
	return &""


## The lane's whole state: the answer's clocks, a running chain, a pending rout (flag on only).
func write_state(ghosts: GhostPilot, out: StreamPeerBuffer) -> void:
	if not enabled:
		return
	out.put_utf8_string("soul_answer")
	out.put_32(_gap)
	out.put_32(_blocks)
	out.put_8(int(_roll_paid))
	ghosts.deploy.dump.kerf.chain.write_state(out)
	ghosts.deploy.dump.dread.write_state(out)
	duel.write_state(out)
