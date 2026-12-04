class_name StanceTell
extends RefCounted
## The melee blow a squad enemy is winding up, if any: how long until it lands, how long the whole
## wind-up is, and whether a parry can take it. The views and the bot read the same one.

var left: int = 0
var total: int = 1
var weapon: StringName = &""
var parryable: bool = true
## The shield robot's slab, the war machine's stomp and friends reach this far (m).
var reach_m: float = 0.0


## Null while `h` winds up no melee blow.
static func of(arena: CombatArena, h: Fighter) -> StanceTell:
	var squad: ArenaSquad = arena.squad_ai
	if squad == null or not h.alive() or not squad.minds.has(h.id):
		return null
	var mind: SquadMind = squad.minds[h.id]
	if h.swing_left <= 0 and (mind.shield == null or mind.shield.lunge_left <= 0):
		return null
	var arch: EnemyRoster.Archetype = mind.agent.arch
	var alt: bool = mind.walker != null or squad.gaits.close.striking(h.id)
	var w: EnemyWeapon = arch.alt_weapon if alt else arch.weapon
	if not w.melee:
		return null
	var t: StanceTell = StanceTell.new()
	t.weapon = w.id
	t.reach_m = w.reach_m
	t.parryable = StanceTable.shipped().parryable(w.id)
	t.total = maxi(arch.alt_telegraph_ticks if alt else arch.telegraph_ticks, 1)
	t.left = h.swing_left
	if mind.shield != null:  # the slab lands at the end of its lunge
		t.total += FoeShield.LUNGE_TICKS
		t.left += FoeShield.LUNGE_TICKS if h.swing_left > 0 else mind.shield.lunge_left
	return t
