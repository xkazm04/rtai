class_name KronkHook
extends ArenaHook
## Kronk's own arena hook (station `kronk_fight`), live only under --boss=kronk; it runs before
## BossHook (station-file order), so the boss steps on this tick's Rivet. The magnet's pull:
## when the pull attack lands on Rivet he is dragged toward Kronk until he is in the boom's
## reach; a roll breaks the grip and solid cover stops the drag. It also counts the standing
## cultists for the halo, tells the moves whether Rivet can be hit (a roll's i-frames) and keeps
## the halo's chunks in the arena's hostiles. KronkMoves keeps the state (the replay hash).

const BOSS: StringName = &"kronk"

var _boss: BossHook = null
var _seen: int = 0
## The halo's chunks in the arena's hostiles now.
var _chunks: Array[Fighter] = []
## What hit the stuck magnet since the last step: the hp each hit took, and its weapon.
var _struck: Array[float] = []
var _struck_by: Array[StringName] = []
var _magnet: Fighter = null
## BossHook's landed counts as last seen, by attack id (a new one is a blow that cost Rivet hp).
var _landed: Dictionary[StringName, int] = {}
## The stance's last parry seen (a new one staggers him).
var _parried: int = -1000000


func step(stage: ArenaStage, tick: int) -> void:
	if _boss == null:
		_boss = find(stage)
	if _boss == null or _boss.fight == null or _boss.fight.spec.id != BOSS:
		return
	var moves: KronkMoves = _boss.fight.moves as KronkMoves
	if moves == null:
		return
	moves.halo.cultists = _boss.adds.standing()
	moves.adapt.hurts = _boss.landed
	moves.stride.top_y = _boss.bounds.position.y
	_sync(stage.arena.hostiles, moves.halo.list())
	_pass_on(stage.arena, moves, tick)
	if _boss.fight.brain != null:
		if stage.arena.areas != null:  # a punch does not push a giant across the yard
			stage.arena.areas.shove.mass_k[_boss.fight.body.id] = moves.tuning.shoved_k
		_throw(moves, stage.arena.rivet, stage.walls, tick)
		_reel(moves)
	var landed: int = _boss.landed.get(moves.tuning.pull_attack, 0)
	if landed > _seen:
		moves.grab()
	_seen = landed
	if moves.pull_left > 0:
		drag(moves, _boss.fight.body, stage.arena.rivet, stage.walls)


## A blow of his that cost Rivet hp throws him away from it (from the ring for a slam, from
## Kronk for the rest): shove.heavy_m or quick_m at shove.mps, stopped by solid cover.
func _throw(moves: KronkMoves, rivet: Fighter, walls: ArenaWalls, tick: int) -> void:
	var f: BossFight = _boss.fight
	for id: StringName in _boss.landed:
		var n: int = _boss.landed[id]
		if n > _landed.get(id, 0):
			var a: BossAttack = f.spec.attacks.get(id)
			var from: Vector2 = f.origin if a != null and f.attack == a else f.body.pos
			var away: Vector2 = rivet.pos - from
			moves.hit_heavy = a == null or a.tier == &"heavy"
			moves.hit_tick = tick
			moves.shove_dir = away.normalized() if away.length() > 0.05 else f.body.facing
			moves.shove_left = (
				moves.tuning.shove_heavy_m if moves.hit_heavy else moves.tuning.shove_quick_m
			)
		_landed[id] = n
	if moves.shove_left <= 0.0 or not rivet.alive():
		return
	var go: float = minf(moves.tuning.shove_mps * SimClock.TICK_DT, moves.shove_left)
	var want: Vector2 = rivet.pos + moves.shove_dir * go
	rivet.pos = walls.push_out(want, rivet.radius_m) if walls != null else want
	moves.shove_left -= go


## A parried blow staggers the giant (kronk.json press.reel_s, n38 gap 4): his recovery runs that
## much longer, all of it inside the punish window (BossFight.hurt counts t <= punish). A perfect
## parry is the fast way to beat him.
func _reel(moves: KronkMoves) -> void:
	var st: BossStance = _boss.stance
	if st == null or st.parry_tick <= _parried:
		return
	_parried = st.parry_tick
	moves.press.reel(_boss.fight)


## A hit while he reels from a parry is a counter (press.counter_k, n38 gap 4): it bites that much
## deeper before BossHook routes the loss (and the punish window's own factor) to his hp.
func _counter(body: Fighter, amount: float) -> void:
	var f: BossFight = _boss.fight
	var p: KronkPress = (f.moves as KronkMoves).press
	if f.brain == null or f.state != BossFight.State.RECOVER or f.t >= 0 or body.hp <= 0.0:
		return
	var extra: float = minf(amount * (p.tuning.counter_k - 1.0), body.hp - 1.0)
	if extra > 0.0:
		body.hp -= extra
		p.countered += extra


## What the stuck magnet took goes on to Kronk through the arena's own chokepoint (his stance
## and BossHook's routing see it like any hit on him).
func _pass_on(arena: CombatArena, moves: KronkMoves, tick: int) -> void:
	if _magnet == null:
		_magnet = moves.magnet.body
		var err: Error = arena.damaged.connect(_on_damaged)
		assert(err == OK)
	var jams: int = moves.magnet.jams
	for i: int in _struck.size():
		var hp: float = moves.magnet.take(_struck[i], tick)
		arena.damage(_boss.fight.body, hp, arena.rivet.id, _struck_by[i])
	if moves.magnet.jams > jams:
		Log.info("bosses", "kronk magnet jammed, tick %d" % tick)
	_struck.clear()
	_struck_by.clear()


func _on_damaged(
	victim: Fighter, amount: float, weapon: StringName, _at: Vector2, _k: float
) -> void:
	if victim == _magnet:
		_struck.append(amount)
		_struck_by.append(weapon)
	elif _boss != null and _boss.fight != null and victim == _boss.fight.body:
		_counter(victim, amount)


## The arena's hostiles hold exactly the halo's live chunks (every weapon hits them).
func _sync(hostiles: Array[Fighter], now: Array[Fighter]) -> void:
	for c: Fighter in _chunks:
		if not now.has(c):
			hostiles.erase(c)
	for c: Fighter in now:
		if not _chunks.has(c):
			hostiles.append(c)
	_chunks = now.duplicate()


## One tick of the drag on `rivet` toward `boss`.
static func drag(moves: KronkMoves, boss: Fighter, rivet: Fighter, walls: ArenaWalls) -> void:
	var to: Vector2 = boss.pos - rivet.pos
	var t: KronkTuning = moves.tuning
	if not rivet.alive() or not rivet.exposed:
		moves.release(&"rolled")
		return
	if to.length() <= t.pull_stop_m:
		moves.release(&"arrived")
		return
	var move: float = minf(t.pull_mps * SimClock.TICK_DT, to.length() - t.pull_stop_m)
	var want: Vector2 = rivet.pos + to.normalized() * move
	var got: Vector2 = walls.push_out(want, rivet.radius_m) if walls != null else want
	rivet.pos = got
	moves.pull_left -= 1
	if got.distance_to(want) > move * 0.5:  # solid cover holds him: the grip slips
		moves.release(&"cut")
	elif moves.pull_left <= 0:
		moves.release(&"spent")


## The stage's boss hook, or null.
static func find(stage: ArenaStage) -> BossHook:
	for h: ArenaHook in stage.hooks:
		if h is BossHook:
			return h
	return null
