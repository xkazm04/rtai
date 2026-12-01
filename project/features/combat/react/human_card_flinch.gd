class_name HumanCardFlinch
extends RefCounted
## A surviving shooter breaks aim, catches himself on the old hit drawing, then releases.
## The contact clock travels with the fighter when the view changes rig LOD.

const BRACE: String = "cop_riot_block_hit.png"
const BRACE_TICKS: int = 18
const LIGHT_TICKS: int = 15
const HEAVY_TICKS: int = 23
const RECOVER_TICKS: int = 6
const SHOOTERS: Dictionary[StringName, String] = {
	&"contractor": "contractor_flinch_hit.png",
	&"rocket_trooper": "rocket_trooper_flinch_hit.png",
}

var strip: String
var direction: Vector2
var contact: int
var hold: int


static func enabled() -> bool:
	return LaunchArgs.value("--human-flinch") != "off"


static func brace_path(art: String) -> String:
	return ("p55" if art == "p55" else "p70").path_join(BRACE)


static func cop_sheet(rig: CutRig) -> bool:
	return (
		enabled()
		and rig.plan != null
		and rig.plan.art_dir == "cop"
		and CastCardPose.of(rig) == null
	)


static func prologue(kind: StringName) -> bool:
	return kind in [&"sergeant_mulroney", &"appliance_warden"] and RobotHitAnswer.enabled()


static func admits(kind: StringName, weapon: StringName) -> bool:
	if weapon in [&"burn", &"flamethrower"]:
		return false
	if prologue(kind):
		return weapon not in [&"hand_cannon", &"rocket_launcher"]
	return enabled() and SHOOTERS.has(kind)


func start(kind: StringName, tick: int, blow: Vector2, heavy: bool) -> void:
	strip = SHOOTERS.get(kind, "")
	contact = tick
	direction = blow
	hold = HEAVY_TICKS if heavy else LIGHT_TICKS


func frame(tick: int, recovery: String) -> String:
	var age: int = tick - contact
	if age < 0 or age >= hold + RECOVER_TICKS:
		return ""
	return (
		recovery.get_base_dir().path_join(strip)
		if age < hold and not strip.is_empty()
		else recovery
	)
