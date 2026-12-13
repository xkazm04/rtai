class_name SoulAnswer
extends RefCounted
## n39 ghosts: defence pays the souls. A perfect parry (a round or a blow met inside the first
## window_ticks of a guard raised after rearm_ticks down) or a perfect dodge (a round or a blow
## that crosses Rivet inside the roll's invulnerable ticks) is paid once per gap_ticks: every
## cooling soul comes back refund_ticks sooner and the soul that rode last answers the nearest
## attacker with its own short strike (Kerf cuts, Ohm arcs, Dent shoves, Tonnage stamps).
## A held or mashed guard never opens the window, and a broken guard coming back does not
## either; ghost_n39.json answer; off with the flag.

const PARRY: StringName = SoulPerfect.PARRY
const DODGE: StringName = SoulPerfect.DODGE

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
var paid_kind: StringName = &""
var answer_tick: int = -1
var answer_form: StringName = &""
var answer_from: Vector2 = Vector2.ZERO
var answer_to: PackedVector2Array = PackedVector2Array()
## The lane's one definition of a perfect defence (and whose round or blow a dodge slipped).
var perfect: SoulPerfect = SoulPerfect.new()
var _strikes: SoulAnswerStrike = SoulAnswerStrike.new()
var _gap: int = 0


## One tick, before the arena steps: read what the guard and the roll did since the last one.
## The stage is the deploy's (TonnageDump.stage_now, set by GhostPilot.drive just before).
func step(ghosts: GhostPilot) -> void:
	if not enabled:
		return
	_gap = maxi(0, _gap - 1)
	var arena: CombatArena = ghosts.deploy.dump.stage_now.arena
	var kind: StringName = perfect.kind(ghosts)  # the ONE definition of a perfect defence
	perfect_parries += int(kind == PARRY)
	perfect_dodges += int(kind == DODGE)
	if kind != &"" and _gap == 0 and arena.rivet.alive():
		pay(ghosts, kind)


## Pays one perfect defence: the refund, then the riding soul's answer (starts the gap).
func pay(ghosts: GhostPilot, kind: StringName) -> void:
	var arena: CombatArena = ghosts.deploy.dump.stage_now.arena
	_gap = tuning.answer_gap_ticks
	paid += 1
	paid_tick = ghosts.deploy.dump.stage_now.tick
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
	var foe: Fighter = _strikes.attacker(ghosts, perfect.from_id, tuning.answer_reach_m)
	if form == &"" or foe == null:
		return
	answers += 1
	answer_tick = paid_tick
	answer_form = form
	answer_from = arena.rivet.pos
	var before: int = arena.kills
	answer_to = _strikes.strike(ghosts, form, foe, tuning)
	answer_kills += arena.kills - before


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
	perfect.write_state(out)
	ghosts.deploy.dump.kerf.chain.write_state(out)
	ghosts.deploy.dump.dread.write_state(out)
