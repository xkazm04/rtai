class_name PlayWatch
extends Node
## n40 tooling, the play-pass (dev only): `--play-watch=<abs json>` samples the fight's CombatArena
## once a sim tick into PlayWatchRules and writes its episodes on exit (tools/night/play_pass.mjs
## reads them). Attached by FightFrames.attach beside the frame log, so the arena, the gauntlet
## and survival carry it; a host with no ArenaSession `session` gets nothing.

const SCHEMA: String = "gtai.play-watch/1"
## The file is written every this many ticks too: a run the smoke stops at its first script error
## (the process tree killed, no exit notification) still leaves what was watched until then.
const SAVE_TICKS: int = 600

var out_path: String = ""
var stage: CollectCallStage = null
var rules: PlayWatchRules = PlayWatchRules.new()
var _last_tick: int = -1
var _written: bool = false


static func attach(parent: Node, args: ArenaArgs) -> void:
	if not args.has("--play-watch"):
		return
	var held: Object = parent.get("session")
	var session: ArenaSession = held as ArenaSession
	if session == null or session.stage == null:
		Log.warn("play_watch", "no arena session on %s: nothing watched" % parent.name)
		return
	var watch: PlayWatch = PlayWatch.new()
	watch.out_path = args.text("--play-watch")
	watch.stage = session.stage
	parent.add_child(watch)


func _process(_delta: float) -> void:
	var arena: CombatArena = stage.arena if stage != null else null
	if arena == null or arena.rivet == null or arena.tick == _last_tick:
		return
	var bosses: Dictionary[Fighter, BossFight] = _bosses()
	var foes: Array[PlayWatchRules.Foe] = []
	for fighter: Fighter in arena.hostiles:
		if fighter.alive():
			var fight: BossFight = bosses.get(fighter, null)
			foes.append(_foe(fighter, fight))
	if _last_tick < 0 and arena.walls != null:
		rules.solids = arena.walls.solids()
	_last_tick = arena.tick
	rules.step(arena.tick, arena.rivet.pos, arena.rivet.hp, foes, arena.shots.size())
	if rules.ticks % SAVE_TICKS == 0:
		_save()


## A boss's body is a hostile with no attack timers of its own: its BossFight (the stage's BossHook)
## says whether it is winding up, striking, recovering, down or changing phase.
func _bosses() -> Dictionary[Fighter, BossFight]:
	var out: Dictionary[Fighter, BossFight] = {}
	var arena_stage: ArenaStage = stage as ArenaStage
	if arena_stage == null:
		return out
	for hook: ArenaHook in arena_stage.hooks:
		var boss: BossHook = hook as BossHook
		if boss != null and boss.fight != null:
			out[boss.fight.body] = boss.fight
	return out


static func _foe(fighter: Fighter, fight: BossFight) -> PlayWatchRules.Foe:
	var foe: PlayWatchRules.Foe = PlayWatchRules.Foe.new()
	foe.id = fighter.id
	var kind: String = String(fighter.archetype) if fighter.archetype != &"" else "guard"
	foe.kind = "boss:" + String(fight.spec.id) if fight != null else kind
	foe.pos = fighter.pos
	foe.radius = fighter.radius_m
	foe.hp = fighter.hp
	foe.busy = fighter.tell_left > 0 or fighter.swing_left > 0 or fighter.burst_left > 0
	if fight != null:
		foe.busy = foe.busy or fight.state != BossFight.State.IDLE or fight.dazed > 0
	return foe


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_PREDELETE:
		write()


func write() -> void:
	if _written or out_path.is_empty():
		return
	_written = true
	_save()
	Log.info("play_watch", "play watch -> %s %d episode(s)" % [out_path, rules.episodes.size()])


func _save() -> void:
	if out_path.is_empty():
		return
	var doc: Dictionary = {
		"schema": SCHEMA,
		"ticks": rules.ticks,
		"episodes": rules.episodes,
		"dropped": rules.dropped,
		"summary": rules.summary(),
		"longest": rules.longest,
	}
	var f: FileAccess = FileAccess.open(out_path, FileAccess.WRITE)
	if f == null:
		Log.warn("play_watch", "cannot write %s" % out_path)
		return
	@warning_ignore("return_value_discarded")
	f.store_string(JSON.stringify(doc))
	f.close()
