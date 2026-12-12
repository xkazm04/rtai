class_name BossHook
extends ArenaHook
## The boss fight in the arena (station file data/tables/arena_stations/bosses.json), live only
## under `--boss=<id>` (`--phase=N` starts at phase N, 1-based). It stands Rivet and the boss at
## the boss's arena record, steps BossFight after the stage, lands its hits on Rivet through the
## CombatArena chokepoint, and spawns the adds it asks for. The boss's body is one of the arena's
## hostiles (brain_owned), so every weapon, the claw and the four ghosts hit it as they hit
## anyone; the hp they take is routed back through BossFight.hurt() (punish window, phase floors,
## the invulnerable transition). The fight's beats go out as Events through CombatArena
## (announce_boss, announce_tell): features/combat is their declared emitter. Without --boss
## this hook does nothing, so no other station and no golden moves.

var fight: BossFight = null
## The adds the boss called in (each a one-phase bosses.json row on its own BossFight).
var adds: BossAdds = BossAdds.new()
var origin: Vector2 = Vector2.ZERO
## The fight's floor (the arena record's area): the boss and its adds never leave it.
var bounds: Rect2 = Rect2()
var defeated_tick: int = -1
## Hit counts for the bot's numbers: attacks begun / that landed, per attack id.
var tries: Dictionary[StringName, int] = {}
var landed: Dictionary[StringName, int] = {}
var rolled: Dictionary[StringName, int] = {}
var dealt: float = 0.0
## Rivet's lowest hp during the fight (telemetry: how close a run came to a death; call C).
var rivet_hp_min: float = INF
## New stuns on the boss body, and those that dazed it (telemetry: Ohm's bolt on the fight).
var stuns: int = 0
## Kerf's blink line on the boss script's bodies (bosses.json kerf_line_m).
var kerf_line: BossKerfLine = BossKerfLine.new()
var dazes: int = 0
## --stance: his stance and Rivet's parry. Null with it off.
var stance: BossStance = null
## Idle and far-away time, flag on or off (telemetry `brain`).
var meter: BossMeter = BossMeter.new()
## Mounted by a wave (GauntletBoss), not by --boss: its brain is on whatever the flag says.
var embedded: bool = false
var _arena: CombatArena = null
var _last_hp: float = 0.0
var _rng: RngRegistry = null
var _hooks_cleared: bool = false
## The boss script's extra bodies in the hostiles now (BossMoves.bodies()).
var _extra: Array[Fighter] = []
## The boss script's solid boxes in the stage's walls now (BossMoves.solids()).
var _solids: Array[Rect2] = []
var _stun_seen: int = 0


func setup(stage: ArenaStage, ctx: WorldContext) -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var boss_id: StringName = StringName(_arg(args, "--boss"))
	if boss_id == &"":
		return
	var spec: BossSpec = BossSpec.shipped(boss_id)
	if spec == null:
		return
	var delay: String = _arg(args, "--repair-delay")  # dev: try call C's lever without a data edit
	if delay.is_valid_float():
		spec.rivet_repair_delay_s = maxf(float(delay), 0.0)
	spec.apply_repair(stage.arena.tuning)
	BossFloor.clear(stage)
	var area: ArenaPlan.Area = stage.plan.area(String(spec.arena.area))
	var at: Vector2 = area.rect.get_center() if area != null else stage.arena.rivet.pos
	var ground: Rect2 = area.rect if area != null else Rect2(at - Vector2(20, 20), Vector2(40, 40))
	stage.arena.rivet.pos = at + spec.arena.rivet_at
	engage(stage, ctx.rng, spec, at + spec.arena.boss_at, ground)
	fight.start(maxi(int(_arg(args, "--phase", "1")) - 1, 0))
	_last_hp = fight.body.hp
	_arena.announce_boss(boss_id)
	Log.info("bosses", "%s engaged in %s, phase %d" % [boss_id, spec.arena.id, fight.phase + 1])


## Mounts `spec`'s fight at `boss_at` inside `ground` on a stage that is not the dev arena (the
## gauntlet's boss wave, `embedded`): the brain is on, the floor is not cleared, Rivet stays put.
## The caller starts the fight (`fight.start()`) and announces it.
func engage(
	stage: ArenaStage, rng: RngRegistry, spec: BossSpec, boss_at: Vector2, ground: Rect2
) -> void:
	_arena = stage.arena
	_rng = rng
	origin = ground.get_center()
	bounds = ground
	fight = BossFight.new(spec, rng.stream(spec.rng), boss_at)
	fight.body.brain_owned = true
	fight.body.id = 9000
	_arena.hostiles.append(fight.body)
	fight.moves.bind(fight, rng)
	fight.brain = BossBrain.enrol(fight, rng.stream(spec.rng))
	if fight.brain == null and embedded:
		fight.brain = BossBrain.new(fight, rng.stream(spec.rng))
	stance = BossStance.enrol(_arena, fight)
	adds.stance = stance
	_connect()


## A named stream of the fight's RNG registry (the human-like bot's reads: BossBotRead).
func stream(system: StringName) -> RandomNumberGenerator:
	return _rng.stream(system)


## Rivet's position now (view helpers: BossCam).
func rivet_pos() -> Vector2:
	return _arena.rivet.pos if _arena != null else origin


func step(stage: ArenaStage, tick: int) -> void:
	if fight == null:
		return
	if not _hooks_cleared:  # hooks set up after this one (station files load in name order)
		_hooks_cleared = true
		if not embedded:
			BossFloor.clear_claw_cops(stage)
			BossFloor.park(stage, fight.spec.arena, origin)  # the car service comes after setup
	BossAdds.route(fight, _last_hp, _ghost_k(stage))
	@warning_ignore("return_value_discarded")
	kerf_line.step(stage, fight)
	if stance != null:
		stance.step(_arena, fight)
	_last_hp = fight.body.hp
	meter.watch(stage)
	if fight.brain != null:
		fight.brain.habits.body_r = fight.body.radius_m  # hug is measured to the skin
	BossBrain.tick(stage, self)
	adds.step(_arena, tick)
	var r: Fighter = _arena.rivet
	rivet_hp_min = minf(rivet_hp_min, r.hp) if defeated_tick < 0 else rivet_hp_min
	_stun_check()
	var hit: float = fight.step(tick, r.pos, r.radius_m, r.exposed)
	hit = hit if r.alive() else 0.0  # the death beat: the boss plays on, a corpse takes no hit
	if stance != null and r.exposed:
		hit = stance.meet(_arena, fight, hit)
	hit = BossGuard.meet(_arena, fight, fight.attack, hit)
	_sync_bodies()
	_sync_solids(stage.walls)
	_keep_in(fight)
	adds.separate(fight)
	for f: BossFight in adds.fights:
		_keep_in(f)
	fight.body.exposed = fight.state != BossFight.State.TRANSITION
	_last_hp = fight.body.hp
	_land(r, hit)
	if fight.state == BossFight.State.DEFEATED and defeated_tick < 0:
		defeated_tick = tick


## The fight's hit on Rivet, or the roll that went through it.
func _land(r: Fighter, hit: float) -> void:
	if fight.met:  # a blow met the roll's i-frames: not spent, it may still land
		rolled[fight.hit_id()] = rolled.get(fight.hit_id(), 0) + 1
	if hit > 0.0 and not r.exposed:  # rolled through it (the roll's i-frames)
		rolled[fight.hit_id()] = rolled.get(fight.hit_id(), 0) + 1
	elif hit > 0.0:
		_arena.hit_dir = fight.aim
		_arena.hit_at = r.pos
		_arena.damage(r, hit, fight.body.id, StringName("boss_%s" % fight.hit_id()))
		var own: StringName = fight.hit_id() if hit > fight.late_hit else fight.spec.id
		landed[own] = landed.get(own, 0) + 1  # a late hit alone is the boss's, not the attack's
		dealt += hit


## The boss's ghost_k while Rivet is settled in a ghost form (the hp lost then is the ghost's).
func _ghost_k(stage: ArenaStage) -> float:
	var g: GhostPilot = stage.pilot.ghosts if stage.pilot != null else null
	return fight.spec.ghost_k if g != null and g.forms.current() != GhostForms.BASE else 1.0


## A new stun on the boss's body (FightAreas: Ohm's bolt, the electro gun) dazes the fight.
func _stun_check() -> void:
	var fx: FighterFx = _arena.areas.fx.get(fight.body.id) if _arena.areas != null else null
	var s: int = fx.stun_ticks if fx != null else 0
	stuns += 1 if s > _stun_seen else 0
	if s > _stun_seen and not BossBody.shrugs(fight, s) and fight.daze(s):
		dazes += 1
		Log.info("bosses", "%s dazed %d ticks" % [fight.spec.id, fight.dazed])
	_stun_seen = s


## The arena's hostiles hold exactly the boss script's extra bodies (Servo's drones).
func _sync_bodies() -> void:
	var now: Array[Fighter] = fight.moves.bodies()
	for b: Fighter in _extra:
		if not now.has(b):
			_arena.hostiles.erase(b)
	for b: Fighter in now:
		if not _extra.has(b):
			b.brain_owned = true
			_arena.hostiles.append(b)
	_extra = now


## The stage's walls hold exactly the boss script's solid boxes (Servo's crates), after its own.
func _sync_solids(walls: ArenaWalls) -> void:
	for b: Rect2 in _solids:
		walls.boxes.erase(b)
	_solids = fight.moves.solids()
	walls.boxes.append_array(_solids)


## A body stays on the fight's floor (a ram or a charge stops at its edge).
func _keep_in(f: BossFight) -> void:
	var inner: Rect2 = bounds.grow(-f.body.radius_m)
	f.body.pos = f.body.pos.clamp(inner.position, inner.end)


func write_state(out: StreamPeerBuffer) -> void:
	if fight != null:
		fight.write_state(out)
		adds.write_state(out)
		if stance != null:
			stance.write_state(out)
		if fight.brain != null:
			fight.brain.write_state(out)


func telemetry() -> Dictionary:
	if fight == null:
		return {}
	return {
		"boss": String(fight.spec.id),
		"phase": fight.phase + 1,
		"hp_frac": fight.hp_frac(),
		"defeated_tick": defeated_tick,
		"tries": tries.duplicate(),
		"landed": landed.duplicate(),
		"rolled": rolled.duplicate(),
		"dealt": dealt,
		"rivet_hp_min": rivet_hp_min if rivet_hp_min < INF else -1.0,
		"repair_delay_s": _arena.tuning.rivet["repair_delay_s"],
		"stuns": stuns,
		"kerf_line_cuts": kerf_line.cuts,
		"dazes": dazes,
		"adds_spawned": adds.fights.size(),
		"adds_tries": adds.tries,
		"adds_landed": adds.landed,
		"moves": fight.moves.telemetry(),
		"stance": stance.telemetry() if stance != null else {},
		"brain": meter.telemetry(fight.brain),
	}


func attach_view(view: Node) -> void:
	if fight != null:
		BossView.attach(view, self, _arena)


func _connect() -> void:
	var errs: Array[Error] = [
		fight.attack_windup.connect(_on_windup),
		fight.attack_active.connect(_on_active),
		fight.adds_wanted.connect(_on_adds),
		fight.phase_changed.connect(_on_phase),
		fight.defeated.connect(_on_defeated),
	]
	assert(errs.all(func(e: Error) -> bool: return e == OK))


func _on_windup(attack: StringName) -> void:
	tries[attack] = tries.get(attack, 0) + 1
	_arena.announce_tell(attack)


## An attack with `buff_adds` (King's decree) buffs the standing adds from its active window.
func _on_active(_attack: StringName) -> void:
	if fight.attack != null and fight.attack.buff_ticks > 0:
		adds.buff(fight.attack, fight.now())


func _on_phase(index: int, id: StringName) -> void:
	Log.info("bosses", "%s phase %d (%s)" % [fight.spec.id, index + 1, id])


func _on_defeated() -> void:
	Log.info("bosses", "%s defeated" % fight.spec.id)


## The adds the boss asks for: its bosses.json row when there is one (King's gang), else the
## arena's contractor guards (a boss whose add row has not landed yet).
func _on_adds(archetype: StringName, count: int) -> void:
	var points: Array[Vector2] = []
	var base: Vector2 = fight.body.pos if fight.spec.arena.adds_from_boss else origin
	for p: Vector2 in fight.spec.arena.add_spawns:
		points.append(base + p)
	if points.is_empty():
		return
	var row: BossSpec = BossSpec.shipped(archetype)
	if row == null:
		for i: int in mini(count, adds.cap - _arena.hostiles_alive() + 1):
			@warning_ignore("return_value_discarded")
			_arena.spawn_guard(points[i % points.size()])
		return
	var n: int = adds.spawn(_arena, row, _rng.stream(row.rng), points, count)
	Log.info("bosses", "%s: %d %s" % [fight.spec.id, n, archetype])


static func _arg(args: PackedStringArray, flag: String, fallback: String = "") -> String:
	for a: String in args:
		if a == flag or a.begins_with(flag + "="):
			return a.substr(flag.length() + 1)
	return fallback
