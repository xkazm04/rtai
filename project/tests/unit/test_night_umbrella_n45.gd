extends GutTest
## Run 45 in NightUmbrella: the mends the owner shipped (rows of kind arm) are on in a launch that
## names no night, off under any named one; the other lanes wait for --n45=on.

const SHIPPED_N45: Array[String] = [
	"armed-body",
	"bar-clear",
	"blade-swing",
	"block-men",
	"body-jumps",
	"boss-beat",
	"bystander-steps",
	"car-loose",
	"cars-brake",
	"chase-bites",
	"chase-clean",
	"city-spell",
	"cop-low",
	"crowd-upright",
	"cruiser-loose",
	"cult-walk",
	"dead-linger",
	"foot-hunt",
	"free-spot",
	"guard-poses",
	"guard-room",
	"gunner-tell",
	"guns-all",
	"his-car",
	"hit-felt",
	"in-picture",
	"kings-men",
	"kronk-scrap",
	"kronk-seen",
	"kronk-sweep",
	"krump-call",
	"krump-look",
	"no-boards",
	"one-more-touch",
	"painted-neck",
	"riot-mill",
	"road-ahead",
	"roam-health",
	"roll-fire",
	"rounds-seen",
	"same-size",
	"servo-look",
	"servo-slam",
	"shell-shadow",
	"shield-true",
	"shoot-standing",
	"small-faults",
	"sound-gaps",
	"stall-roof",
	"stop-turn",
	"street-wrecks",
	"stumble",
	"swing-back",
	"they-come",
	"told-down",
	"torque-pin",
	"torque-walk",
	"torque-walls",
	"traffic",
	"walk-in",
	"wanted-sign",
	"war-stomp",
	"whole-body"
]


func test_the_shipped_mends_are_on_only_where_no_older_night_is_named() -> void:
	var prior: bool = NightUmbrella.comparison
	NightUmbrella.comparison = false
	var play: PackedStringArray = NightUmbrella.expand(PackedStringArray(["--walk-in-n45=off"]))
	var named: Array[PackedStringArray] = []
	for night: String in ["--n45=off", "--n44=on", "--n44=off", "--n43=on", "--n42=on", "--n40=on"]:
		named.append(NightUmbrella.expand(PackedStringArray([night])))
	NightUmbrella.comparison = true
	named.append(NightUmbrella.expand(PackedStringArray([])))
	NightUmbrella.comparison = prior
	var lanes: Array = Array(play).filter(func(a: String) -> bool: return a.contains("-n45="))
	assert_eq(lanes.size(), SHIPPED_N45.size(), "no other lane of the run is named")
	assert_has(play, "--walk-in-n45=off")
	for id: String in SHIPPED_N45:
		if id != "walk-in":
			assert_has(play, "--%s-n45=on" % id)
		for args: PackedStringArray in named:
			assert_has(args, "--%s-n45=off" % id, args[0] if args.size() > 0 else "")
	assert_eq(NightUmbrella.expand(play), play)


func test_a_launch_reads_the_mends_and_records_them() -> void:
	var saved: PackedStringArray = TestStateGuard.launch_args()
	var prior: bool = NightUmbrella.comparison
	NightUmbrella.comparison = false
	LaunchArgs.parse([])
	for id: String in SHIPPED_N45:
		assert_true(LaunchArgs.on("--%s-n45" % id), id)
	assert_false(LaunchArgs.on("--king-behind-n45"))
	assert_false(LaunchArgs.on("--shell-grit-n45"))
	for flag: String in ["--street-wrecks-n45=on", "--torque-walls-n45=on", "--walk-in-n45=on"]:
		assert_has(ReplayLog.launch_flags(), flag)
	for night: String in ["--n45=off", "--n44=on"]:
		LaunchArgs.parse([night])
		assert_true(LaunchArgs.on("--solid-n44"), night)
		assert_false(LaunchArgs.on("--walk-in-n45"), night)
	NightUmbrella.comparison = prior
	LaunchArgs.parse(saved)


func test_n45_on_adds_the_other_lanes_and_builds_on_n44() -> void:
	var out: PackedStringArray = NightUmbrella.expand(
		PackedStringArray(["--n45=on", "--traffic-n45=off"])
	)
	for want: String in ["--n44=on", "--n43=on", "--king-behind-n45=on", "--traffic-n45=off"]:
		assert_has(out, want)
	assert_has(out, "--walk-in-n45=on")
	assert_has(out, "--slide-n44=off")
	assert_has(out, "--shell-grit-n45=off", "held: no area shown before a blow")
	assert_has(out, "--painted-neck-n45=on")
	assert_eq(NightUmbrella.expand(out), out)
