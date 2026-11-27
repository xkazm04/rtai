class_name EnemyWeapon
extends RefCounted
## One enemies.json weapon, with durations converted to simulation ticks.

var id: StringName = &""
var round: StringName = &"small"
var splash_radius_m: float = 0.0
var splash_damage: float = 0.0
var melee: bool = false
var relocate_after_shots: int = 0
var aim_lead: float = 0.0
var burst: int = 1
var burst_gap_ticks: int = 0
var cooldown_ticks: int = 60
var pellets: int = 1
var spread_rad: float = 0.0
var damage: float = 1.0
var knockback_m: float = 0.0
var reach_m: float = 10.0
var speed_mps: float = 20.0
## melee only: the dash after the windup (0 = none), along the locked aim
var lunge_m: float = 0.0
var lunge_mps: float = 0.0
## melee only: the drawn strike's full angle (deg) round the locked aim; 0 = the row has none, the
## legacy test (Rivet's centre within +-60 deg, EnemyPit.MELEE_ARC_COS) stays bit for bit.
var hit_arc_deg: float = 0.0


func read(t: DataTable, weapon_id: StringName, row: Dictionary) -> void:
	id = weapon_id
	if row.has("round"):
		round = StringName(t.text(row, "round"))
	splash_radius_m = t.num(row, "splash_radius_m") if row.has("splash_radius_m") else 0.0
	splash_damage = t.num(row, "splash_damage") if row.has("splash_damage") else 0.0
	melee = row.get("melee", false) == true
	if row.has("relocate_after_shots"):
		relocate_after_shots = t.integer(row, "relocate_after_shots")
	if row.has("aim_lead"):
		aim_lead = t.num(row, "aim_lead")
	burst = t.integer(row, "burst")
	burst_gap_ticks = CombatTuning.ticks(t.num(row, "burst_gap_s"))
	cooldown_ticks = CombatTuning.ticks(t.num(row, "cooldown_s"))
	damage = t.num(row, "damage")
	pellets = t.integer(row, "pellets") if row.has("pellets") else 1
	spread_rad = deg_to_rad(t.num(row, "spread_deg")) if row.has("spread_deg") else 0.0
	knockback_m = t.num(row, "knockback_m") if row.has("knockback_m") else 0.0
	reach_m = t.num(row, "reach_m")
	speed_mps = t.num(row, "speed_mps")
	lunge_m = t.num(row, "lunge_m") if row.has("lunge_m") else 0.0
	lunge_mps = t.num(row, "lunge_mps") if row.has("lunge_mps") else 0.0
	hit_arc_deg = t.num(row, "hit_arc_deg") if row.has("hit_arc_deg") else 0.0


## A melee strike along `aim` lands on a body of `body_r` at `to` (from the striker): within
## reach_m + body_r, and with hit_arc_deg, the body circle touches the drawn sector.
func strikes(aim: Vector2, to: Vector2, body_r: float) -> bool:
	var d: float = to.length()
	if d > reach_m + body_r:
		return false
	if hit_arc_deg <= 0.0:
		return aim.dot(to.normalized()) >= EnemyPit.MELEE_ARC_COS
	if d <= body_r:
		return true
	var half: float = deg_to_rad(hit_arc_deg * 0.5)
	if absf(aim.angle_to(to)) <= half:
		return true
	var edge: Vector2 = aim.rotated(half * signf(aim.cross(to)))
	return to.distance_to(edge * clampf(to.dot(edge), 0.0, reach_m)) <= body_r
