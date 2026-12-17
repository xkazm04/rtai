class_name DockAssault08
extends RefCounted
## An assault chooses a flank based on live opposition. Rifle teams screen
## the armour. The rocket carrier hangs back to break entrenched sentries.
const R = DockPiece08.Role
const WAVES: Array[int] = [4, 12, 21, 29, 38, 48, 57, 67, 76, 84, 94, 100]
var assault_lane: int = 0
var due: int = -1
var stage: int = 0


func pressure(s: DockFront08) -> int:
	var weights: Array[int] = [0, 0, 0]
	for p: DockPiece08 in s.units:
		if p.hp <= 0 or p.hostile() or p.role == R.FORGE:
			continue
		var lane: int = clampi(roundi((p.at.y - 230.) / 150.), 0, 2)
		weights[lane] += maxi(1, p.hp) if p.at.x < 750 else 50
	if s.wave % 3 == 1:
		return 0 if s.pumps[0] > s.pumps[1] else 2
	return weights.find(weights.min())


func assault(s: DockFront08) -> void:
	if s.wave < WAVES.size() and s.tick == 60 * WAVES[s.wave]:
		assault_lane = pressure(s)
		s.wave += 1
		due = s.tick + 94
		stage = 0
		s.approach = assault_lane
		s.warning = due
		s.notice(&"DOCK__INCOMING", 92)
	if due != s.tick:
		return
	var lane: int = assault_lane if stage != 2 else (assault_lane + s.wave % 2 + 1) % 3
	var spawn := Vector2(1219, DockLanes08.ROUTES[lane])
	if lane == 1:
		spawn = Vector2(1111, 396)
	var kind: DockPiece08.Role = R.MARINE
	if stage == 0 and s.wave >= 2:
		kind = R.TRUCK if s.wave % 3 == 0 else R.TANK
	if stage == 3 and s.wave >= 5:
		kind = R.TANK if s.wave % 2 == 0 else R.MARINE
	var troop: DockPiece08 = s.put(kind, spawn)
	troop.lane = lane
	stage += 1
	if stage < (4 if s.wave >= 4 else 3):
		due = s.tick + 28


func steer(s: DockFront08, p: DockPiece08) -> void:
	if s.living(p.aim) and p.reaches(s.units[p.aim]):
		p.path.clear()
		return
	if p.path.is_empty() or s.tick % 42 == p.id % 42:
		var y: float = float(DockLanes08.ROUTES[p.lane])
		var dest := Vector2(175, y)
		if p.at.x < 216.:
			dest = s.units[0].at
		if p.role == R.MARINE and p.at.x < 700. and s.tick % 42 == p.id % 42:
			for i: int in 2:
				var station: Vector2 = DockLanes08.PUMPS[i]
				if s.pumps[i] > 0 and station.distance_to(p.at) < 121.:
					dest = station
		s.grid.order(p, dest)
