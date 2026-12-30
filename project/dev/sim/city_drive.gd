extends Node
## w07 VC-18 "City drive" (dev, the test-mode menu's fourth mode): free roam with Rivet beside a
## parked sedan. Reads the menu's ArenaArgs handoff (TestModeLaunch.attach, so Esc returns to the
## menu): --drive-start (default toner_room) and --car-cam, set as static overrides because menu
## flags never reach LaunchArgs, then adds the free-roam World. Free roam has no guns: it judges
## feel, not combat. The menu row itself is area 06's (TestModeLaunch.CITY, MODES, en.po).

const KNOWN_FLAGS: PackedStringArray = ["--seed", "--drive-look"]
const WORLD: String = "res://boot/main.tscn"


func _ready() -> void:
	var args: ArenaArgs = TestModeLaunch.attach(self)
	DriveStart.place_override = args.text("--drive-start", "toner_room")
	CarCamera.mode_override = args.text("--car-cam", "")
	var main: PackedScene = load(WORLD)
	var boot: Node = main.instantiate()
	add_child(boot)
	var look: PackedStringArray = args.text("--drive-look", "").split(",")
	if look.size() == 2:  # filming: the picture stands there, the game stays round Rivet
		FarLook.mount(
			boot.get_node("World") as World, Vector2(look[0].to_float(), look[1].to_float())
		)


func _exit_tree() -> void:
	DriveStart.place_override = ""
	CarCamera.mode_override = ""
