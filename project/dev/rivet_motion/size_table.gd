extends Node
## n45 same-size (dev): how large the game draws Rivet. For both cameras, the switch off and on,
## every weapon a fight hands out, eight facings, standing, walking, running and striking (a gun:
## firing) it writes the sheet, the cell and the transform his card has to <file>;
## tools/art/rivet_size_sheet.py measures his helmet and his height in them and lays them side by
## side. No window. node tools/dev/run.mjs res://dev/rivet_motion/size_table.tscn --table=<file>

const KNOWN_FLAGS: PackedStringArray = ["--table"]
const VIEWS: Dictionary[String, String] = {"p70": "tilt70", "p55": "tilt"}
const PACE: Dictionary[String, float] = {"stand": 0.0, "walk": 1.6, "run": 6.0, "strike": 0.0}
const FLAG: String = "--same-size-n45="
const GUNS: Array[StringName] = [
	&"",
	&"pistol",
	&"gloria",
	&"machine_pistol",
	&"assault-rifle",
	&"hand_cannon",
	&"plasma_rifle",
	&"gatling",
	&"flamethrower",
	&"rocket_launcher",
	&"electro_baton",
	&"plasma_sword",
	&"katana",
	&"chainsaw",
]
const BLADES: Array[StringName] = [&"", &"electro_baton", &"plasma_sword", &"katana", &"chainsaw"]

var _rows: Array[Dictionary] = []


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	var path: String = ArenaArgs.parse().text("--table")
	for arm: String in ["off", "on"]:
		var line: PackedStringArray = [FLAG + arm, RivetGlide.FLAG + "=" + arm]
		LaunchArgs.parse(OS.get_cmdline_user_args() + line)
		for art: String in VIEWS:
			ViewMode.select(VIEWS[art])
			for gun: StringName in GUNS:
				for act: String in PACE:
					for o: int in 8:
						_note(arm, art, gun, act, o)
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	var ok: bool = file != null and file.store_string(JSON.stringify(_rows))
	Log.info("size_table", "%d drawings, %s" % [_rows.size(), "written" if ok else "not written"])
	get_tree().quit(0 if ok else 1)


func _note(arm: String, art: String, gun: StringName, act: String, o: int) -> void:
	var rig: CutRig = _rig(gun, o, PACE[act])
	if act == "strike":
		_strike(rig, gun)
	RivetFrames.step(rig)
	var card: Sprite2D = rig.head_card
	var neck: Vector2 = RivetPress._cell(card)
	(
		_rows
		. append(
			{
				"arm": arm,
				"art": art,
				"gun": String(gun) if gun != &"" else "bare",
				"act": act,
				"oct": o,
				"sheet": card.texture.resource_path,
				"cols": card.hframes,
				"rows": card.vframes,
				"frame": card.frame,
				"flip": card.flip_h,
				"scale": [card.global_scale.x, card.global_scale.y],
				"offset": [card.offset.x, card.offset.y],
				"press": neck.x,
				"neck": neck.y,
			}
		)
	)
	rig.free()


func _rig(gun: StringName, o: int, mps: float) -> CutRig:
	var rig: CutRig = CutRig.new()
	add_child(rig)
	rig.plan = RivetPlan.build()
	for part: StringName in [&"head", &"body"]:
		var node: Node2D = Node2D.new()
		rig.add_child(node)
		rig.set(part, node)
	var card: Sprite2D = Sprite2D.new()
	card.centered = false
	rig.head.add_child(card)
	rig.head_card = card
	rig.face_to = o * PI * 0.25
	rig.gun_out = gun != &""
	rig.set_meta(RivetFrames.WEAPON, gun)
	rig.speed_now = mps * CharacterRigs.PX_PER_M
	rig.vel_in = Vector2.from_angle(rig.face_to) * rig.speed_now
	rig.t_alive = 1.0
	rig.aiming = true
	rig.aim_at = rig.global_position + Vector2.from_angle(rig.face_to) * 200.0
	return rig


func _strike(rig: CutRig, gun: StringName) -> void:
	if gun not in BLADES:
		rig.set_meta(RivetFrames.FIRE, true)
		return
	RivetFrames.step(rig)  # he stands before he strikes
	rig.clips.strike(rig, 0.05, 0.1, 0.2, BodyPlan.L)
	rig.clips.strike_t = 0.1
