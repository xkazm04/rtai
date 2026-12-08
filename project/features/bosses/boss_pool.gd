class_name BossPool
extends RefCounted
## The engine's own attack pick (flag off; the brain has BossPicker): every row of the phase whose
## band holds Rivet and whose cooldown is over, rolled by weight from the boss's named RNG stream.


## The row to start, or null when none fits. `tick` is the fight's clock (cooldowns).
static func roll(
	fight: BossFight, dist: float, tick: int, rng: RandomNumberGenerator
) -> BossAttack:
	var total: float = 0.0
	var pool: Array[BossAttack] = []
	for a_id: StringName in fight.spec.phases[fight.phase].attacks:
		var a: BossAttack = fight.spec.attacks.get(a_id)
		if a != null and a.fits(dist) and tick >= fight.ready_at.get(a_id, 0):
			pool.append(a)
			total += a.weight
	if pool.is_empty():
		return null
	var pick: float = rng.randf() * total
	for a: BossAttack in pool:
		pick -= a.weight
		if pick <= 0.0 or a == pool.back():
			return a
	return null
