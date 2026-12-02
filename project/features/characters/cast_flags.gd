class_name CastFlags
extends RefCounted
## d7-calls (2026-11-05): the owner's Rivet picks are the defaults (cast-1 size 0.89, cast-8 plain
## head, cast-9 light tan); these launch flags bring back the old defaults for an A/B in the exe
## (the arena, the city block and quest 1 under --rigs; quest 1's sprite Rivet is a capture):
## --rivet-form=<RivetPlan form id> (wide = the 1.2x n5-cast size), --rivet-visor (the ink visor
## slot), --rivet-tan=<0..1> (1 = the full tan), --gun-grey (look-8: held guns in the old grey
## print, not the tan inks); d9: --rivet-height=<m> (his height before PlayerScale.k; n9 builds
## 1.65, p55 in proportion); n9: --rivet-flame=cone (d9's flamer), =side (no diagonal cells),
## =all (the fire cell at any aim),
## --rivet-walk=4 (d9's 4-frame walk by the gait phase), --rivet-reload=off (no drawn reload),
## n13: --rivet-windup=off (no drawn wind-up cell); n15: --ghost-soul-line=off (no teal outline).
## Read once, before the first plan or material.

const WINDUP_FLAGS: PackedStringArray = [
	"--rivet-windup=off",
	"--rivet-left-strike=off",
	"--rivet-blade-left=off",
	"--rivet-strike-hold=off"
]

## n17 rivet-strike's befores, routed to _walk.
const N17_RIVET: PackedStringArray = [
	"--rivet-lean",
	"--rivet-cell-feet",
	"--rivet-fire-turn",
	"--rivet-noflash",
	"--rivet-thrust",
	"--rivet-kick",
	"--rivet-thrust-recover",
	"--rivet-gun-diag"
]

## The gun and drawn-figure befores, routed to _gun.
const GUN_FLAGS: PackedStringArray = [
	"--rivet-knock", "--rivet-reload", "--gun-recoil-draw", "--armed-run"
]

static var _read: bool = false


static func apply(args: PackedStringArray = OS.get_cmdline_user_args()) -> void:
	if _read:
		return
	_read = true
	for arg: String in args:
		if arg.begins_with("--rivet-form="):
			RivetPlan.form = StringName(arg.substr(13))
		elif arg == "--rivet-visor":
			PartMaterials.head_lod_fill = PartMaterials.HEAD_VISOR_FILL
		elif arg.begins_with("--rivet-tan="):
			PartMaterials.core_tan = clampf(arg.substr(12).to_float(), 0.0, 1.0)
		elif arg == "--gun-grey":
			PartMaterials.gun_tan = 0.0
		elif arg.begins_with("--rivet-height="):
			var m: float = clampf(arg.substr(15).to_float(), 0.8, 2.5)
			RivetFrames.height_k = m / RivetFrames.HEIGHT_M
		elif arg == "--rivet-flame=cone":
			RivetStrips.cone = RivetStrips.CONE_D9.duplicate()
		elif arg == "--rivet-flame=side":
			RivetStrips.diag = false
		elif arg == "--rivet-flame=all":
			RivetStrips.flame_all = true
		elif (
			arg.begins_with("--rivet-walk")
			or arg.begins_with("--rivet-swipe")
			or arg.begins_with("--rivet-stride")
			or arg.begins_with("--rivet-bob")
			or arg.get_slice("=", 0) in N17_RIVET
		):
			_walk(arg)
		elif arg.get_slice("=", 0) in GUN_FLAGS:
			_gun(arg)
		elif arg in WINDUP_FLAGS:
			_windup(arg)
		elif arg.begins_with("--ghost-"):
			_ghost(arg)
	_art(args)


## wk 05 GA-10: the art_variants.json rows picked by default or --art-<id>=on|off, taken over the
## shipped sheets before any card loads; GA-19: --strike-cards=on (the patrol and SWAT strikes).
static func _art(args: PackedStringArray) -> void:
	RiotAttackCard.strikes = args.has("--strike-cards=on")
	var rows: Array[Dictionary] = ArtVariants.load_rows()
	if not rows.is_empty():
		@warning_ignore("return_value_discarded")
		ArtVariants.apply(rows, ArtVariants.picks(rows, args))


## n34 recoil R1: --gun-recoil-draw=on the drawn arm/gun recoil; n35 armedrun: --armed-run=off a
## shot while he moves latches the standing fire cell (the before).
static func _gun(arg: String) -> void:
	if arg == "--rivet-knock=off":
		RivetKnock.enabled = false
	elif arg == "--rivet-reload=off":
		RivetReload.enabled = false
	elif arg.begins_with("--gun-recoil-draw="):
		RivetRecoilDraw.enabled = arg == "--gun-recoil-draw=on"
	elif arg.begins_with("--armed-run="):
		RivetArmedRun.enabled = arg != "--armed-run=off"


## n10: --ghost-voice=facing (the voice at his facing's own left, on his head); n15:
## --ghost-soul-line=off (the drawn ghosts without the teal line), --ghost-lunge=off.
static func _ghost(arg: String) -> void:
	if arg == "--ghost-voice=facing":
		GhostApparition.clear_figure = false
	elif arg == "--ghost-soul-line=off":
		GhostSoulLine.enabled = false
	elif arg == "--ghost-lunge=off":  # n15: the drawn ghosts strike upright (before)
		GhostLunge.enabled = false
	elif arg == "--ghost-ohm-hand=sim":  # n15: Ohm's bolt from the rig's electrodes (before)
		GhostHand.enabled = false


## The befores: n13 --rivet-windup=off (the strike cell through the wind-up), n15 -left-strike=off
## (the left facing + game smear), n15 --rivet-blade-left=off (the blades' mirror, turned left).
static func _windup(arg: String) -> void:
	if arg == "--rivet-windup=off":
		RivetWindup.enabled = false
	elif arg == "--rivet-blade-left=off":
		RivetWindup.blade_left = false
	elif arg == "--rivet-strike-hold=off":  # n16: a blade's clip ends with its recovery
		RivetWindup.hold = false
	else:
		RivetWindup.left_strike = false


## --rivet-walk=<mode>; n11: --rivet-swipe=off (one drawn strike cell), --rivet-bob=drawn (no damp);
## n17: --rivet-lean=off, --rivet-cell-feet=off, --rivet-fire-turn=keep, --rivet-noflash=off.
static func _walk(arg: String) -> void:
	match arg:
		"--rivet-walk=bob":
			RivetWalk.enabled = false
		"--rivet-walk=4":
			RivetWalk.frames = 4
		"--rivet-walk=walk8":
			RivetWalk.run = false
		"--rivet-walk-armed=off":
			RivetWalk.armed = false
		"--rivet-stride=off":
			RivetStride.enabled = false
		"--rivet-swipe=off":
			RivetSwipe.enabled = false
		"--rivet-bob=drawn":
			RivetBob.enabled = false
		"--rivet-lean=off":  # n17 rivet-strike: the weapon strikes upright (before)
			RivetLean.enabled = false
		"--rivet-cell-feet=off":  # n17 rivet-strike: every cell on the strip's pad (before)
			RivetCellFeet.enabled = false
		"--rivet-fire-turn=keep":  # n17 rivet-strike: the fire latch survives a turn (before)
			RivetFireTurn.enabled = false
		"--rivet-noflash=off":  # n17 rivet-strike: the fire cell's painted flash held (before)
			RivetNoFlash.enabled = false
		"--rivet-thrust=off":  # n17 rivet-strike: the lunge on the wind-up/strike cells (before)
			RivetThrust.enabled = false
		"--rivet-kick=off":  # n17 rivet-strike: no recoil kick on the drawn figure (before)
			RivetLean.kick = false
		"--rivet-thrust-recover=off":  # n17 rivet-strike: the slash cell after a thrust (before)
			RivetThrust.recover = false
		"--rivet-gun-diag=off":  # n17 rivet-strike: the side fire cell on the diagonals (before)
			RivetGunDiag.enabled = false
		_:
			pass
