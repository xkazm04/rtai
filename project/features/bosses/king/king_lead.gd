class_name KingLead
extends RefCounted
## n37 intelligence: against a Rivet who circles him, he aims where Rivet will be when the blow
## lands (--boss-brain; king.json `aim.orbit_lead_k`). Measured on the orbit bot: on foot his blows
## missed it 1 in 24 (slam), 0 in 19 (jab), 0 in 7 (crush), and almost none were rolled: the rows'
## own lead (0.2-0.45 s) put the ring metres behind a Rivet running round a 0.9 s tell. Now, while
## the orbit habit counts (boss_brain.json `floor`), a tell he begins on foot is aimed at Rivet plus
## the part of his velocity that goes round the King x the tell's length x orbit_lead_k (the part
## toward or away from him keeps the row's own lead). Only rows that already lead (their zone is
## fixed from the tell's first tick), so the zone is drawn where it will land from the start: told,
## and answerable by stopping or turning back. Reads the sim only (replay-safe); no state.

var orbit_k: float = 0.0
## Tells he led round a circling Rivet (telemetry).
var led: int = 0
var _f: BossFight = null


func _init(cfg: Dictionary = {}) -> void:
	orbit_k = BossAttack.opt(cfg, "orbit_lead_k", 0.0)


## Listens to the fight's tells (once per fight; nothing without a lead factor).
func hook(f: BossFight) -> void:
	if orbit_k <= 0.0 or _f == f:
		return
	_f = f
	var err: Error = f.attack_windup.connect(_on_windup)
	assert(err == OK)


## Where to aim at a Rivet at `rivet` (`rel` = rivet - the King) moving at `vel`, for a tell of
## `windup_t` ticks whose row leads `lead_t` ticks.
static func aim_at(
	rivet: Vector2, rel: Vector2, vel: Vector2, windup_t: int, lead_t: int, k: float
) -> Vector2:
	var n: Vector2 = rel.normalized() if rel.length() > 0.01 else Vector2.ZERO
	var radial: Vector2 = n * vel.dot(n)
	var dt: float = SimClock.TICK_DT
	return rivet + radial * float(lead_t) * dt + (vel - radial) * float(windup_t) * dt * k


func _on_windup(_id: StringName) -> void:
	var f: BossFight = _f
	var km: KingMoves = f.moves as KingMoves
	var a: BossAttack = f.attack
	if f.brain == null or a == null or a.lead <= 0 or km == null or km.car_at == Vector2.INF:
		return
	if not circling(f):
		return
	var s: BossRead = f.brain.seen
	BossTurn.track(f, aim_at(f.body.pos + s.rel, s.rel, s.vel, a.windup, a.lead, orbit_k))
	led += 1


## The orbit habit counts (boss_brain.json `floor`): Rivet is circling him.
func circling(f: BossFight) -> bool:
	return f.brain != null and f.brain.habits.level(BossHabits.ORBIT) >= f.brain.table.level_floor
