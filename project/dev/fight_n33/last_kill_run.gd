class_name LastKillRun
extends RefCounted
## One seed of the last-kill probe: the gauntlet entry stepped by its own _physics_process, so the
## hold under test is the shipped code. Records, per first-pick wave end, the last kill and when
## the cards became visible; needs come from LastKillNeed.

const BOT_PATH: String = "res://features/gauntlet/bot/gauntlet_bot.gd"
const Entry = preload("res://dev/gauntlet/gauntlet.gd")

var hold: int = 0
var view_parent: Node = null
var _tick: int = 0
var _offered: int = -1
var _hooks: SignatureKills = null


func play(seed_id: int, profile: StringName, waves_cap: int) -> Array[Dictionary]:
	var entry: Entry = _open(seed_id, profile, waves_cap)
	if entry == null:
		return []
	var need: LastKillNeed = LastKillNeed.new(_hooks.gibs)
	_watch(entry, need)
	var ends: Array[Dictionary] = []
	var shown: bool = false
	var view: GauntletPickView = entry.pick_view
	while not entry.waves.done and _tick < LastKillRun.cap():
		_tick = entry.session.tick()
		entry._physics_process(SimClock.TICK_DT)
		need.sample(_tick + 1)
		if _offered >= 0 and not shown and view.visible:
			ends.append(
				_end(seed_id, entry.waves.pick_wave(), _offered, entry.session.tick(), need)
			)
			shown = true
		if shown and not view.visible and entry.waves.pending.is_empty():
			shown = false
			_offered = -1
	view.free()
	entry.session.close()
	entry.free()
	return ends


func _open(seed_id: int, profile: StringName, waves_cap: int) -> Entry:
	var entry: Entry = Entry.new()
	entry.run.seed = seed_id
	entry.run.profile = profile
	entry.pilot = (load(BOT_PATH) as GDScript).new()
	entry.session = GauntletSession.open_street(Events, Data, entry.run, entry.pilot)
	if entry.session == null:
		return null
	entry.pilot.configure(profile, &"random", seed_id)
	entry.pilot.bind(entry.run, entry.session)
	entry.waves = GauntletWaves.attach(entry.session, entry.run, entry.pilot, waves_cap)
	entry.waves.manual_picks = true
	var view: GauntletPickView = GauntletPickView.new()
	view.waves = entry.waves
	view.pilot = entry.pilot
	view.hold_ticks = hold
	if hold < 0:
		var est: LastKillHold = LastKillHold.new()
		est.attach(entry.session)
		view.hold_source = est.ticks
	view_parent.add_child(view)
	entry.pick_view = view
	_hooks = entry.session.kills_hook.kills
	return entry


func _watch(entry: Entry, need: LastKillNeed) -> void:
	@warning_ignore("return_value_discarded")
	_hooks.killed.connect(
		func(v: int, ser: int, row: SignatureKill, _a: Vector2, _d: Vector2) -> void:
			need.on_killed(v, ser, row, _tick)
	)
	@warning_ignore("return_value_discarded")
	entry.session.stage.arena.kill_landed.connect(
		func(v: Fighter, w: StringName, _d: Vector2, _a: Vector2, _k: StringName) -> void:
			need.on_landed(v, w, _tick)
	)
	@warning_ignore("return_value_discarded")
	entry.waves.pick_offered.connect(_on_offered)


static func cap() -> int:
	return 36000


func _on_offered(_ids: Array[StringName]) -> void:
	_offered = _tick


func _end(seed_id: int, wave: int, offered: int, shown_at: int, need: LastKillNeed) -> Dictionary:
	var out: Dictionary = {
		"seed": seed_id,
		"wave": wave,
		"offered": offered,
		"cards": shown_at,
		"hold": shown_at - offered
	}
	var last: LastKillRec = need.last_before(offered)
	if last != null and last.serial >= 0:
		need.settle_ahead(last, shown_at, _hooks.hold)
	out.kill = {} if last == null else last.to_dict(shown_at)
	return out
