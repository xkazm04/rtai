class_name LobberBrain
extends NewFoeBrain
## The lobber asks: are you standing still? It holds its distance (no line of sight needed),
## swings the long sling arm back and down (the tell; the landing point follows Rivet until the
## last lock_s) and lobs a canister over whatever is in the way. It lands flight_s later and
## bursts. He answers by leaving the spot, rolling the landing, or parrying it: a parried
## canister flies back and bursts on the lobber. Standing still brings the next lob sooner, a
## held guard does not stop a blast, and a rush is swatted away.

const P_WIND: int = 10
const P_SWAT: int = 11
## Metres ahead of the body the canister leaves the scoop.
const SCOOP_M: float = 0.6
## Rivet counts as standing still under this many metres a tick.
const STILL_M: float = 0.02
## It stands once it is this close to its den spot.
const DEN_STOP_M: float = 0.35

var target: Vector2 = Vector2.ZERO
## The canister in the air: from, to, and the ticks it left and lands (-1 = none).
var shell_from: Vector2 = Vector2.ZERO
var shell_to: Vector2 = Vector2.ZERO
var shell_began: int = -1
var shell_lands: int = -1
## It was parried and is on its way back to the lobber.
var shell_back: bool = false
## The prop it hides behind (no area = none chosen; NewFoeGround).
var den: Rect2 = Rect2()
var _still: int = 0
var _rivet_was: Vector2 = Vector2.INF


func step(mind: SquadMind, h: Fighter, arena: CombatArena, map: GuardRouteMap) -> void:
	_watch(SquadMemory.target(arena))
	_shell(mind, h, arena)
	if not h.alive() or phase == P_STAGGER and arena.tick < until:
		wait_out(mind, arena.tick)
		return
	match phase:
		P_STALK:
			_stalk(mind, h, arena, map)
		P_WIND:
			_wind(mind, h, arena)
		P_SWAT:
			_swat(mind, h, arena, map)
		_:
			wait_out(mind, arena.tick)


## Where the canister is now: x, y on the ground (m) and z = 0..1 through its flight; z < 0 = none.
func shell_at(tick: int) -> Vector3:
	if shell_lands < 0:
		return Vector3(0.0, 0.0, -1.0)
	var t: float = clampf(
		float(tick - shell_began) / maxf(float(shell_lands - shell_began), 1.0), 0.0, 1.0
	)
	var at: Vector2 = shell_from.lerp(shell_to, t)
	return Vector3(at.x, at.y, t)


func _watch(rivet: Vector2) -> void:
	var moved: bool = _rivet_was.is_finite() and rivet.distance_to(_rivet_was) > STILL_M
	_still = 0 if moved else _still + 1
	_rivet_was = rivet


func _stalk(mind: SquadMind, h: Fighter, arena: CombatArena, map: GuardRouteMap) -> void:
	var e: EnemyAgent = mind.agent
	var dist: float = h.pos.distance_to(SquadMemory.target(arena))
	if NewFoePace.faces(self, mind, h, arena, row.num("swat_m")):
		pass
	elif not _denned(mind, h, arena, map):
		if e.sees or dist > row.num("ring_m") + 1.0:
			roam(mind, h, arena, map, row.num("ring_m"))
		else:
			stand(mind, h, arena)
	if not arena.rivet.alive():
		return
	if NewFoePace.close_ready(self, e, arena.tick, e.sees and dist <= row.num("swat_m"), arena):
		wind_up(P_SWAT, row.ticks("swat_tell_s"), mind, h, arena)
		pose = TELL_B
		arena.announce_tell(e.arch.alt_weapon.id)
	elif e.token and shell_lands < 0 and arena.tick >= _ready_at(e):
		var eta: int = row.ticks("windup_s") + row.ticks("flight_s")
		var in_range: bool = dist >= row.num("lob_min_m") and dist <= row.num("lob_max_m")
		if in_range and book(arena, h, eta):
			wind_up(P_WIND, row.ticks("windup_s"), mind, h, arena)
			pose = TELL_A
			target = _lead(arena)
			arena.announce_tell(e.arch.weapon.id)


## Walks to (or stands in) its den behind a prop: true when the street offers one. It keeps the
## prop it chose while that prop still hides it inside its range.
func _denned(mind: SquadMind, h: Fighter, arena: CombatArena, map: GuardRouteMap) -> bool:
	var pit: EnemyPit = arena.squad_ai.pit
	var e: EnemyAgent = mind.agent
	var band: Vector2 = Vector2(row.num("lob_min_m") + 1.0, row.num("lob_max_m") - 1.0)
	var near: Array[Rect2] = NewFoeGround.props(e, map)
	var spot: Vector2 = Vector2.INF
	if den.has_area():
		spot = NewFoeGround.den_spot(den, e, pit, band, near)
	if not spot.is_finite():
		den = NewFoeGround.den_box(e, pit, band, near)
		spot = NewFoeGround.den_spot(den, e, pit, band, near) if den.has_area() else Vector2.INF
	if not spot.is_finite():
		return false
	if h.pos.distance_to(spot) > DEN_STOP_M:
		walk(mind, h, arena, map, mind.walk_to(spot, map))
	else:
		stand(mind, h, arena)
	return true


## Where the canister is meant to land: lead_k of the way Rivet will have walked by then, so a
## straight walk is not an answer by itself and a change of course after the lock is.
func _lead(arena: CombatArena) -> Vector2:
	var pit: EnemyPit = arena.squad_ai.pit
	var ahead: Vector2 = pit.rivet_vel * row.num("flight_s") * row.num("lead_k")
	var region: Rect2 = arena.guard_map.region()
	return (SquadMemory.target(arena) + ahead).clamp(region.position, region.end)


## The tick the next lob may start: sooner at a Rivet who has stood still for camp_s.
func _ready_at(e: EnemyAgent) -> int:
	if _still < row.ticks("camp_s"):
		return cooldown_until
	var saved: float = e.arch.weapon.cooldown_ticks * (1.0 - row.num("camp_cooldown_k"))
	return cooldown_until - roundi(saved)


func _wind(mind: SquadMind, h: Fighter, arena: CombatArena) -> void:
	var e: EnemyAgent = mind.agent
	if until - arena.tick > row.ticks("lock_s"):
		target = _lead(arena)
	if winding(TELL_A, row.ticks("lock_s"), mind, h, arena):
		return
	shell_from = h.pos + aim * SCOOP_M
	shell_to = target
	shell_began = arena.tick
	shell_lands = arena.tick + row.ticks("flight_s")
	shell_back = false
	e.shot_tick = arena.tick
	struck_pose = STRIKE_A
	rest(P_RECOVER, RECOVER, row.ticks("recover_s"), mind, h)
	cooldown_until = until + e.arch.weapon.cooldown_ticks


## The canister lands: on Rivet's spot (a parry sends it back), or back on the lobber.
func _shell(mind: SquadMind, h: Fighter, arena: CombatArena) -> void:
	if shell_lands < 0 or arena.tick < shell_lands:
		return
	var e: EnemyAgent = mind.agent
	var radius: float = e.arch.weapon.splash_radius_m
	if shell_back:
		shell_lands = -1
		PlayerShock.areas_of(arena).note_blast(shell_to, radius, arena.tick)
		if h.alive() and h.pos.distance_to(shell_to) <= radius:
			arena.hit_dir = shell_from.direction_to(shell_to)
			arena.hit_at = h.pos
			arena.damage(h, row.num("bat_damage"), arena.rivet.id, e.arch.weapon.id, &"blown")
			if h.alive():
				rest(P_STAGGER, STAGGER, row.ticks("parry_stagger_s"), mind, h)
		return
	if NewFoeStrike.bat(e, h, arena, shell_to, radius):
		shell_back = true
		shell_from = shell_to
		shell_to = h.pos
		shell_began = arena.tick
		shell_lands = arena.tick + row.ticks("bat_back_s")
		return
	shell_lands = -1
	@warning_ignore("return_value_discarded")
	RivetBlast.burst(arena, shell_to, e.arch.weapon.id, h.id)


## The close answer to a rush: the arm cocks out to the side, then sweeps him away.
func _swat(mind: SquadMind, h: Fighter, arena: CombatArena, map: GuardRouteMap) -> void:
	var e: EnemyAgent = mind.agent
	if winding(TELL_B, until - began, mind, h, arena):
		return
	e.aim = aim
	e.shot_tick = arena.tick
	struck_pose = STRIKE_B
	var w: EnemyWeapon = e.arch.alt_weapon
	var to: Vector2 = arena.rivet.pos - h.pos
	var parried: bool = false
	if w.strikes(aim, to, arena.rivet.radius_m) and map.sight_line(h.pos, arena.rivet.pos):
		var amount: float = row.num("swat_damage")
		parried = NewFoeStrike.land(e, arena, map, w, amount) == NewFoeStrike.Result.PARRIED
	if parried:
		struck_pose = &""
		rest(P_STAGGER, STAGGER, row.ticks("parry_stagger_s"), mind, h)
	else:
		rest(P_RECOVER, RECOVER, row.ticks("swat_recover_s"), mind, h)
