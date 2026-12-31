extends "res://dev/gauntlet/gauntlet.gd"
## One street fight of the body_jumps count: the gauntlet's own scene and views, played by its test
## player, also without a window (nothing is drawn, but every rig and card is placed). The seed, the
## first wave and what he carries come from the count, not from the command line.

var seed_value: int = 1
var first_wave: int = 1
var loadout: String = ""
## n45 dead-stand: he holds the overkill-carry card from the start (its kills report no hit).
var carry: bool = false


func _invalid_arg(_args: ArenaArgs) -> String:
	return ""


func _open_street(args: ArenaArgs) -> GauntletSession:
	RunMemory.restore({})  # what a boss learned in the seed before
	run.seed = seed_value
	run.profile = &"average"
	pilot = _bot()
	args.values["--start-loadout"] = loadout
	return GauntletSession.open_street(Events, Data, run, pilot)


func _arrange(_args: ArenaArgs) -> void:
	var start: WaveCase = WaveCase.new()
	start.start_wave = first_wave
	start.skip_waves(session.stage, run)
	var squad: ArenaSquad = session.stage.arena.squad_ai
	if carry and squad.carry == null and not MoveCarry.grant(session.stage, 1):
		Log.warn("jumps", "no overkill carry")
	session.stage.arena.rivet.hp_floor = 1.0  # he stands to the end: every seed as many seconds


func _run_headless() -> void:
	_open_view(false)


func _process(_delta: float) -> void:
	pass
