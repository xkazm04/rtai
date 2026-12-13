class_name TellCues
extends RefCounted
## n7-melee: the ghost attacks' wind-ups had no sound (the audit's sound column: a hit played its
## HitCues knock, the tell before it nothing). This plays five cues (audio_cues.json rows; a
## missing row is silent) from what the stage already shows, on the tick it shows it:
## - ghost_press_tell where Tonnage's press will land, the tick a slam is armed (the dashed ring);
## - ghost_press_land where it lands, when the slam struck no body (a body hit plays HitCues'
##   ghost_slam; a whiff onto the road, or a car crush alone, was silent);
## - ghost_seize at the car, the tick Dent's gearbox seizes it (the tether);
## - ghost_lash, a bright crack at the aim point, the tick Dent's seize finds no car on the aim
##   line and the tether lashes out and frays (DentStage.miss_tick; a whine is kept for wind-ups);
## - ghost_bolt (HitCues' own bolt crackle) at the bolt's end when Ohm's bolt struck no body: a
##   bolt that burned a car, or reached nothing, was drawn in silence.
## Render side only: reads the stage, writes nothing back. `--tell-cues=off` = none (the before).

const PRESS_TELL: StringName = &"ghost_press_tell"
const PRESS_LAND: StringName = &"ghost_press_land"
const SEIZE: StringName = &"ghost_seize"
const LASH: StringName = &"ghost_lash"
const BOLT: StringName = &"ghost_bolt"

var played: int = 0
## Plays cue id at a position in metres on a tick: AudioService.cue, or a recorder in tests.
var _play: Callable
var _armed: bool = false
var _stomp_seen: int = -1
var _hits_seen: int = 0
var _seizes_seen: int = 0
var _misses_seen: int = 0
var _bolt_seen: int = -1
var _struck_seen: int = 0
var _foe_windups: Dictionary[int, int] = {}
var _foe_tick: int = -1
var _squad_shout: SquadShoutCue = SquadShoutCue.new()  # n39 squad: a cop calls the fallback


static func make(play: Callable) -> TellCues:
	var t: TellCues = TellCues.new()
	t._play = play
	return t


static func enabled() -> bool:
	return not OS.get_cmdline_user_args().has("--tell-cues=off")


## One view frame of the stage (quest 1, the arena and the city block share it).
func step(stage: CollectCallStage) -> void:
	foe_tells(stage.arena)
	var p: StagePilot = stage.pilot
	if p == null:
		return
	var h: HaulerStage = p.hauler
	if h != null:
		var armed: bool = h.form.on and h.form.windup_k() > 0.0
		press(armed, h.slam_point(stage), stage.tick)
		land(h.stomp_tick, h.stomp_hits, h.stomp_at, stage.tick)
	var d: DentStage = p.dent
	if d != null:
		seize(d.seizes, d.car.pos if d.car != null else stage.arena.rivet.pos, stage.tick)
		lash(d.misses, d.miss_to, stage.tick)
	var o: OhmStage = p.ohm
	if o != null and not o.bolt_path.is_empty():
		bolt(o.bolt_tick, o.struck, o.bolt_path[o.bolt_path.size() - 1], stage.tick)


## The press tell plays once per armed slam, on the first frame it shows armed.
func press(armed: bool, at: Vector2, tick: int) -> void:
	if armed and not _armed:
		_fire(PRESS_TELL, at, tick)
	_armed = armed


## Follow the actual baton and cannon tells. A stomp uses swing_left, so it never charges.
## Keeping only active tells also forgets cancelled attacks and fighters removed mid-tell.
func foe_tells(arena: CombatArena) -> void:
	if arena == null or arena.squad_ai == null or arena.tick == _foe_tick:
		return
	_foe_tick = arena.tick
	_squad_shout.step(arena, _fire)
	var active: Dictionary[int, int] = {}
	for h: Fighter in arena.hostiles:
		var mind: SquadMind = arena.squad_ai.minds.get(h.id)
		if mind == null or not h.alive():
			continue
		var weapon: StringName = mind.agent.arch.weapon.id
		var cue: StringName
		var left: int
		if weapon == &"baton" and h.swing_left > 0:
			cue = &"foe_baton_draw"
			left = h.swing_left
		elif weapon == &"war_cannon" and h.tell_left > 0:
			cue = &"foe_cannon_charge"
			left = h.tell_left
		else:
			continue
		if left > _foe_windups.get(h.id, 0):
			_fire(cue, h.pos, arena.tick)
		active[h.id] = left
	_foe_windups = active


## A new slam landing (stomp_tick moved) with no new body hit plays the landing thud.
func land(stomp_tick: int, stomp_hits: int, at: Vector2, tick: int) -> void:
	if stomp_tick == _stomp_seen:
		return
	if stomp_tick >= 0 and stomp_hits == _hits_seen:
		_fire(PRESS_LAND, at, tick)
	_stomp_seen = stomp_tick
	_hits_seen = stomp_hits


func seize(seizes: int, at: Vector2, tick: int) -> void:
	if seizes > _seizes_seen:
		_fire(SEIZE, at, tick)
	_seizes_seen = seizes


## A new miss (the seize found no car) plays the lash once, where the tether reaches.
func lash(misses: int, at: Vector2, tick: int) -> void:
	if misses > _misses_seen:
		_fire(LASH, at, tick)
	_misses_seen = misses


## A new bolt (bolt_tick moved) that struck no new body crackles where it ends.
func bolt(bolt_tick: int, struck: int, at: Vector2, tick: int) -> void:
	if bolt_tick == _bolt_seen:
		return
	if bolt_tick >= 0 and struck == _struck_seen:
		_fire(BOLT, at, tick)
	_bolt_seen = bolt_tick
	_struck_seen = struck


func _fire(id: StringName, at: Vector2, tick: int) -> void:
	played += 1
	_play.call(id, at, tick)
