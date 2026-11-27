extends SceneTree
## n32 foes b6: the riot cop's drawn strike (the cop rig's STRIKE clip as ArenaSquadLooks feeds it:
## windup = the tell, 4 active, 12 recovery, right arm), facing +x. Per tick of the clip: the
## striking hand's centre and far edge as an angle off the facing from the body centre.
## node tools/dev/run.mjs foe_strike_pose --out=<absolute.json>

const KNOWN_FLAGS: PackedStringArray = ["--out"]


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args: ArenaArgs = ArenaArgs.parse()
	var path: String = args.text("--out")
	if not path.is_absolute_path():
		printerr("foe_strike_pose needs --out=<absolute.json>")
		quit(2)
		return
	var pose: Object = (load("res://dev/foes_n32/foe_strike_pose_rig.gd") as GDScript).new()
	var host: Node2D = Node2D.new()
	root.add_child(host)
	var rows: Array = pose.call("sample", host)
	var windup: int = pose.get("windup")
	var out: Dictionary = {"schema": "gtai.foe-strike-pose/1", "windup_ticks": windup, "rows": rows}
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file == null or not file.store_string(JSON.stringify(out, "  ", true) + "\n"):
		quit(1)
		return
	file.close()
	quit(0)
