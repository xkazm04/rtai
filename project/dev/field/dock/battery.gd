extends RefCounted
## Each uncaptured pump cools one automatic mortar at the military radio.
## A battery commits to a patch of ground. Seizing its pump stops the next
## volley. Jamming the radio bypasses both systems for a short raid.
const R = DockPiece08.Role
const SALVO := 137
const REACH := 382.
const REDUCTION := .41
var salvos: int = 0
var absorbed: int = 0
var _ready: Array[int] = [31, 92]


func live(s: DockFront08, i: int) -> bool:
	return s.pumps[i] != 1 and s.units[1].stun <= s.tick and s.units[1].hp > 0


func active(s: DockFront08) -> int:
	return int(live(s, 0)) + int(live(s, 1))


func shell(s: DockFront08, power: int) -> int:
	var stopped := roundi(power * REDUCTION * active(s))
	absorbed += stopped
	return power - stopped


func post(s: DockFront08, i: int) -> Vector2:
	return s.units[1].at + Vector2(-49., i * 95. - 47.)


func guard(s: DockFront08) -> void:
	for i: int in 2:
		if not live(s, i) or s.tick < _ready[i]:
			continue
		var target := _threat(s, i)
		if target >= 0:
			_fire(s, i, s.units[target])
			_ready[i] = s.tick + SALVO
		else:
			_ready[i] = s.tick + 21


func _threat(s: DockFront08, lane: int) -> int:
	var victim := -1
	var priority := INF
	var radio: Vector2 = s.units[1].at
	var preferred: float = DockLanes08.PUMPS[lane].y
	for p: DockPiece08 in s.units:
		if not p.selectable() or p.at.distance_squared_to(radio) > REACH * REACH:
			continue
		var cost := p.at.distance_to(radio) + absf(p.at.y - preferred) * .45
		cost -= 101. if p.role == R.BREACH else .0
		if p.focus == 1:
			cost -= 46.
		if cost < priority:
			victim = p.id
			priority = cost
	return victim


func _fire(s: DockFront08, i: int, p: DockPiece08) -> void:
	var shot := DockFire08.Volley.new()
	shot.role = R.TRUCK
	shot.enemy = true
	shot.start = s.tick
	shot.source = post(s, i) - Vector2(17, 53)
	shot.victim = p.id
	shot.dest = p.at
	shot.damage = 67
	shot.flight = 48
	shot.blast = 73.
	s.fire.traces.append(shot)
	salvos += 1
