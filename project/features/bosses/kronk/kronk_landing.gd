class_name KronkLanding
extends RefCounted
## He bounds in and strikes (under --boss-brain; KronkMoves.brain_step calls it on the tick his
## lurch's landing beat ends): when one of the land rows fits Rivet at `dist` and is off its
## cooldown, every other row of the phase waits one tick, so the pick made on the landing is a
## land row (kronk.json weight.land_rows). Returns 1 when it held the others back, else 0.


static func follow(f: BossFight, dist: float, rows: Array[StringName]) -> int:
	var fit: bool = false
	for id: StringName in rows:
		var a: BossAttack = f.spec.attacks.get(id)
		fit = fit or (a != null and a.fits(dist) and f.now() >= f.ready_at.get(id, 0))
	if not fit:
		return 0
	for id: StringName in f.spec.phases[f.phase].attacks:
		if not id in rows:
			var ready: int = f.ready_at.get(id, 0)
			f.ready_at[id] = maxi(ready, f.now() + 1)
	return 1
