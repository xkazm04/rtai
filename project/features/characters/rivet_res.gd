class_name RivetRes
extends RefCounted
## n11 it14: Rivet's one-row strips cut at RivetWalk.RES x the 110 px figure ("<art>/<file>", one
## weapon per commit; tools/art/rivet_frames.json carries each one's fig_h 165). Their cell-px
## tables (foot pad, rivet_muzzle.json points, smear tip) stay in 110 space, read through of().

const X15: PackedStringArray = [
	"p70/rivet_frames.png",
	"p55/rivet_frames.png",
	"p70/stand/rivet_frames.png",  # n44: the repainted stand, in the shipped cells
	"p55/stand/rivet_frames.png",
	"p70/rivet_guard.png",
	"p55/rivet_guard.png",
	"p70/rivet_beat.png",  # n39: packed at the guard sheet's figure scale (tools/art/rivet_beat.py)
	"p55/rivet_beat.png",
	"p70/rivet_eq_assault_rifle.png",
	"p70/rivet_eq_assault_rifle_diag.png",
	"p70/rivet_eq_assault_rifle_left.png",
	"p70/rivet_eq_pistol.png",
	"p70/rivet_eq_pistol_left.png",
	"p70/rivet_eq_pistol_diag.png",  # n17: drawn on the pistol strip's cells (it458)
	"p70/rivet_eq_plasma_rifle.png",
	"p70/rivet_eq_plasma_rifle_left.png",
	"p70/rivet_eq_plasma_rifle_left_fire.png",
	"p70/rivet_eq_plasma_rifle_diag.png",  # n17: drawn on the strip's cells (it458/it463)
	"p70/rivet_eq_katana.png",
	"p70/rivet_eq_chainsaw.png",
	"p70/rivet_eq_chainsaw_windup.png",  # n14: the asset lane drew its cells at the x1.5 strip's scale
	"p70/rivet_eq_machine_pistol.png",  # n15 hero
	"p70/rivet_eq_machine_pistol_diag.png",  # n17: drawn on the strip's cells (it458)
	"p70/rivet_eq_machine_pistol_left.png",
	"p70/rivet_eq_electro_gun.png",
	"p70/rivet_eq_electro_gun_diag.png",  # n17: drawn on the strip's cells (it458/it463)
	"p70/rivet_eq_electro_gun_left.png",
	"p70/rivet_eq_hand_cannon.png",
	"p70/rivet_eq_hand_cannon_diag.png",  # n17: drawn on the strip's cells (it458/it463)
	"p70/rivet_eq_hand_cannon_left.png",
	"p70/rivet_eq_ray_gun.png",
	"p70/rivet_eq_ray_gun_left.png",
	"p70/rivet_eq_ray_gun_diag.png",
	"p70/rivet_reload_ray_gun.png",
	"p70/rivet_reload_ray_gun_left.png",
	"p70/rivet_eq_homing_shard.png",
	"p70/rivet_eq_homing_shard_left.png",
	"p70/rivet_eq_homing_shard_diag.png",
	"p70/rivet_reload_homing_shard.png",
	"p70/rivet_reload_homing_shard_left.png",
	"p70/rivet_eq_molotov.png",
	"p70/rivet_eq_molotov_left.png",
	"p70/rivet_eq_gatling.png",
	"p70/rivet_eq_gatling_left_fire.png",
	"p70/rivet_eq_gatling_left.png",
	"p70/rivet_eq_gatling_diag.png",  # n17: drawn on the strip's cells (it458/it463)
	"p70/rivet_eq_flamethrower.png",
	"p70/rivet_eq_flamethrower_left_fire.png",
	"p70/rivet_eq_flamethrower_left.png",
	"p70/rivet_eq_gloria.png",
	"p70/rivet_eq_gloria_left.png",
	"p70/rivet_eq_gloria_diag.png",  # n17: drawn on the strip's cells (it458/it463)
	"p70/rivet_eq_mini_nuke.png",
	"p70/rivet_eq_mini_nuke_left_fire.png",
	"p70/rivet_eq_mini_nuke_left.png",
	"p70/rivet_eq_mini_nuke_diag.png",
	"p70/rivet_eq_rocket_launcher.png",
	"p70/rivet_eq_rocket_launcher_left_fire.png",
	"p70/rivet_eq_rocket_launcher_left.png",
	"p70/rivet_eq_rocket_launcher_diag.png",  # n17: drawn on the strip's cells (it458/it463)
	"p55/rivet_eq_assault_rifle.png",
	"p55/rivet_eq_assault_rifle_left.png",
	"p55/rivet_eq_assault_rifle_diag.png",
	"p55/rivet_eq_pistol.png",
	"p55/rivet_eq_pistol_diag.png",  # n17: drawn on the strip's cells (it458/it462)
	"p55/rivet_eq_pistol_left.png",
	"p55/rivet_eq_machine_pistol.png",
	"p55/rivet_eq_machine_pistol_diag.png",  # n17: drawn on the strip's cells (it458/it462)
	"p55/rivet_eq_machine_pistol_left.png",
	"p55/rivet_eq_electro_gun.png",
	"p55/rivet_eq_electro_gun_diag.png",  # n17: drawn on the strip's cells (it458/it462)
	"p55/rivet_eq_electro_gun_left.png",
	"p55/rivet_eq_hand_cannon.png",
	"p55/rivet_eq_hand_cannon_diag.png",  # n17: drawn on the strip's cells (it458/it462)
	"p55/rivet_eq_hand_cannon_left.png",
	"p55/rivet_eq_ray_gun.png",
	"p55/rivet_eq_ray_gun_left.png",
	"p55/rivet_eq_ray_gun_diag.png",
	"p55/rivet_reload_ray_gun.png",
	"p55/rivet_reload_ray_gun_left.png",
	"p55/rivet_eq_homing_shard.png",
	"p55/rivet_eq_homing_shard_left.png",
	"p55/rivet_eq_homing_shard_diag.png",
	"p55/rivet_reload_homing_shard.png",
	"p55/rivet_reload_homing_shard_left.png",
	"p55/rivet_eq_molotov.png",
	"p55/rivet_eq_molotov_left.png",
	"p55/rivet_eq_plasma_rifle.png",
	"p55/rivet_eq_plasma_rifle_left.png",
	"p55/rivet_eq_plasma_rifle_left_fire.png",
	"p55/rivet_eq_plasma_rifle_diag.png",  # n17: drawn on the strip's cells (it458/it462)
	"p55/rivet_eq_gatling.png",
	"p55/rivet_eq_gatling_left_fire.png",
	"p55/rivet_eq_gatling_left.png",
	"p55/rivet_eq_gatling_diag.png",  # n17: drawn on the strip's cells (it458/it462)
	"p55/rivet_eq_flamethrower.png",
	"p55/rivet_eq_flamethrower_left_fire.png",
	"p55/rivet_eq_flamethrower_left.png",
	"p55/rivet_eq_gloria.png",
	"p55/rivet_eq_gloria_left.png",
	"p55/rivet_eq_gloria_diag.png",  # n17: drawn on the strip's cells (it458/it462)
	"p55/rivet_eq_mini_nuke.png",
	"p55/rivet_eq_mini_nuke_left_fire.png",
	"p55/rivet_eq_mini_nuke_left.png",
	"p55/rivet_eq_mini_nuke_diag.png",
	"p55/rivet_eq_rocket_launcher.png",
	"p55/rivet_eq_rocket_launcher_left_fire.png",
	"p55/rivet_eq_rocket_launcher_left.png",
	"p55/rivet_eq_rocket_launcher_diag.png",  # n17: drawn on the strip's cells (it458/it462)
	"p70/rivet_reload_assault_rifle.png",
	"p70/rivet_reload_assault_rifle_left.png",
	"p70/rivet_reload_pistol.png",
	"p70/rivet_reload_hand_cannon.png",
	"p70/rivet_reload_machine_pistol.png",
	"p70/rivet_reload_pistol_left.png",
	"p70/rivet_reload_hand_cannon_left.png",
	"p70/rivet_reload_machine_pistol_left.png",
	"p70/rivet_reload_plasma_rifle.png",
	"p70/rivet_reload_electro_gun.png",
	"p70/rivet_reload_plasma_rifle_left.png",
	"p70/rivet_reload_electro_gun_left.png",
	"p70/rivet_reload_gatling.png",
	"p70/rivet_reload_gatling_left.png",
	"p55/rivet_reload_assault_rifle.png",
	"p55/rivet_reload_assault_rifle_left.png",
	"p55/rivet_reload_pistol.png",
	"p55/rivet_reload_hand_cannon.png",
	"p55/rivet_reload_machine_pistol.png",
	"p55/rivet_reload_pistol_left.png",
	"p55/rivet_reload_hand_cannon_left.png",
	"p55/rivet_reload_machine_pistol_left.png",
	"p55/rivet_reload_plasma_rifle.png",
	"p55/rivet_reload_electro_gun.png",
	"p55/rivet_reload_plasma_rifle_left.png",
	"p55/rivet_reload_electro_gun_left.png",
	"p55/rivet_reload_gatling.png",
	"p55/rivet_reload_gatling_left.png",
	# n15: the blades' drawn left sets, cut at their equipped strip's x1.5
	"p70/rivet_eq_katana_left.png",
	"p70/rivet_eq_katana_left_windup.png",
	"p70/rivet_eq_katana_left_strike.png",
	"p70/rivet_eq_katana_thrust.png",  # n17: the asset lane drew it on the x1.5 strip's cells
	"p70/rivet_eq_katana_thrust_recover.png",
	"p70/rivet_eq_chainsaw_left.png",
	"p70/rivet_eq_chainsaw_left_windup.png",
	"p70/rivet_eq_chainsaw_left_strike.png",
]


## Texture px per 110-space px of the one-row strip at `path` (RivetWalk.RES when in X15).
static func of(path: String) -> float:
	return RivetWalk.RES if X15.has(path.trim_prefix(RivetStrips.DIR)) else 1.0


## A strip's texture, loaded once by RivetFrames; names the path when it loads empty (it11, it16:
## a rare null texture in scenario_rig_stress's COMBO pass comes from this load, sheet unknown).
static func tex(path: String) -> Texture2D:
	var t: Texture2D = load(path) as Texture2D
	if t == null or t.get_width() == 0:
		Log.warn("view", "strip %s loaded empty" % path)
	return t
