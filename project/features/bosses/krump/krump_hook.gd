class_name KrumpHook
extends ArenaHook
## Krump in the arena beyond the boss hook (station file krump.json, stepped after it): each tick
## KrumpShield turns back the rounds of Rivet's that would meet the raised shield in their next
## tick of flight, and KrumpEcho lands the backhand's second beat. Live only when the boss on
## the floor is Krump; otherwise it does nothing.

## Ticks before a death whose blows are listed with it.
const DEATH_WINDOW: int = 360
## Rivet is "off the floor" outside the fight's floor shrunk by this (the hub's side of its wall).
const FLOOR_IN_M: float = 0.5
## He keeps this far inside the floor's edge.
const EDGE_M: float = 4.0
## n38: Rivet out of his sight this long ON the floor (wedged behind the wreck and a crate) is
## hunted round the cover instead of waited for in the middle (a duel bot sat 2 minutes there).
const HUNT_TICKS: int = 180

var _fight: BossFight = null
var _moves: KrumpMoves = null
var _looked: bool = false
var _boss: BossHook = null
## The general's landing spot was checked (once, the tick he ejects).
var _landed: bool = false
## Where his body stood after the last tick (a fast step through a wall is undone).
var _prev: Vector2 = Vector2.INF
var _rivet: Fighter = null
var _swung: bool = false  # Rivet was swinging last tick (n38: the medal's clang)
var _shots: int = 0  # the stage's shot count after the last tick (n38: the deflect)
## Returned rounds that hit Rivet, and the hp they took (telemetry).
var _hits: int = 0
var _hp: float = 0.0
## The hp the backhand's second beat took (telemetry).
var _echo_hp: float = 0.0
## Telemetry (n37 fairness): hp each of his blows took off Rivet, per `phase:blow`; Rivet's deaths
## per phase; and for each death the blows of its last DEATH_WINDOW ticks, oldest first.
var _hp_by: Dictionary[String, float] = {}
var _deaths_by: Dictionary[String, int] = {}
var _death_chains: Array[String] = []
var _recent: Array[String] = []
var _recent_at: Array[int] = []


func step(stage: ArenaStage, _tick: int) -> void:
	if not _looked:
		_looked = true
		_find(stage)
	if _moves == null:
		return
	var vel: Vector2 = _fight.brain.seen.vel if _fight.brain != null else Vector2.ZERO
	@warning_ignore("return_value_discarded")
	_moves.shield.step(stage.arena, _fight, _moves.ejected, vel)
	_echo_hp += _moves.echo.step(stage.arena, _fight)
	var duel: bool = _fight.brain != null  # n37: walls, routes and landing are the duel's only
	if duel and (_landed or not _moves.ejected):  # the eject's jump is KrumpLanding.pick's
		_fight.body.pos = KrumpLanding.stopped(stage.walls, _prev, _fight.body.pos)
	_prev = _fight.body.pos
	var off: bool = not _boss.bounds.grow(-FLOOR_IN_M).has_point(_rivet.pos)
	_moves.sight.way = Vector2.ZERO
	if duel and off and _rivet.alive():
		_moves.sight.way = KrumpSight.route(stage.walls, _rivet.pos, _boss.origin, _rivet.radius_m)
	var b: Fighter = _fight.body
	var lost: bool = _moves.sight.blind > 0
	var hunt: bool = duel and not off and _moves.sight.blind > HUNT_TICKS and _rivet.alive()
	_moves.sight.home = _rivet.pos if hunt else _boss.origin
	_moves.sight.home_way = (
		KrumpSight.route(stage.walls, b.pos, _moves.sight.home, b.radius_m)
		if lost
		else Vector2.ZERO
	)
	_n38(stage, duel)
	if _moves.fence.covered():  # his blade takes what comes at his front this tick
		_fight.body.exposed = false
	if _moves.ejected and not _landed and duel:
		_landed = true
		var floor: Rect2 = _boss.bounds
		_fight.body.pos = KrumpLanding.pick(_moves, _fight.body, stage.walls, floor, _rivet.pos)
		_prev = _fight.body.pos


## n38: the suit keeps off cover and reels from perfect defence; any parry buys a beat (the suit
## and the general alike); on foot a point-blank gun is batted aside.
func _n38(stage: ArenaStage, duel: bool) -> void:
	var b: Fighter = _fight.body
	if not _moves.ejected and duel and stage.walls != null:
		_moves.suit.stride.room = _moves.suit.stride.room_from(stage.walls.boxes, b.pos, b.radius_m)
	var parry: int = _boss.stance.parry_tick if _boss.stance != null else -1
	@warning_ignore("return_value_discarded")
	_moves.suit.reel.step(_fight, parry)  # on foot too: a parried sabre buys its beat (c10)
	if not _moves.ejected:
		_medal()
	if _moves.ejected and _landed:
		@warning_ignore("return_value_discarded")
		_moves.fence.deflect.step(stage.arena, _fight, _moves.fence, stage.shots_fired != _shots)
	_shots = stage.shots_fired


## The medal turns a blade at the suit's front: nothing of Rivet's reaches it next tick; a swing
## begun into it clangs (the medal's flash and spark).
func _medal() -> void:
	var swinging: bool = _fight.brain != null and _fight.brain.seen.swinging
	var swung: bool = swinging and not _swung
	_swung = swinging
	var clangs: int = _moves.suit.medal.clangs
	var breathing: bool = _moves.tempo.left > 0
	if not _moves.suit.medal.step(_fight, _rivet, _moves.ejected, swung, breathing):
		return
	_fight.body.exposed = false
	if _moves.suit.medal.clangs != clangs:
		_moves.shield.last_tick = _fight.now()
		var b: Fighter = _fight.body
		_moves.shield.last_at = b.pos + b.facing * (b.radius_m + KrumpDraw.SHIELD_OUT_M)


func telemetry() -> Dictionary:
	if _moves == null:
		return {}
	return {
		"reflected": _moves.shield.reflected,
		"reflected_hits": _hits,
		"reflected_hp": _hp,
		"echo_hp": _echo_hp,
		"hp_by": _hp_by.duplicate(),
		"deaths_by": _deaths_by.duplicate(),
		"death_chains": _death_chains.duplicate(),
	}


func _on_damaged(
	victim: Fighter, amount: float, weapon: StringName, _at: Vector2, _k: float
) -> void:
	if victim == _rivet and weapon == KrumpShield.ROUND:
		_hits += 1
		_hp += amount
	if victim == _rivet and amount > 0.0:
		_note(String(weapon).trim_prefix("boss_"), amount)


## One hit on Rivet in the per-blow numbers; a hit that kills closes its chain.
func _note(blow: String, amount: float) -> void:
	var phase: String = String(_fight.spec.phases[_fight.phase].id)
	var key: String = "%s:%s" % [phase, blow]
	_hp_by[key] = _hp_by.get(key, 0.0) + amount
	var now: int = _fight.now()
	while not _recent_at.is_empty() and now - _recent_at[0] > DEATH_WINDOW:
		_recent_at.remove_at(0)
		_recent.remove_at(0)
	_recent.append("%s %d" % [blow, roundi(amount)])
	_recent_at.append(now)
	if _rivet.hp <= 0.0:
		_deaths_by[phase] = _deaths_by.get(phase, 0) + 1
		_death_chains.append("%s: %s" % [phase, " > ".join(_recent)])
		_recent.clear()
		_recent_at.clear()


func _find(stage: ArenaStage) -> void:
	for h: ArenaHook in stage.hooks:
		var boss: BossHook = h as BossHook
		if boss != null and boss.fight != null and boss.fight.moves is KrumpMoves:
			_fight = boss.fight
			_boss = boss
			_moves = boss.fight.moves as KrumpMoves
			_moves.sight.home = boss.origin
			_moves.sight.inner = boss.bounds.grow(-EDGE_M)
			_rivet = stage.arena.rivet
			var err: Error = stage.arena.damaged.connect(_on_damaged)
			assert(err == OK)
