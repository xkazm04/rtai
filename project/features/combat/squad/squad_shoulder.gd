class_name SquadShoulder
extends RefCounted
## Keep one visible partner on a shoulder. If the partner is ahead, go around
## before stepping into the lead. The usual close-range tell keeps priority.

const W := SquadDecision.Why
const PASS_M: float = 1.20
const CLEAR_M: float = 1.0
const BODY_M: float = 0.9
const SLOT_M: float = 0.50
const TIE_M: float = 0.1

var partner: int = -1
var side: float = 0.0
var goal: Vector2 = Vector2.INF
var giving_way: bool = false


func target(m: SquadMind, squad: ArenaSquad, map: GuardRouteMap) -> Vector2:
	var pit: EnemyPit = squad.pit
	var e: EnemyAgent = m.agent
	if (
		not e.sees
		or e.pos.distance_to(pit.rivet_pos) <= e.arch.attack_m + FoeSigScreen.ATTACK_MARGIN_M
	):
		return _leave(m, pit.tick, W.URGENT if e.sees else W.LOST)
	var ally: EnemyAgent = _pick(e, squad, map)
	if ally == null:
		return _leave(m, pit.tick, W.PARTNER_LOST)
	var toward: Vector2 = ally.pos.direction_to(pit.rivet_pos)
	var right: Vector2 = toward.orthogonal()
	var sign_side: float = (e.pos - ally.pos).dot(right)
	if absf(sign_side) < TIE_M:
		sign_side = 1.0 if e.id < ally.id else -1.0
	var prefer: float = side if partner == ally.id else signf(sign_side)
	for sign_try: float in [prefer, -prefer]:
		var place: Vector2 = ally.pos.move_toward(pit.rivet_pos, e.arch.sig.screen_m)
		var offset: Vector2 = right * sign_try
		place += offset * SLOT_M
		var via: Vector2 = _via(e.pos, ally.pos, place, offset)
		if _clear(e.pos, via, place, pit.bounds, map):
			goal = via
			_commit(m, ally.id, sign_try, via != place, pit.tick)
			return goal
	return _leave(m, pit.tick, W.BLOCKED)


func _pick(e: EnemyAgent, squad: ArenaSquad, map: GuardRouteMap) -> EnemyAgent:
	var nearest: EnemyAgent = null
	var reach: float = e.arch.sig.ally_m
	for other: EnemyAgent in squad.pit.agents:
		if other.squad != e.squad or other.melee() or not other.alive():
			continue
		var m: SquadMind = squad.minds.get(other.id)
		if m == null or squad.pit.tick < m.stun_until or m.motion == EnemyAgent.State.PANIC:
			continue
		var d: float = e.pos.distance_to(other.pos)
		if d > e.arch.sig.ally_m or not map.clear_line(e.pos, other.pos):
			continue
		if other.id == partner:
			return other
		if d < reach or (d == reach and (nearest == null or other.id < nearest.id)):
			nearest = other
			reach = d
	return nearest


## Step sideways until the next step toward the post can no longer cross a body.
static func _via(at: Vector2, ally: Vector2, place: Vector2, offset: Vector2) -> Vector2:
	var near: Vector2 = Geometry2D.get_closest_point_to_segment(ally, at, place)
	if near.distance_squared_to(ally) >= CLEAR_M * CLEAR_M:
		return place
	var bend: Vector2 = ally + offset * PASS_M
	var tangent: Vector2 = Geometry2D.get_closest_point_to_segment(ally, at, bend)
	if tangent.distance_squared_to(ally) < CLEAR_M * CLEAR_M:
		return at + offset * (PASS_M - (at - ally).dot(offset))
	return bend


func _clear(at: Vector2, via: Vector2, place: Vector2, bounds: Rect2, map: GuardRouteMap) -> bool:
	if not bounds.has_point(place) or not bounds.has_point(via):
		return false
	return map.clear_line(at, via) and (via == place or map.clear_line(via, place))


func _commit(m: SquadMind, id: int, sign_try: float, yielding: bool, tick: int) -> void:
	if partner != id or side != sign_try or yielding != giving_way:
		m.decision.note(W.MAKE_ROOM if yielding else W.SCREEN, tick, goal)
	partner = id
	side = sign_try
	giving_way = yielding


func _leave(m: SquadMind, tick: int, reason: SquadDecision.Why) -> Vector2:
	if partner >= 0:
		m.decision.note(reason, tick, goal)
	partner = -1
	side = 0.0
	goal = Vector2.INF
	giving_way = false
	return goal


## Followers usually prefer the same shoulder they came up on. Recheck both
## spots against the other members' live goals before committing either one.
static func follow(
	e: EnemyAgent, carrier: Fighter, squad: ArenaSquad, map: GuardRouteMap, away: Vector2
) -> Vector2:
	var host: SquadMind = squad.minds.get(carrier.id)
	if host == null or host.shield == null:
		return Vector2.INF
	var screen: SquadShoulder = host.shield.shoulder
	var paired: bool = screen != null and screen.partner == e.id
	var prefer: float = screen.side if paired else e.strafe_sign
	var rear: Vector2 = carrier.pos + away * FoeShieldCover.FOLLOW_M
	for sign_try: float in [prefer, -prefer]:
		var offset: Vector2 = away.orthogonal() * sign_try
		var place: Vector2 = rear + offset * SLOT_M
		if paired and screen.giving_way:
			var via: Vector2 = _via(e.pos, carrier.pos, place, offset)
			if not squad.pit.bounds.has_point(via) or not map.clear_line(e.pos, via):
				return e.pos
			place = via
		if not squad.pit.bounds.has_point(place) or not map.clear_line(e.pos, place):
			continue
		if not _taken(squad, place, e.id):
			return place
	return Vector2.INF


## A planted partner starts a fixed recovery step. If the screen has just
## crossed in front, use the other side only when the whole step is available.
static func step_side(
	e: EnemyAgent, squad: ArenaSquad, map: GuardRouteMap, dir: Vector2
) -> Vector2:
	if not e.sees or dir == Vector2.ZERO or squad.shield_cover.carriers.is_empty():
		return dir
	var distance: Vector2 = dir * e.arch.sig.side_step_m
	var next: Vector2 = e.pos - distance
	for carrier: Fighter in squad.shield_cover.carriers:
		if not carrier.alive() or not carrier.exposed:
			continue
		var m: SquadMind = squad.minds.get(carrier.id)
		if m == null or m.decision == null or m.shield == null or m.shield.shoulder == null:
			continue
		if m.shield.shoulder.partner != e.id or e.facing.dot(carrier.pos - e.pos) < 0.0:
			continue
		var point: Vector2 = Geometry2D.get_closest_point_to_segment(
			carrier.pos, e.pos, e.pos + distance
		)
		if point.distance_to(carrier.pos) >= CLEAR_M or not map.clear_line(e.pos, carrier.pos):
			continue
		if squad.pit.bounds.has_point(next) and map.clear_line(e.pos, next):
			if map.sight_line(next, squad.pit.rivet_pos) and _room(e, squad.pit, map, next):
				return -dir
	return dir


static func _room(e: EnemyAgent, pit: EnemyPit, map: GuardRouteMap, next: Vector2) -> bool:
	for ally: EnemyAgent in pit.agents:
		if ally != e and ally.alive():
			var near: Vector2 = Geometry2D.get_closest_point_to_segment(ally.pos, e.pos, next)
			if near.distance_to(ally.pos) < BODY_M and map.clear_line(e.pos, ally.pos):
				return false
	return true


static func _taken(squad: ArenaSquad, place: Vector2, id: int) -> bool:
	for other: EnemyAgent in squad.pit.agents:
		if other.id == id:
			continue
		var m: SquadMind = squad.minds[other.id]
		if m.mobile_goal.is_finite() and m.mobile_goal.distance_to(place) < BODY_M:
			return true
	return false
