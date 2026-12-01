extends Node
## n33 fight 01b (dev only): the real gauntlet entry at a 1920x1080 window with a chosen px/m,
## for the Movie Maker takes of tools/fight_n33/gauntlet_take.mjs (the gauntlet never sizes it).
## px/m comes from env GTAI_TAKE_PPM (gauntlet.gd rejects unknown flags). Every flag (--seed, --bot,
## --pick-view, --pick-hold ...) goes on to gauntlet.gd.

const PPM_ENV: String = "GTAI_TAKE_PPM"
const Entry = preload("res://dev/fight_n33/plasma/plasma_take.gd")

var _entry: Entry
var _need: LastKillNeed
var _offered: int = -1
var _last: LastKillRec
var _target_wave: int
var _target_hold: int
var _track: FileAccess
var _shots: Dictionary[StringName, int] = {}
var _gun_tick: int = -1
var _gun_log: int = -1


func _ready() -> void:
	TakeLab.apply()
	_entry = Entry.new()
	_entry.camera_ppm = float(OS.get_environment(PPM_ENV)) if OS.has_environment(PPM_ENV) else 32.0
	RivetLean.snap = OS.get_environment("GTAI_TAKE_NO_SNAP") != "1"  # n33 04c: the before arm
	get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	get_window().size = Vector2i(1920, 1080)
	add_child(_entry)
	if _entry.pick_view == null:
		return
	var armed: bool = OS.get_environment("GTAI_TAKE_BLADE_PRIMARY") == "1"
	if armed and _entry.pilot != null:
		_entry.session.world.loop().set_input(BladePrimary.new(_entry))
	_open_track()
	_target_wave = OS.get_environment("GTAI_TAKE_WAVE").to_int()
	_target_hold = _entry.pick_hold
	if _target_wave > 1 and _target_hold >= 0:
		# A matched take has the same play history through every preceding wave.
		_entry.pick_view.watch_deaths(_entry.session, _entry.cast)
		_entry.pick_view.hold_ticks = -1
	var hook: BrutalityHook = _entry.session.kills_hook
	_need = LastKillNeed.new(hook.kills.gibs if hook != null else null)
	if hook != null:
		@warning_ignore("return_value_discarded")
		hook.kills.killed.connect(_killed)
	@warning_ignore("return_value_discarded")
	_entry.session.stage.arena.kill_landed.connect(_landed)
	@warning_ignore("return_value_discarded")
	_entry.waves.pick_offered.connect(_offer)


func _open_track() -> void:
	if not OS.has_environment("GTAI_TAKE_TRACK"):
		return
	_track = FileAccess.open(OS.get_environment("GTAI_TAKE_TRACK"), FileAccess.WRITE)
	if _track == null:
		Log.error("take", "could not open the requested frame track")
		get_tree().quit(1)
		return
	@warning_ignore("return_value_discarded")
	RenderingServer.frame_post_draw.connect(_track_rivet)


## One row per rendered frame for the 2x crop (none once the gauntlet freed its session).
func _track_rivet() -> void:
	if not is_instance_valid(_entry) or _entry.session == null:
		return
	var rig: CutRig = _entry.cast.rigs.rig_for(_entry.session.stage.arena.rivet.id)
	var at: Vector2 = get_viewport().get_visible_rect().get_center()
	var cut: bool = false
	if rig != null:
		at = rig.get_global_transform_with_canvas().origin
		cut = (
			RivetFrames.weapon_of(rig) == RivetSwipe.PLASMA
			and MeleeSwing.cutting(rig.clips.strike_t, rig.clips.strike_ph)
		)
	@warning_ignore("return_value_discarded")
	_track.store_line(
		(
			"%d,%d,%.2f,%.2f,%d"
			% [Engine.get_process_frames(), _entry.session.tick(), at.x, at.y, int(cut)]
		)
	)


func _killed(v: int, serial: int, row: SignatureKill, _at: Vector2, _dir: Vector2) -> void:
	_need.on_killed(v, serial, row, _entry.session.tick())


func _landed(v: Fighter, w: StringName, _d: Vector2, _at: Vector2, _kind: StringName) -> void:
	_need.on_landed(v, w, _entry.session.tick())


func _offer(_ids: Array[StringName]) -> void:
	if _entry.waves.owed_index != 1:
		return
	_offered = _entry.session.tick()
	_last = _need.last_before(_offered)
	var data: Dictionary = {} if _last == null else _last.to_dict(_offered)
	data["serial"] = -1 if _last == null else _last.serial
	Log.info(
		"take",
		(
			"seed %d wave %d clear %d frame %d records %d last %s"
			% [
				_entry.run.seed,
				_entry.waves.pick_wave(),
				_offered,
				Engine.get_process_frames(),
				_need.records.size(),
				JSON.stringify(data)
			]
		)
	)


func _log_gun(now: int) -> void:
	var rig: CutRig = _entry.cast.rigs.rig_for(_entry.session.stage.arena.rivet.id)
	if rig == null:
		return
	var w: StringName = RivetFrames.weapon_of(rig)
	if RivetLean.push_m(rig) != Vector2.ZERO and now != _gun_tick:
		_gun_tick = now
		_shots[w] = _shots.get(w, 0) + 1
	if now / 300 != _gun_log:
		_gun_log = now / 300
		Log.info("take", "gun tick %d holds %s shots %s" % [now, w, JSON.stringify(_shots)])


func _process(_delta: float) -> void:
	if _entry.session == null:
		return
	var now: int = _entry.session.tick()
	_log_gun(now)
	if _need == null:
		return
	_need.sample(now)
	if _offered >= 0 and _entry.pick_view.visible:
		var data: Dictionary = {} if _last == null else _last.to_dict(now)
		for r: LastKillRec in _need.records:
			if r.tick == _offered:
				Log.info("take", "shown kill %d %s settle %d" % [r.serial, r.row, r.settle])
		Log.info(
			"take",
			(
				"cards %d frame %d elapsed %d last %s"
				% [now, Engine.get_process_frames(), now - _offered, JSON.stringify(data)]
			)
		)
		_offered = -1
		if _entry.waves.pick_wave() + 1 == _target_wave:
			_entry.pick_view.hold_ticks = _target_hold


## The bot's close-range attack maps to quick claw on the wheel. In a blade take, press
## primary for that intent when the bot itself has selected a blade and is in base form.
class BladePrimary:
	extends InputSource

	var entry: Entry
	var melee_bit: int
	var fire_bit: int
	var plasma: bool
	var gun: StringName
	var switch_mask: int
	var granted: bool = false

	func _init(game: Entry) -> void:
		entry = game
		melee_bit = game.session.actions.bit(&"melee")
		fire_bit = game.session.actions.bit(&"fire")
		gun = StringName(OS.get_environment("GTAI_TAKE_GUN"))
		plasma = OS.get_environment("GTAI_TAKE_PLASMA") == "1" or gun != &""
		gun = gun if gun != &"" else RivetSwipe.PLASMA
		if plasma:
			var switches: Array[StringName] = RivetCarry.SLOT_ACTIONS.duplicate()
			switches.append_array([&"weapon_next", &"weapon_prev"])
			for action: StringName in switches:
				switch_mask |= 1 << game.session.actions.bit(action)

	func sample(tick: int) -> TickInput:
		var command: TickInput = entry.pilot.sample(tick)
		var pilot: StagePilot = entry.session.pilot
		if plasma and tick >= 2:
			# Grant through the ordinary pickup path once the wheel is bound.
			if not granted:
				granted = entry.session.bonuses.apply({"kind": "weapon", "ref": gun})
			command.buttons &= ~switch_mask
		if (
			command.is_pressed(melee_bit)
			and pilot.ghosts.forms.to_id == GhostForms.BASE
			and pilot.wheel != null
			and (
				pilot.wheel.selected() in [&"katana", &"chainsaw"]
				or (plasma and pilot.wheel.selected() == gun)
			)
		):
			command.buttons = (command.buttons & ~(1 << melee_bit)) | (1 << fire_bit)
		return command
