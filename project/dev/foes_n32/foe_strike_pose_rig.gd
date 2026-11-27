extends RefCounted
## n32 foes b6: foe_strike_pose.gd's rig half (loaded at run time, after the autoloads): the cop rig
## with the riot look, fed the STRIKE clip as ArenaSquadLooks feeds it, sampled every tick.

var windup: int = 0


func sample(host: Node2D) -> Array[Dictionary]:
	var roster: EnemyRoster = EnemyRoster.shipped(EnemyRoster.TABLE, true)
	var rig: CutRig = CutRig.new()
	host.add_child(rig)
	rig.setup(RigPool.plan_of(BodyPlan.Kind.COP), RigVariant.crowd(ArenaSquadLooks.RIOT_LOOK))
	rig.reset_state(0.0)
	windup = roster.archetype(&"riot_cop").telegraph_ticks
	RigInput.strike(rig, int(RigInput.pack_strike(windup, 4, 12, BodyPlan.R)))
	var rows: Array[Dictionary] = []
	for tick: int in range(0, windup + 17):
		rows.append(_sample(rig, BodyPlan.R, tick))
		rig.drive(SimClock.TICK_DT)
	return rows


func _sample(rig: CutRig, s: int, tick: int) -> Dictionary:
	var side: RigLimbs = rig.sides[s]
	var spr: Sprite2D = side.hand if side.hand != null else side.fore
	var at: Vector2 = rig.to_local(spr.global_position)
	var ts: Vector2 = spr.texture.get_size()
	var tip: Vector2 = rig.to_local(spr.global_transform * Vector2(ts.x + spr.offset.x, 0.0))
	var corners: Array[float] = []
	for c: Vector2 in [Vector2.ZERO, Vector2(ts.x, 0), Vector2(0, ts.y), ts]:
		corners.append(rad_to_deg((rig.to_local(spr.global_transform * (c + spr.offset))).angle()))
	return {
		"tick": tick,
		"reach": rig.c_reach,
		"hand_px": [at.x, at.y],
		"hand_deg": rad_to_deg(at.angle()),
		"tip_px": [tip.x, tip.y],
		"tip_deg": rad_to_deg(tip.angle()),
		"corner_deg": corners,
	}
