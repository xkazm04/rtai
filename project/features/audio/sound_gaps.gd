class_name SoundGaps
extends RefCounted
## n45 (--sound-gaps-n45, off by default): the moments of a fight that a player sees and that made
## no sound, or a wrong one, from cues the game already has (audio_cues.json `gaps`: moment ->
## cue). Found by counting (tools/audio/sound_count.mjs), nobody has judged them by ear:
## - Rivet is hit: only a boss's tazer and the city's police said so; every other round or blow
##   on him was the tick of a round on concrete, or nothing;
## - a round he bats back, and his blade on a riot shield: nothing;
## - a round that hits a body and does not kill: the concrete tick again, the same file each time;
## - a boss's blow let go, when no part of him sounds for it: nothing.
## Render side only: reads the arena, writes nothing back.

const FLAG: String = "--sound-gaps-n45"
## Rivet's own hit at most every so many ticks (fire burns him every tick).
const HURT_GAP_TICKS: int = 6
const STEP_VOICES: int = 3

var _arena: CombatArena = null
var _cues: Dictionary[StringName, StringName] = {}
## Plays cue id at a position in metres on a tick: AudioService.cue, or a recorder in tests.
var _play: Callable
var _hurt_tick: int = -HURT_GAP_TICKS
## Who the rounds of this frame struck: [weapon, moment], oldest first.
var _struck: Array[Array] = []
var _fights: Array[BossFight] = []


static func on() -> bool:
	return LaunchArgs.on(FLAG)


## Null with the flag off.
static func attach(arena: CombatArena, service: AudioService) -> SoundGaps:
	return make(arena, service.tables.gaps, service.cue) if on() else null


static func make(
	arena: CombatArena, cues: Dictionary[StringName, StringName], play: Callable
) -> SoundGaps:
	var g: SoundGaps = SoundGaps.new()
	g._arena = arena
	g._cues = cues
	g._play = play
	@warning_ignore_start("return_value_discarded")
	arena.damaged.connect(g._on_damaged)
	arena.struck.connect(g._on_struck)
	arena.deflected.connect(g._on_deflected)
	MeleeContact.blocks(arena).landed.connect(g._on_shield)
	@warning_ignore_restore("return_value_discarded")
	return g


## Rivet's steps had two voices for files longer than his stride at a run: one step in five was
## refused, so his gait limped to the ear. A third voice carries them all.
static func even_steps(tables: AudioTables) -> void:
	var step_cue: AudioCue = tables.cue(&"footstep")
	if on() and step_cue != null:
		step_cue.max_voices = STEP_VOICES


## A car's door: a hijack slams it (AudioHooks), getting in and out did not. Nothing when off.
static func doors(bus: EventBus, play: Callable, cues: Dictionary[StringName, StringName]) -> void:
	if not on():
		return
	var slam: Callable = func(_id: int) -> void: play.call(cues.get(&"door", &""))
	@warning_ignore_start("return_value_discarded")
	bus.vehicle_entered.connect(slam)
	bus.vehicle_exited.connect(slam)
	@warning_ignore_restore("return_value_discarded")


## Each frame: listens to a boss once he is there.
func step(stage: ArenaStage) -> void:
	if stage == null:
		return
	for hook: ArenaHook in stage.hooks:
		var boss: BossHook = hook as BossHook
		if boss == null or boss.fight == null or _fights.has(boss.fight):
			continue
		_fights.append(boss.fight)
		@warning_ignore("return_value_discarded")
		boss.fight.attack_active.connect(_on_strike.bind(boss.fight.body))


## What a round that ended this frame sounds like: the body it struck, else the wall. A round on
## Rivet is his own hit (already played), so it leaves no second sound (&"").
func round_end(s: Shot) -> StringName:
	for i: int in _struck.size():
		if _struck[i][0] == s.weapon:
			var moment: StringName = _struck[i][1]
			_struck.remove_at(i)
			return _cues.get(moment, &"")
	return &"projectile_end"


## The frame's rounds have all been voiced.
func settle() -> void:
	_struck.clear()


func _on_struck(victim: Fighter, _dir: Vector2, _lethal: bool, weapon: StringName) -> void:
	var moment: StringName = &"round_on_metal"
	if victim == _arena.rivet:
		moment = &"round_on_rivet"
	elif not HitSpray.robot(victim):
		moment = &"round_on_flesh"
	_struck.append([weapon, moment])


func _on_damaged(v: Fighter, _n: float, _w: StringName, _at: Vector2, _k: float) -> void:
	if v != _arena.rivet or _arena.tick - _hurt_tick < HURT_GAP_TICKS:
		return
	_hurt_tick = _arena.tick
	_fire(&"rivet_hurt", v.pos)


func _on_deflected(at: Vector2, _back: Vector2) -> void:
	_fire(&"deflect", at)


func _on_shield(victim: Fighter, _weapon: StringName) -> void:
	_fire(&"shield_block", victim.pos)


func _on_strike(attack: StringName, body: Fighter) -> void:
	_fire(attack, body.pos)


func _fire(moment: StringName, at: Vector2) -> void:
	var id: StringName = _cues.get(moment, &"")
	if id != &"":
		_play.call(id, at, _arena.tick)
