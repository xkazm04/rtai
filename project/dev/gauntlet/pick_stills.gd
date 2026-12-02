extends Node
## wk 02 stills (windowed, dev): the pick screen before wave 5 with the boss banner
## (`--boss-intel`) and the spend bar (`--purse`, 45 scrap), and the workshop with the mid
## fixture ledger. Writes <out>/<name>_<w>x<h>.png and quits. The window size is the engine's
## --resolution. Usage: node tools/dev/run.mjs pick_stills --windowed -- --out=<abs dir>
## (add --position 0,1440 --resolution 1280x800 before the scene for the compact layout).

const KNOWN_FLAGS: PackedStringArray = ["--out"]
const NEEDS_WINDOW: bool = true
const HAND: Array[StringName] = [&"weapon_chainsaw", &"stat_damage_10", &"weapon_pistol"]
const MID: String = "res://../tools/gauntlet/fixtures/progress/mid.json"

var _out: String = ""


func _ready() -> void:
	_out = ArenaArgs.parse(OS.get_cmdline_user_args()).text("--out")
	if _out.is_empty():
		get_tree().quit(2)
		return
	@warning_ignore("return_value_discarded")
	DirAccess.make_dir_recursive_absolute(_out)
	await _pick()
	await _workshop()
	get_tree().quit(0)


func _pick() -> void:
	PickBossIntel.mode = &"on"
	RunPurse.mode = &"on"
	DamageResist.mode = &"on"
	var run: GauntletRun = GauntletRun.new()
	run.seed = 7
	var session: GauntletSession = GauntletSession.open_street(
		Events, Data, run, GauntletPilot.new()
	)
	var waves: GauntletWaves = GauntletWaves.attach(session, run, GauntletPilot.new(), 0)
	waves.manual_picks = true
	run.wave = 4
	waves.set(&"_pick_wave", 4)  # the caption reads "Wave 4 cleared", as after the clear
	run.purse.add(45, &"still")
	var layer: CanvasLayer = CanvasLayer.new()
	add_child(layer)
	var view: GauntletPickView = GauntletPickView.new()
	view.waves = waves
	layer.add_child(view)
	waves.pending = HAND.duplicate()
	view._present(waves.pending)
	view.show()
	await _shot("pick_boss_intel_purse")
	layer.queue_free()
	session.close()


func _workshop() -> void:
	var panel: Control = (
		(load("res://dev/gauntlet/workshop_panel.tscn") as PackedScene).instantiate()
	)
	add_child(panel)
	var data: Variant = JSON.parse_string(
		FileAccess.get_file_as_string(ProjectSettings.globalize_path(MID))
	)
	var dict: Dictionary = data if data is Dictionary else {}
	var book: ProgressLedger = ProgressLedger.shipped().from_dict(dict)
	book.salvage = 120
	panel.set(&"book", book)
	panel.call(&"refresh")
	await _shot("workshop_mid")
	panel.queue_free()


func _shot(name: String) -> void:
	for i: int in 6:
		await get_tree().process_frame
	var img: Image = get_viewport().get_texture().get_image()
	var size: Vector2i = img.get_size()
	var path: String = _out.path_join("%s_%dx%d.png" % [name, size.x, size.y])
	Log.info(
		"stills", "%s -> %s" % [name, path] if img.save_png(path) == OK else "cannot save %s" % path
	)
