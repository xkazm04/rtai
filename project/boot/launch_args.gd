extends Node
## User args after `--`. Boot warns about each misspelt flag returned by unknown().

const KNOWN_FLAGS: PackedStringArray = [
	"--seed",
	"--bikes",  # d9: the sim bike's share of traffic (overrides vehicle_handling traffic.bike_share)
	"--traffic-yields",  # d9: sim traffic brakes for Rivet on foot (CityVehicleWorld.yield_to_rivet)
	"--strip-prefetch",
	"--quest1-places",  # n18 districts: Dock 9's beat on the dock_9 place (StageDockPlace)
	"--crowd-readback",  # n9-perf F-19: async = texture_get_data_async (CrowdReadback; sync default)
	"--frame-cap",  # d9-perf L10/L12/L14: off = no caps (FrameCap, MinimizedCap); spin = no L14
	"--menu-idle",  # d9-perf L13: off = the title card redraws every frame (MenuIdle)
	"--replay",
	"--record",
	"--devtools",
	"--look",
	"--ink-sparks",  # n27 melee: electro stun sparks keep the ink rim (ShockJolt.ink_rim)
	"--reduced-motion",
	"--blood",
	"--kill-beat",
	"--gore",
	"--kill-feed",  # n31 melee 03: the gauntlet street feeds signature kills (GauntletSession)
	"--human-ranged",
	"--prologue-splits",
	"--human-flinch",
	"--robot-wrecks",
	"--rigs",
	# d7-calls: the old defaults of the owner's 2026-11-05 picks on the main-scene paths (quest 1)
	"--ghosts-free",
	"--rivet-form",
	"--rivet-visor",
	"--rivet-tan",
	"--gun-grey",
	# d7-held: the befores of the hold A/Bs (read straight from the OS args by RigOffClaw / RigGrip)
	"--torch-off-arm",
	"--gun-off-claw",
	# n7-ranged: --feel=off turns the shared hit feel's camera effects off (before clips)
	"--feel",
	"--react-snap",  # n7-ranged: =off drops a reaction family's hit snap (electro bolt's before)
	"--hit-class",  # n17 npc-react: =off, no hit-class cell on a living wound (the before)
	"--rig-order",  # n17 npc-react: =before, the cast rigs read the frame's sim before it ticks
	# n7-ranged: --shard-pop=<ticks> the homing shard victim's freeze before the pop (owner call)
	"--shard-pop",
	# n7-ranged: --end-cue=off drops the weapons rows' end_cue (the rocket and nuke blast sound)
	"--end-cue",
	# n7-ranged: --quest-guns=off keeps quest 1's evening gun path (the before of the table guns)
	"--quest-guns",
	"--gun-cadence",
	"--edge-marks",
	"--yard-floor",
	"--breather",
	"--sim-police",  # n18 police: quest 1's stage patrol cops replaced by the city's sim cops
	# n7-ranged: --flash-at=side prints the muzzle flash beside the aim line (the before of HeldMuzzle)
	"--flash-at",
	# n7-ranged: --throw-windup=off holds a ready molotov out at the aim (the before of RigThrow)
	"--throw-windup",
	# n7-ranged: --throw-sync=off starts the throw clip from 0 when the view sees it (the before)
	"--throw-sync",
	# n7-ranged: --wound-hold=off starts a light kill's stop on the hit tick (the before)
	"--wound-hold",
	# n7-ranged: --shot-trail=off draws no fading path behind a round that hit (the before)
	"--shot-trail",
	# n8-hud: --autostart presses quest 1's Start (debug builds; films the opening without a click)
	"--autostart",
	"--skip-prologue",
	# n7-melee: --quest-blade=off gives quest 1 no carried blade (the before); =<id> another one
	"--quest-blade",
	# n7-melee: --hit-cues=off gives melee and ghost hits no sound of their own (the before)
	"--hit-cues",
	# n9-handheld it8: --boss-cam-ease=off = BossCam's framing exactly (no CamFollow; the before)
	"--boss-cam-ease",
	# n7-melee: --tell-cues=off gives the ghost attacks' wind-ups and whiffs no sound (the before)
	"--tell-cues",
	# n7-melee: --whiff makes the ghost reel's Tonnage slam once onto empty road (dev film)
	"--whiff",
	# n7-melee: --pullback=off cocks every timed strike back at the night's depth (the before)
	"--pullback",
	# n7-melee: --strike-sync=off starts Rivet's view strike from 0 when it is seen (the before)
	"--strike-sync",
	# n7-melee: --saw-part=off parts the chainsaw's halves sideways, under Rivet (the before)
	"--saw-part",
	# n7-melee: --melee-dir=off leaves a melee kill the last round's line (the before)
	"--melee-dir",
	# n31 melee 02: hit on every drawn cutting tick, blade sector; default on, =off is the before
	"--melee-sweep",
	"--claw-graze",  # n33 fight 04g-b/e: the claw graze; on by default, =off
	"--baton-arc",  # n34 reach: the baton arc to the swipe crescent; on by default, =off
	"--kerf-ring",  # n34 chores C1: Kerf's lock frame widens round Rivet at claw range; =off
	"--plasma-wide",  # n32 melee 02b: the plasma sword draws and hits its full swing arc
	# n7-melee: --kerf-glide=off snaps the camera with each Kerf blink (the before)
	"--kerf-glide",
	"--kerf-cruise-wings",
	# view lab: the camera projection (data/tables/view.json; default top = the shipped view)
	"--view",
	# d8-weapons: --held-pitch=off: the top-down held weapon under a tilt; =squash: 55's squash
	"--held-pitch",
	# d8-weapons: --shot-lift=off draws rounds and hits on the ground under a tilt (the before)
	"--shot-lift",
	# n8-hud: --showcase=off keeps the shipped pickup parts under a tilt (the before)
	"--showcase",
	"--hud-weapon",  # n17 rivet-strike: off = the weapon on the top-right ammo ticket, no slot
	# n8-hud: --pickup-hover=off lays a floor gun's showcase drawing on its disc (no hover)
	"--pickup-hover",
	# n8-hud: --pickup-crate=on|off lays a floor gun's showcase drawing in an open crate (else hover)
	"--pickup-crate",
	# d9-rivet: --rivet-height=<m> sets Rivet's drawn standing height under a card view (Call 1)
	"--rivet-height",
	"--gun-recoil-draw",  # =off disables Rivet's drawn arm and gun recoil
	# d9-rivet: --rivet-walk=bob keeps the facing card with the built bob (Call 2's before);
	# n9-rivet: --rivet-walk=4 plays d9's 4-frame grid by the gait phase (the 8-frame walk's before);
	# --rivet-walk=walk8 keeps the walk at every speed (the drawn run's before)
	"--rivet-walk",
	# n9-rivet: --rivet-walk-armed=off keeps the equipped facing card while a weapon is out
	"--rivet-walk-armed",
	"--armed-run",  # n35 armedrun: =off a shot while moving latches the standing fire cell (before)
	# n10-world: --rivet-stride=off draws the walk on the aim's row, the legs always forward
	"--rivet-stride",
	# n9-rivet: --rivet-knock=off keeps the death sprawl while a car's knock lies him down
	"--rivet-knock",
	"--ghost-voice",  # n10-rivet: facing = a speaking ghost at his facing's own left (his head)
	# n9-rivet: --rivet-flame=cone brings back d9's flamer (the drawn flame on 3 octants only);
	# --rivet-flame=side fires the side cell on the diagonals too (no drawn diagonal flame);
	# --rivet-flame=all draws the fire cell at any aim (it9: the side flame under an up jet)
	"--rivet-flame",
	# n9-rivet: --rivet-reload=off keeps the at-rest cell through a reload (no drawn reload)
	"--rivet-reload",
	"--perf-hud",  # d9-perf: draws the frame-budget overlay (dev/perf/perf_hud.gd), read only
	"--delta-smooth",  # n9-perf: on = FrameDeltaSmoother under mailbox (World._smoothed, L16 arm)
	# d9-handheld: --device=<devices.json id> the handheld profile (window, frame cap, stretch)
	"--device",
	# d9-handheld: --save-cross=write|read,<dir>[,ticks,after,idle] (dev/save_cross.gd, E14)
	"--save-cross",
	"--enemy-brain",
	"--foe-mix",
	"--squad-overlay",
	"--ohm-bolt-delay",
	"--vault",  # lane move n19: force low-obstacle vaults on
	"--no-vault",  # lane move n19: force vaults off
	"--cover",  # lane move n19: force station cover on
	"--no-cover",  # lane move n19: force station cover off
	"--car-doors",  # lane move n19: take the timed walk to and from a car door
	"--ghost-look",  # n20-flight: override the per-form visual look
	"--dent-tether",  # n20-dent: choose the roof tether
	"--enemy",  # n22 foes: archetype for the single-enemy duel
	"--controls",
	"--wheel-start",
	"--bot-salt",  # n23-loop: resample the gauntlet test player's luck
	"--pick-filter",
	"--bot",
	"--result",
	"--prologue-stills",
	"--clip",
	"--yard-dressing",
	"--cop-step",
	"--cast-patrol-feet",
	"--cast-mulroney-trace",
	"--cast-warden-trace",
	"--electro-cells",  # n28 combat: the electro gun draws its arc/spark PNG cells (before)
	"--kill-card-fall",  # n30 combat: =grid, a killed card foe falls on the generic grid (before)
	"--foe-moves",  # n31 foes: =legacy, ranged foes keep one gait (before); split = fight/travel
	"--foe-fire",  # n31 foes: B is the default (owner, n31); =calm the old A, =hot B
	"--foe-cover",  # n32 foes: =sticky a token-less cop keeps its cover spot; =legacy re-picks
	"--foe-shooters",  # n32 foes: <share>[:<min>] squad shooter cap over the fire preset
	"--foe-gun-damage",  # n32 foes: <pistol>:<rifle> own-gun damage over the fire preset
	"--hit-shove",  # off restores the original living gun-hit reaction
	"--machine-jolt",  # n33 fight: robot card jolt on by default, =off uses the hit cell
	"--foe-sig",  # n33 foes: none|all|kind+kind per-kind signature (FoeSig)
	"--foe-ranged-panic",  # n33 idle probe: fraction of the squad morale retreat duration
	"--foe-press",  # n34 foes: =off gun reloads only when it may fire + 3 s ranged retreat (before)
	"--foe-wall",  # n34 foes: =off the n33 riot line (before), =hold FoeSigWallHold
	"--foe-flank",  # n34 foes: =off the SWAT street flank (before), =cover FoeSigPairCover
	"--block-weight",  # n34 react: =off draws every riot shield block at the fixed 0.3 m slide
	"--chain-bite",  # n34 react: =off keeps the chainsaw bite at the chest and the grind restart
	"--rifle-shove",  # n34 react: =off keeps the assault rifle round without a shove
	"--blast-ring",  # n34 react: =off keeps the rocket spike ring and shards at full size
	"--damage-types",  # n35 types: =off untyped hits, no resist (before); =on DamageResist
	"--bot-switch",  # n35 types T5: =on the gauntlet bot switches to its target counter weapon
	"--spark-body",  # n35 types2 Y1: =off the typed spark at the contact point (before)
	"--type-hint",  # n35 types2 Y3: =off no effectiveness pips on the weapon wheel / slot
	"--robot-deaths",  # n35 deaths: =off every robot powers down (death_robot), no type deaths
	"--robot-death-as",  # n35 deaths (dev probe): <type> forces every robot death to that type
	"--riot-tell",  # n35 coverage V1: =off hands the riot cop's swing to the cut parts (before)
	"--war-fatality",  # n36 routes R2: =off a blade kill on the war machine plays its type death
	"--hit-answer",
	"--light-floor",  # n36 soften: =off light rounds take plate x resist on robots (n35 before)
	"--ranged-tell",
	"--war-saw-pop",  # n36 routes2 W1: =off the chainsaw war machine fatality has no core pop
	"--war-overload",  # n36 routes2 W2: =off an electric kill on the war machine powers down
	"--hud-fx",  # n36 hudfx: =off no enemy bars, damage numbers or hit reaction (before)
	"--own-pieces",
]
var _values: Dictionary[String, String] = {}
var _unknown: Array[String] = []
## n9-handheld: a device row was picked (`--device=`, or a Steam Deck seen by itself).
var _device_on: bool = false


func _init() -> void:
	parse()
	# d9-handheld: selected here, before the main scene's initializers read it
	var want: String = value("--device") if has("--device") else _auto_device()
	_device_on = has("--device") or want != ""
	if _device_on:
		var profile: DeviceProfile = DeviceProfile.select(want)
		profile.fill_screen = not has("--device")  # picked by itself: the real device's screen


## n9/n10-handheld: with no `--device=`, a handheld picks its row (DeviceProfile.auto_pick). The
## screen is only asked once Steam or the firmware model names a handheld, so an ordinary desktop
## path stops here. Platform is the autoload before this one: its backend is already up.
static func _auto_device() -> String:
	if DisplayServer.get_name() == "headless":
		return ""
	var env: String = OS.get_environment("SteamDeck")
	var model: String = OS.get_model_name()
	var hw: PlatformBackend.Hardware = Platform.hardware()
	if (
		env == ""
		and hw == PlatformBackend.Hardware.DESKTOP
		and DeviceProfile.model_row(model) == ""
	):
		return ""
	var screen: Vector2i = DisplayServer.screen_get_size()
	var want: String = DeviceProfile.auto_pick(env, screen, model, hw)
	var row: String = want if want != "" else "desktop"
	Log.info(
		"device",
		(
			"SteamDeck=%s, hardware %d, model %s, a %s screen: the %s row"
			% [env, hw, model, screen, row]
		)
	)
	return want


## d9-handheld: the menu pad buttons (every run); a `--device=` profile sets the window and the
## frame cap before the main scene.
func _ready() -> void:
	@warning_ignore("return_value_discarded")
	PlayerActions.install_menu_pad()  # every run: a pad presses the cards' buttons (A) too
	if _device_on:
		var profile: DeviceProfile = DeviceProfile.shared()
		profile.apply(get_window())
		if profile.is_handheld():
			add_child(HandheldFocusPause.new())
			PlayerActions.shipped().install()  # the title card names the pad's buttons
		if profile.rumble > 0.0:
			add_child(HandheldRumble.new(profile.rumble))


## n9-perf: the ENGINE ran with `--fixed-fps` (each frame a fixed delta, not the wall clock).
func engine_fixed_fps() -> bool:
	return OS.get_cmdline_args().has("--fixed-fps")


func parse(args: PackedStringArray = OS.get_cmdline_user_args()) -> void:
	_values.clear()
	_unknown.clear()
	for arg: String in args:
		var flag: String = arg.get_slice("=", 0)
		if not KNOWN_FLAGS.has(flag):
			_unknown.append(arg)
			continue
		_values[flag] = arg.substr(flag.length() + 1) if arg.contains("=") else ""


func has(flag: String) -> bool:
	return _values.has(flag)


func value(flag: String) -> String:
	return _values.get(flag, "")


func unknown() -> PackedStringArray:
	return PackedStringArray(_unknown)
