class_name FoeClose
extends RefCounted
## wk 04 AI-02: a ranged squad member's answer to a rush (squad.close_answer "answer"). Today
## ("run") Rivet inside danger_m makes the gait urgent and the gunman turns and runs. With an
## answer, a member that has a melee alt_weapon (pistol whip, rifle butt), sees Rivet, faces him
## within 60 degrees, is not panicking and whose alt cooldown is ready stands and strikes instead.
## Tick-exact phases from the strike's start (the contract with area 05's strike cells):
##   0..(W-1) wind-up (W = alt_telegraph_ticks, 18 at 0.3 s): aim tracks Rivet to AIM_LOCK - 1,
##     then locks (the squad's aim_lock dodge window); h.swing_left counts down for the views;
##   W blow: the capsule test (EnemyWeapon.strikes) and the knockback start on this tick;
##   W+1..END-1 recovery: no round before END (36).
## Afterwards the gait takes one FIGHT settle (gait_settle) and the member may shoot.

const AIM_LOCK: int = 6
const END: int = 36
const FACE_COS: float = 0.5


class Strike:
	extends RefCounted
	var start: int = 0
	var aim: Vector2 = Vector2.RIGHT


var _strikes: Dictionary[int, Strike] = {}
var _ready_at: Dictionary[int, int] = {}
var _blows: Dictionary[int, int] = {}
var _roster: EnemyRoster = null


## True while `h` is inside a close strike (the caller skips steer and trigger this tick).
func step(
	mind: SquadMind, h: Fighter, arena: CombatArena, map: GuardRouteMap, pit: EnemyPit
) -> bool:
	_roster = pit.roster
	if arena.tick < mind.fallen_until:  # n45: thrown flat
		@warning_ignore("return_value_discarded")
		_strikes.erase(h.id)
		return false
	var s: Strike = _strikes.get(h.id, null)
	if s == null:
		if not wants(mind, h, arena, pit.roster):
			return false
		s = Strike.new()
		s.start = arena.tick
		_strikes[h.id] = s
		arena.announce_tell(mind.agent.arch.alt_weapon.id)
	_advance(s, mind, h, arena, map)
	return true


func striking(id: int) -> bool:
	return _strikes.has(id)


## The tick of `id`'s last blow (-1 when none).
func blow_tick(id: int) -> int:
	return _blows.get(id, -1)


func wants(mind: SquadMind, h: Fighter, arena: CombatArena, roster: EnemyRoster) -> bool:
	var e: EnemyAgent = mind.agent
	var w: EnemyWeapon = e.arch.alt_weapon
	if not (roster.close.answer or Overclock.answers_rush(arena)) or roster.close.damage <= 0.0:
		return false
	if w == null or not w.melee or w.splash_radius_m > 0.0:
		return false
	if mind.motion == EnemyAgent.State.PANIC or e.state == EnemyAgent.State.PANIC or not e.sees:
		return false
	var to: Vector2 = arena.rivet.pos - h.pos
	if to.length() >= e.arch.danger_m or arena.tick < _ready_at.get(h.id, 0):
		return false
	if not NewFoePace.answers(arena, e, arena.tick + e.arch.alt_telegraph_ticks):  # n43
		return false
	return to.length() < 1e-6 or e.facing.dot(to.normalized()) >= FACE_COS


func _advance(
	s: Strike, mind: SquadMind, h: Fighter, arena: CombatArena, map: GuardRouteMap
) -> void:
	var e: EnemyAgent = mind.agent
	var t: int = arena.tick - s.start
	var to: Vector2 = arena.rivet.pos - h.pos
	if t < AIM_LOCK and to.length() > 1e-6:
		s.aim = to.normalized()
	e.vel = Vector2.ZERO
	e.aim = s.aim
	e.facing = s.aim
	h.facing = s.aim
	h.burst_left = 0
	var wind: int = e.arch.alt_telegraph_ticks
	h.swing_tick = s.start
	h.swing_left = maxi(0, wind - t)
	e.state = EnemyAgent.State.WINDUP if t < wind else EnemyAgent.State.RECOVER
	if t == wind:
		_blow(e, h, arena, map)
	if t >= END - 1:
		_finish(mind, h, arena)


func _blow(e: EnemyAgent, h: Fighter, arena: CombatArena, map: GuardRouteMap) -> void:
	var w: EnemyWeapon = e.arch.alt_weapon
	e.state = EnemyAgent.State.FIRE
	e.shot_tick = arena.tick
	_blows[h.id] = arena.tick
	var to: Vector2 = arena.rivet.pos - h.pos
	if w.strikes(e.aim, to, arena.rivet.radius_m) and map.sight_line(h.pos, arena.rivet.pos):
		FoeAttacks.strike_hit(e, arena, map, w, _roster.close.damage)


func _finish(mind: SquadMind, h: Fighter, arena: CombatArena) -> void:
	var e: EnemyAgent = mind.agent
	@warning_ignore("return_value_discarded")
	_strikes.erase(h.id)
	_ready_at[h.id] = arena.tick + 1 + e.arch.alt_weapon.cooldown_ticks
	h.swing_left = 0
	e.gait.mode = FoeGait.Mode.FIGHT
	e.gait.mode_since_tick = arena.tick
	e.gait.settle_until_tick = arena.tick + 1 + _roster.gait_settle_ticks
	e.state = EnemyAgent.State.ENGAGE
