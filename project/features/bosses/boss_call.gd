class_name BossCall
extends RefCounted
## When a boss phase calls its adds, and how many: once as the phase begins, then every
## `adds_every` ticks, never past the phase's `adds_max` (a phase is a pressure, not a wall).

var asked: int = 0
var _t: int = 0


func begin(p: BossSpec.Phase) -> int:
	_t = 0
	asked = 0
	return ask(p)


## One tick of the phase; the adds it calls in now (0 = none).
func step(p: BossSpec.Phase) -> int:
	if p.adds_every <= 0 or p.adds_count <= 0:
		return 0
	_t += 1
	if _t < p.adds_every:
		return 0
	_t = 0
	return ask(p)


func ask(p: BossSpec.Phase) -> int:
	var n: int = p.adds_count
	if p.adds_max > 0:
		n = mini(n, p.adds_max - asked)
	n = maxi(n, 0)
	asked += n
	return n
