extends "res://dev/play_watch/same_fight.gd"
## One of StopCount's fights: a bot's gauntlet with the street's whole view, also without a window.

signal over(tick: int, state: String)

var case_seed: int = 1
var case_gun: String = ""
var log_path: String = ""
var max_ticks: int = 3000
var _told: bool = false


func _invalid_arg(args: ArenaArgs) -> String:
	args.values["--seed"] = str(case_seed)
	args.values["--bot"] = "average"
	args.values["--waves"] = "4"
	if not case_gun.is_empty():
		args.values["--start-loadout"] = case_gun
	return ""


func _run_headless() -> void:
	_open_view(false)


func _open_view(film: bool) -> void:
	super._open_view(film)
	StopLog.attach(self, session.stage, cast, log_path)


func _process(_delta: float) -> void:
	if _told or session == null or (not waves.done and session.tick() < max_ticks):
		return
	_told = true
	over.emit(session.tick(), str(session.world.loop().state_hash()))
