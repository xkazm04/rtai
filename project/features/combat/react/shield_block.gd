class_name ShieldBlock
extends RefCounted
## n34 react 03v-b: a riot shield takes a blow in proportion to what threw it. The shield family
## slid the bearer one fixed 0.3 m for every weapon; the table's block_k scales its drawn travel
## (and, softened, its length) by the weapon: a pistol keeps 0.3 m, a shotgun about 0.66 m, a
## rocket about 0.96 m. View only. `--block-weight=off` = the fixed slide (the before).

## How much of the weight lengthens the family: 0.4 s at k 1, 0.46 s at k 3.2 (the recoil
## travels farther, not slower).
const LENGTH_PER_K: float = 0.05
const LENGTH_MAX: float = 1.2
const LENGTH_MIN: float = 0.95

static var on: bool:
	get:
		return LaunchArgs.value("--block-weight") != "off"


## The drawn slide of a shield family just started on `r`, in metres (what the player sees).
static func slide_m(r: HumanReact) -> float:
	return r.travel / HumanReact.PX_M


## Weighs the shield family just started on `r` by `weapon`'s block_k.
static func weigh(r: HumanReact, table: ReactTable, weapon: StringName) -> void:
	if not on or r.kind != &"shield":
		return
	var k: float = table.block_k(weapon)
	r.travel *= k
	r.length *= clampf(1.0 + LENGTH_PER_K * (k - 1.0), LENGTH_MIN, LENGTH_MAX)


## A blocked melee swing reaches the view as MeleeLethal.BLOCK (the weapon is not carried):
## the blade Rivet holds names it. The bare claw holds none and takes the block row's weight.
static func weapon_for(weapon: StringName, rigs: CharacterRigs, arena: CombatArena) -> StringName:
	if weapon != MeleeLethal.BLOCK or rigs == null:
		return weapon
	var rig: CutRig = rigs.rig_for(arena.rivet.id)
	var held: StringName = RivetFrames.weapon_of(rig) if rig != null else &""
	return held if held != &"" else weapon
