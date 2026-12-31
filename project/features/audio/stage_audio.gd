class_name StageAudio
extends Node
## Quest 1's sound (the stage the bot and the player fight in): the AudioService, the Events hooks,
## the shot feed (a round in CombatArena.shots appears = its weapon's shot; it ends = a wall hit, or
## a body hit when an actor died that frame) and the voice player for the quest's lines. Everything
## reads the stage; nothing is written back.

## The riot's night-city bed is the quest stage's too, a little lower (a dock, not a crossing).
const STAGE_BED_TRIM_DB: float = -3.0
## n7-ranged: Rivet's picked-up rifle (audio_cues.json; pitch 1, gain -4 there = the before).
const RIVET_RIFLE_CUE: StringName = &"shot_rivet_rifle"

var service: AudioService
var hooks: StageHooks = StageHooks.new()
var voice: QuestVoice = QuestVoice.new()
## n7-melee: the melee and ghost hits' own sounds (null under `--hit-cues=off`).
var hit_cues: HitCues = null
## n7-melee: the ghost attacks' wind-up and whiff sounds (null under `--tell-cues=off`).
var tell_cues: TellCues = null
## n7-ranged: a weapons row's end_cue plays where its round ends (`--end-cue=off` = the before).
var end_cues: bool = not OS.get_cmdline_user_args().has("--end-cue=off")
## n45: the moments that were mute (null with --sound-gaps-n45 off).
var gaps: SoundGaps = null
var radio: CarRadio = CarRadio.new()
var _stage: CollectCallStage
var _shots: Dictionary[Shot, Vector2] = {}
var _squad_tick: int = -1
## n39 foes: the new kinds' tell sounds and the snapper's armed jaw (render side).
var _foe_tells: NewFoeTells = NewFoeTells.new()


## Builds it all under `parent`: `bus` is the EventBus of the play (or the Events autoload).
static func attach(
	parent: Node, stage: CollectCallStage, system: QuestSystem, bus: EventBus, seed_value: int
) -> StageAudio:
	var a: StageAudio = StageAudio.new()
	a._stage = stage
	a._squad_tick = stage.arena.tick - 1
	a.service = AudioService.new(AudioTables.shipped(), seed_value)
	parent.add_child(a)
	a.add_child(a.service)
	var rivet_m: Callable = func() -> Vector2: return stage.arena.rivet.pos
	a.service.listener_fn = rivet_m
	a.add_child(a.hooks)
	a.hooks.rivet_id = stage.arena.rivet.id
	a.hooks.attach(a.service, bus, func() -> int: return stage.tick, rivet_m)
	a.service.loops.set_on(&"city_ambience", true, STAGE_BED_TRIM_DB)
	if HitCues.enabled():
		a.hit_cues = HitCues.attach(stage.arena, a.service.tables.hits, a.service.cue)
	if TellCues.enabled():
		a.tell_cues = TellCues.make(a.service.cue)
	StanceSound.attach(stage.arena, a.service.cue)
	NewFoeBreakSound.attach(stage.arena, a.service.cue)  # n40 foes: their own break and finish
	ImpactSound.offer(stage.arena, a.service.cue)  # n39 impact (--impact)
	a.gaps = SoundGaps.attach(stage.arena, a.service)
	a.add_child(a.radio)
	a.radio.listen(bus)
	a.add_child(a.voice)
	a.voice.bind(a.service, system)
	return a


func _process(_delta: float) -> void:
	if _stage == null:
		return
	_end_boss_loop()
	if tell_cues != null:
		tell_cues.step(_stage)
	_squad_attacks(_stage.arena)
	if gaps != null:
		gaps.step(_stage as ArenaStage)
	var gun: GunHand = _stage.arena.gun
	if gun != null and gun.trigger.charge == 1:  # a charge gun starts charging (lane gunplay)
		@warning_ignore("return_value_discarded")
		service.cue(&"tazer_charge", _stage.arena.rivet.pos, _stage.tick)
	var live: Dictionary[Shot, Vector2] = {}
	for s: Shot in _stage.arena.shots:
		live[s] = s.pos
		if not _shots.has(s):
			@warning_ignore("return_value_discarded")
			service.cue(shot_cue(s), s.pos, _stage.tick)
	for s: Shot in _shots:
		if not live.has(s):
			var id: StringName = &"hit_flesh" if hooks.kill_pending else &"projectile_end"
			if gaps != null:
				id = gaps.round_end(s)
			@warning_ignore("return_value_discarded")
			service.cue(id, _shots[s], _stage.tick)
			if end_cues and s.spec != null and s.spec.end_cue != &"":
				@warning_ignore("return_value_discarded")
				service.cue(s.spec.end_cue, _shots[s], _stage.tick)
	_shots = live
	if gaps != null:
		gaps.settle()
	if hooks.city_speaks:
		hooks.kill_pending = false


## n45: the city's audio is mounted on the same bus: it keeps the beds, the radio and the steps.
func leave_to_city(bus: EventBus) -> void:
	hooks.leave_to_city(bus)
	service.loops.set_on(&"city_ambience", false)
	radio.queue_free()


## Melee creates no Shot. Read the same release as the fighter animation, including a miss.
## A cancelled swing never enters cooldown. The shield finishes its lunge on shot_tick.
func _squad_attacks(arena: CombatArena) -> void:
	var now: int = arena.tick
	if arena.squad_ai == null or now == _squad_tick:
		return
	for h: Fighter in arena.hostiles:
		var mind: SquadMind = arena.squad_ai.minds.get(h.id)
		if mind == null or not h.alive():
			continue
		var e: EnemyAgent = mind.agent
		if NewFoes.is_kind(h.archetype):  # n39 foes: their brains keep their own clocks
			_foe_tells.play(service.cue, NewFoes.brain_of(mind), h, arena.rivet.pos, now)
			var strike: StringName = NewFoeSound.released(mind, _squad_tick, now)
			if strike != &"":
				@warning_ignore("return_value_discarded")
				service.cue(strike, h.pos, now)
			continue
		if not e.melee() or e.cooldown <= 0 or h.swing_tick < 0:
			continue
		var release: int = h.swing_tick + e.arch.telegraph_ticks
		if mind.shield != null:
			release = e.shot_tick
		if release > _squad_tick and release <= now:
			var cue: StringName = melee_cue(e.arch.weapon.id, h.archetype)
			if cue != &"":
				@warning_ignore("return_value_discarded")
				service.cue(cue, h.pos, now)
	_squad_tick = now


static func melee_cue(weapon: StringName, kind: StringName) -> StringName:
	match weapon:
		&"baton":
			return &"foe_baton"
		&"claw":
			return &"foe_claw"
		&"shove":
			return &"foe_warden" if kind == &"appliance_warden" else &"foe_shield"
	return &""


## The boss loop plays while Mertz stands: it ends when he goes down (not only with the contract).
func _end_boss_loop() -> void:
	var boss: Fighter = _stage.arena.boss
	if boss != null and not boss.alive() and service.loops.is_on(&"boss_loop"):
		service.loops.set_on(&"boss_loop", false)


## A round's shot cue: a table gun's own, Gloria's, Rivet's picked-up rifle (n7-ranged: his own,
## not the contractors'), else the contractors' rifle.
static func shot_cue(s: Shot) -> StringName:
	if s.spec != null and s.spec.shot_cue != &"":  # a table gun's own (lane gunplay)
		return s.spec.shot_cue
	if s.weapon == &"gloria":
		return &"shot_gloria"
	if s.from_rivet and s.weapon == &"assault-rifle":
		return RIVET_RIFLE_CUE
	if not s.from_rivet and s.weapon == &"pistol":  # n32-melee: a patrol cop's pop
		return &"shot_cop_pistol"
	if not s.from_rivet and s.weapon == &"rifle":  # a SWAT rifle's heavier crack
		return &"shot_swat_rifle"
	if not s.from_rivet and s.weapon == &"cannon":  # n32-melee: the gunner's heavy bolt
		return &"shot_gunner_cannon"
	if not s.from_rivet and s.weapon == &"rocket":
		return &"foe_rocket"
	if not s.from_rivet and s.weapon == &"turret_gun":
		return &"foe_turret"
	if not s.from_rivet and s.weapon == &"war_cannon":
		return &"foe_war_cannon"
	if not s.from_rivet and s.weapon == &"shotgun":
		return &"shotgun"
	if (
		(not s.from_rivet and s.weapon == &"baton")
		or (not s.from_rivet and s.weapon == &"claw")
		or (not s.from_rivet and s.weapon == &"shove")
	):
		return melee_cue(s.weapon, &"")
	return &"shot_assault_rifle"
