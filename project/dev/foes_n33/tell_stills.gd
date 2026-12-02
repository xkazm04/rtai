extends SceneTree
## n33 foes b17: does every big attack show a readable pose at 32 px/m? Per kind the real squad AI
## runs one attack against a pinned Rivet SE of the foe; the view is photographed on a plain matte
## at the tick before the tell (idle), mid-tell and the tick the tell ends (strike), at 32 and 64
## px/m. Writes tells_<ppm>.png (rows = kinds in KINDS order, columns idle | mid | strike) and
## tells.json (gtai.foe-tells/1).
## node tools/dev/run.mjs tell_stills --windowed --out=<abs dir> [--pitch=55] [--foe-sig=<kinds>]

const KNOWN_FLAGS: PackedStringArray = ["--out", "--pitch", "--foe-sig", "--ranged-tell"]
## label, archetype, Rivet distance in metres (melee: inside the weapon reach).
const KINDS: Array = [
	["riot_baton", &"riot_cop", 1.2],
	["thug_claw", &"robot_thug", 1.5],
	["rocket_trooper", &"rocket_trooper", 8.0],
	["robot_gunner", &"robot_gunner", 7.0],
	["shield_lunge", &"shield_robot", 1.8],
	["turret", &"sentry_turret", 8.0],
	["war_stomp", &"war_machine", 2.5],
	["war_cannon", &"war_machine", 10.0],
	["patrol_pistol", &"patrol_cop", 9.0],
	["swat_rifle", &"swat", 12.0],
	["contractor_rifle", &"contractor", 9.5],
	["mulroney_shotgun", &"sergeant_mulroney", 7.0],
	["warden_pole", &"appliance_warden", 1.5],
	# wk 05 GA-19: 04 AI-02's close strikes (run with --foe-close=answer --strike-cards=on|off).
	["patrol_close", &"patrol_cop", 2.5],
	["swat_close", &"swat", 2.5],
	["contractor_close", &"contractor", 2.5],
]


func _initialize() -> void:
	var args: ArenaArgs = ArenaArgs.parse()
	var out: String = args.text("--out")
	if not out.is_absolute_path():
		printerr("tell_stills needs --out=<absolute dir>")
		quit(2)
		return
	var src: GDScript = load("res://dev/foes_n33/tell_studio.gd")
	if src == null or not src.can_instantiate():
		quit(1)
		return
	var rig: Node = src.new()
	rig.set("kinds", KINDS)
	rig.set("out", out)
	rig.set("pitch", 55 if args.text("--pitch").is_empty() else args.text("--pitch").to_int())
	rig.set("sig", args.text("--foe-sig"))
	root.add_child(rig)
